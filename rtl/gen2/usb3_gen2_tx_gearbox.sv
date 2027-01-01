//==============================================================================
// Module Name  : usb3_gen2_tx_gearbox
// Description  : USB 3.2 Gen 2 TX block gearbox converting 132-bit normal
//                blocks (skp=0) and 196-bit SKP Ordered Sets (skp=1) into a
//                continuous stream of DW-bit (40-bit @ 250 MHz or 80-bit @
//                125 MHz) transceiver words (LSB first).
//                Uses registered one-hot placement at four-bit boundaries.
// Clock Domain : tx_clk (125 MHz for DW=80, 250 MHz for DW=40 @ 10 Gbps).
// Reset Type   : rst, active-high synchronous.
// Latency      : 1 cycle from accepted block to first output word.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_tx_gearbox #(
    parameter int DW = 80
) (
    input  wire          clk,
    input  wire          rst,
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [3:0]    s_header,
    input  wire [191:0]  s_data,
    input  wire          s_skp,
    output wire          m_valid,
    output wire [DW-1:0] m_data
);
    localparam int BUF_W    = 196 + DW;
    localparam int N_POS    = (DW / 4) + 1; // rl in {0, 4, 8, ..., DW}

    logic [BUF_W-1:0] buf_q;
    logic [8:0]       rl_q;       // remaining valid bits in buf_q after current output
    logic             out_q;
    logic             ready_q;
    logic [N_POS-1:0] pos_oh_q;   // one-hot (rl_q / 4) when ready_q is high

    wire [195:0] block_w  = s_skp ? {s_data[191:0], s_header} :
                                    {64'd0, s_data[127:0], s_header};
    wire [8:0]   len_w    = s_skp ? 9'd196 : 9'd132;
    wire         accept_w = s_valid & ready_q;

    logic [BUF_W-1:0] shifted_w;
    logic [BUF_W-1:0] placed_w;
    logic [8:0]       rl_next_w;
    logic             out_next_w;

    always_comb begin
        shifted_w = out_q ? {{DW{1'b0}}, buf_q[BUF_W-1:DW]} : buf_q;

        placed_w = {BUF_W{1'b0}};
        for (int j = 0; j < N_POS; j++) begin
            if (pos_oh_q[j]) begin
                placed_w |= ({ {DW{1'b0}}, block_w } << (j * 4));
            end
        end

        // Every block supplies at least one full word. Without a new block,
        // keep the partial word until the next acceptance.
        if (accept_w) begin
            rl_next_w  = rl_q + len_w - 9'(DW);
            out_next_w = 1'b1;
        end else if (rl_q >= 9'(DW)) begin
            rl_next_w  = rl_q - 9'(DW);
            out_next_w = 1'b1;
        end else begin
            rl_next_w  = rl_q;
            out_next_w = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            buf_q    <= {BUF_W{1'b0}};
            rl_q     <= 9'd0;
            out_q    <= 1'b0;
            ready_q  <= 1'b1;
            pos_oh_q <= {{(N_POS-1){1'b0}}, 1'b1};
        end else begin
            buf_q   <= accept_w ? (shifted_w | placed_w) : shifted_w;
            rl_q    <= rl_next_w;
            out_q   <= out_next_w;
            // Reserve space for a worst-case 196-bit insertion.
            ready_q <= (rl_next_w <= 9'(DW));
            for (int j = 0; j < N_POS; j++) begin
                pos_oh_q[j] <= (rl_next_w == 9'(j * 4));
            end
        end
    end

    assign s_ready = ready_q;
    assign m_valid = out_q;
    assign m_data  = buf_q[DW-1:0];

endmodule

`default_nettype wire
