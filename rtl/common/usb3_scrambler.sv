//==============================================================================
// Module Name  : usb3_scrambler
// Description  : Gen1 USB3 symbol-level scrambler/descrambler
//                (X^16 + X^5 + X^4 + X^3 + 1). Four symbols are processed per
//                clock. Data symbols are XORed with the LFSR output, K symbols
//                pass through. COM re-seeds the LFSR; SKP holds it; all other
//                symbols advance it by eight serial shifts.
// Clock Domain : clk (125 MHz system link clock).
// Reset Type   : rst/clear, active-high synchronous.
// Latency      : combinational data path; LFSR state updates on ce.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_scrambler #(
    parameter logic [15:0] INIT_STATE = 16'hFFFF
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        clear,
    input  wire        ce,
    input  wire        enable,
    input  wire [31:0] data_in,
    input  wire [3:0]  ctrl_in,
    output wire [31:0] data_out,
    output wire [3:0]  ctrl_out
);
    import usb3_pkg::*;

    logic [15:0] state_q;

    function automatic logic [15:0] lfsr_shift8(input logic [15:0] s);
        logic [15:0] v;
        logic        fb;
        begin
            v = s;
            for (int i = 0; i < 8; i = i + 1) begin
                fb = v[15];
                v  = {v[14:0], 1'b0} ^ (fb ? 16'h0039 : 16'h0000);
            end
            lfsr_shift8 = v;
        end
    endfunction

    function automatic logic [7:0] lfsr_byte(input logic [15:0] s);
        logic [15:0] v;
        logic [7:0]  o;
        logic        fb;
        begin
            v = s;
            o = 8'h00;
            for (int i = 0; i < 8; i = i + 1) begin
                o[i] = v[15];
                fb = v[15];
                v  = {v[14:0], 1'b0} ^ (fb ? 16'h0039 : 16'h0000);
            end
            lfsr_byte = o;
        end
    endfunction

    logic [31:0] next_data_w;
    logic [3:0]  next_ctrl_w;
    logic [15:0] next_state_w;

    always_comb begin
        logic [15:0] st;
        logic [7:0]  din;
        logic [7:0]  mask;
        logic        is_com;
        logic        is_skp;

        st          = state_q;
        next_data_w = 32'h0000_0000;
        next_ctrl_w = ctrl_in;
        for (int i = 0; i < 4; i = i + 1) begin
            din    = data_in[8*i +: 8];
            is_com = ctrl_in[i] && (din == SYM_COM);
            is_skp = ctrl_in[i] && (din == SYM_SKP);

            if (is_com) begin
                st = 16'hFFFF;
            end
            mask = lfsr_byte(st);

            if (ctrl_in[i] || !enable) begin
                next_data_w[8*i +: 8] = din;
            end else begin
                next_data_w[8*i +: 8] = din ^ mask;
            end

            if (!is_com && !is_skp) begin
                st = lfsr_shift8(st);
            end
        end
        next_state_w = st;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q <= INIT_STATE;
        end else if (clear) begin
            state_q <= INIT_STATE;
        end else if (ce) begin
            state_q <= next_state_w;
        end
    end

    assign data_out = next_data_w;
    assign ctrl_out = next_ctrl_w;

endmodule

`default_nettype wire
