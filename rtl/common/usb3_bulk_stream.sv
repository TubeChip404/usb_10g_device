// Dual-rate source/sink application. Each direction advances only on its
// own handshake. No host OUT traffic is required to keep EP1 IN supplied.
`timescale 1ns/1ps
`default_nettype none
module usb3_bulk_stream (
    input wire clk, rst, configured, gen2_active,
    input wire out_valid, out_last,
    input wire [63:0] out_data,
    input wire [7:0] out_keep,
    output wire out_ready,
    input wire in_ready,
    output wire in_valid, in_last,
    output wire [63:0] in_data,
    output wire [7:0] in_keep,
    output wire [127:0] status
);
    // The first beat of each MiB carries its absolute index; the rest is
    // position dependent, so the host can reuse a single immutable reference.
    function automatic logic [63:0] pattern(input logic [31:0] idx);
        logic [31:0] w;
        w = (idx[16:0] == 0) ? idx : {15'd0,idx[16:0]};
        return {~w,w};
    endfunction
    logic [31:0] generated_q, consumed_q;
    logic bad_q;
    assign in_valid = configured && !rst;
    assign in_data = pattern(generated_q);
    assign in_last = &generated_q[6:0];
    assign in_keep = 8'hff;
    assign out_ready = configured && !rst;
    // Flag 2 distinguishes an enabled Gen1 stream from the old gated image.
    assign status = {generated_q, consumed_q, 29'd0, !gen2_active, bad_q, gen2_active, 32'h31444e55};
    always_ff @(posedge clk) begin
        if (rst) begin
            generated_q <= 0;
            consumed_q <= 0;
            bad_q <= 0;
        end else begin
            if (in_valid && in_ready) generated_q <= generated_q + 1'b1;
            if (out_valid && out_ready) begin
                consumed_q <= consumed_q + 1'b1;
                if (out_data != pattern(consumed_q) || out_keep != 8'hff ||
                    out_last != (&consumed_q[6:0])) bad_q <= 1'b1;
            end
        end
    end
endmodule
`default_nettype wire
