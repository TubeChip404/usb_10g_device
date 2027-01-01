//==============================================================================
// Module Name  : usb3_gen2_scrambler
// Description  : USB 3.2 Gen 2 (128b/132b) 23-bit parallel scrambler /
//                descrambler processing 16 bytes (128 bits) per clock cycle.
//                Polynomial: G(X) = X^23 + X^21 + X^16 + X^8 + X^5 + X^2 + 1
//                Galois taps: 23'h210125, Lane 0 seed: 23'h1DBFBC.
//                - init has priority over ce (resets LFSR to SEED on SYNC OS).
//                - ce advances LFSR by 128 bit-steps (Data/Control blocks;
//                  held on SKP OS).
//                - scramble_mask[15:0] enables XOR per byte (16'hFFFF for Data,
//                  16'hFFFE for TS1/TS2/TSEQ, 16'h0000 for SDS/SYNC/SKP).
//                - state_out exposes current LFSR state BEFORE advance (used
//                  for TX SKP Ordered Set LFSR bytes).
// Clock Domain : tx_clk or rx_clk (125 MHz with an 80-bit interface).
// Reset Type   : rst, active-high synchronous.
// Latency      : Combinational data_out from current LFSR state; LFSR updates
//                on posedge clk.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_scrambler #(
    parameter logic [22:0] SEED = 23'h1DBFBC
) (
    input  wire         clk,
    input  wire         rst,
    input  wire         init,
    input  wire         ce,
    input  wire [15:0]  scramble_mask,
    input  wire [127:0] data_in,
    output wire [127:0] data_out,
    output wire [22:0]  state_out
);
    import usb3_pkg::*;

    logic [22:0]  lfsr_q;
    logic [22:0]  lfsr_next_w;
    logic [127:0] key_w;
    logic [127:0] data_out_w;

    always_comb begin
        logic [22:0] s;
        logic        msb;
        s = lfsr_q;
        for (int b = 0; b < 16; b++) begin
            for (int bit_i = 0; bit_i < 8; bit_i++) begin
                msb = s[22];
                key_w[b*8 + bit_i] = msb;
                s = {s[21:0], 1'b0} ^ (msb ? GEN2_LFSR_TAPS : 23'd0);
            end
        end
        lfsr_next_w = s;
        for (int b = 0; b < 16; b++) begin
            data_out_w[b*8 +: 8] = scramble_mask[b] ? (data_in[b*8 +: 8] ^ key_w[b*8 +: 8]) :
                                                      data_in[b*8 +: 8];
        end
    end

    always_ff @(posedge clk) begin
        if (rst || init) begin
            lfsr_q <= SEED;
        end else if (ce) begin
            lfsr_q <= lfsr_next_w;
        end
    end

    assign data_out  = data_out_w;
    assign state_out = lfsr_q;

endmodule

`default_nettype wire
