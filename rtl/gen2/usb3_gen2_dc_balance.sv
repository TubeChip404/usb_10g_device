//==============================================================================
// Module Name  : usb3_gen2_dc_balance
// Description  : USB 3.2 Gen 2 TX DC Balance adjuster for TS1/TS2/TSEQ
//                Ordered Sets (USB 3.2 section 6.4.1.2.2).
//                - Fully pipelined 4-stage datapath (s0 -> s1 -> s2 -> s3):
//                  * s0: capture s_header/s_data/s_skp/s_ts/s_dc_reset
//                        (0 comb after scrambler; breaks scrambler->popcnt path).
//                  * s1: 2-byte pair popcounts (<= 3 LUT levels).
//                  * s2: sum 100-bit + Sym 12..15 popcounts (<= 4 LUT levels).
//                  * s3: compute bal_11 = dc_bal + 2*ones100 - 100, latch
//                        pos/fix14/fix15 and commit dc_bal_q at the same edge.
//                - One block/clock, including consecutive training sets. The
//                  80-bit gearbox accepts adjacent blocks on some cycles.
// Clock Domain : tx_clk (125 MHz @ 10 Gbps).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_dc_balance (
    input  wire         clk,
    input  wire         rst,

    input  wire         s_valid,
    output wire         s_ready,
    input  wire [3:0]   s_header,
    input  wire [191:0] s_data,
    input  wire         s_skp,
    input  wire         s_ts,
    input  wire         s_dc_reset,

    output wire         m_valid,
    input  wire         m_ready,
    output wire [3:0]   m_header,
    output wire [191:0] m_data,
    output wire         m_skp
);
    import usb3_pkg::*;

    function automatic logic [2:0] popcnt4(input logic [3:0] v);
        popcnt4 = {2'd0, v[0]} + {2'd0, v[1]} + {2'd0, v[2]} + {2'd0, v[3]};
    endfunction

    function automatic logic [3:0] popcnt8(input logic [7:0] v);
        popcnt8 = {1'b0, popcnt4(v[3:0])} + {1'b0, popcnt4(v[7:4])};
    endfunction

    // Stage 0: registered input capture.
    logic         s0_v_q;
    logic [3:0]   s0_hdr_q;
    logic [191:0] s0_data_q;
    logic         s0_skp_q, s0_ts_q, s0_dcr_q;

    // Stage 1: 6 small 5-bit pair sums + header popcount (<= 3 LUT levels).
    logic         s1_v_q;
    logic [3:0]   s1_hdr_q;
    logic [191:0] s1_data_q;
    logic         s1_skp_q, s1_ts_q, s1_dcr_q;
    logic [4:0]   s1_p0_q, s1_p1_q, s1_p2_q, s1_p3_q, s1_p4_q, s1_p5_q;
    logic [2:0]   s1_ph_q;

    // Stage 2: 100-bit popcount + Sym 12..15 popcounts (<= 4 LUT levels).
    logic         s2_v_q;
    logic [3:0]   s2_hdr_q;
    logic [191:0] s2_data_q;
    logic         s2_skp_q, s2_ts_q, s2_dcr_q;
    logic [7:0]   s2_ones100_q;
    logic [4:0]   s2_ones12_13_q;
    logic [3:0]   s2_ones14_q, s2_ones15_q;

    // Stage 3 (output stage): bal_11 & threshold flags + dc_bal_q update.
    logic               s3_v_q;
    logic [3:0]         s3_hdr_q;
    logic [191:0]       s3_data_q;
    logic               s3_skp_q, s3_ts_q;
    logic               s3_pos_q, s3_fix14_q, s3_fix15_q;
    logic signed [10:0] dc_bal_q;

    // Stage 0 -> Stage 1 combinational: 2-byte pair popcounts.
    wire [2:0] ph_w = popcnt4(s0_hdr_q);
    wire [4:0] p0_w = {1'b0, popcnt8(s0_data_q[7:0])}   + {1'b0, popcnt8(s0_data_q[15:8])};
    wire [4:0] p1_w = {1'b0, popcnt8(s0_data_q[23:16])} + {1'b0, popcnt8(s0_data_q[31:24])};
    wire [4:0] p2_w = {1'b0, popcnt8(s0_data_q[39:32])} + {1'b0, popcnt8(s0_data_q[47:40])};
    wire [4:0] p3_w = {1'b0, popcnt8(s0_data_q[55:48])} + {1'b0, popcnt8(s0_data_q[63:56])};
    wire [4:0] p4_w = {1'b0, popcnt8(s0_data_q[71:64])} + {1'b0, popcnt8(s0_data_q[79:72])};
    wire [4:0] p5_w = {1'b0, popcnt8(s0_data_q[87:80])} + {1'b0, popcnt8(s0_data_q[95:88])};

    // Stage 1 -> Stage 2 combinational: sum the 7 partial counts.
    wire [7:0] pop100_w   = ({3'd0, s1_p0_q} + {3'd0, s1_p1_q}) + ({3'd0, s1_p2_q} + {3'd0, s1_p3_q}) +
                            ({3'd0, s1_p4_q} + {3'd0, s1_p5_q}) + {5'd0, s1_ph_q};
    wire [4:0] pop12_13_w = {1'b0, popcnt8(s1_data_q[103:96])} + {1'b0, popcnt8(s1_data_q[111:104])};
    wire [3:0] pop14_w    = popcnt8(s1_data_q[119:112]);
    wire [3:0] pop15_w    = popcnt8(s1_data_q[127:120]);

    // Stage 2 -> Stage 3 combinational (single-cycle DC balance update at 125 MHz,
    // sustaining 1 block/cycle with zero interlock for 80-bit @ 125 MHz gearbox!).
    wire signed [11:0] bal_11_w = $signed({dc_bal_q[10], dc_bal_q}) +
                                  $signed({3'd0, s2_ones100_q, 1'b0}) - 12'sd100;
    wire               pos_w    = (bal_11_w > 12'sd0);
    wire               fix14_w  = (bal_11_w > 12'sd31) || (bal_11_w < -12'sd31);
    wire               fix15_w  = (bal_11_w > 12'sd15) || (bal_11_w < -12'sd15);

    wire [3:0] o14_s2_w = fix14_w ? (pos_w ? 4'd1 : 4'd7) : s2_ones14_q;
    wire [3:0] o15_s2_w = fix15_w ? (pos_w ? 4'd1 : 4'd7) : s2_ones15_q;
    wire signed [11:0] bal_delta_s2_w = $signed({6'd0, s2_ones12_13_q, 1'b0}) +
                                        $signed({7'd0, o14_s2_w, 1'b0}) +
                                        $signed({7'd0, o15_s2_w, 1'b0}) - 12'sd32;
    wire signed [11:0] bal_next_raw_w = bal_11_w + bal_delta_s2_w;
    wire signed [10:0] bal_next_sat_w = (bal_next_raw_w > 12'sd511)  ? 11'sd511  :
                                        (bal_next_raw_w < -12'sd511) ? -11'sd511 :
                                                                       bal_next_raw_w[10:0];

    // Stage 3 combinational: Symbol 14/15 mux.
    wire [7:0] sym14_eff_w = (s3_ts_q && s3_fix14_q) ?
                             (s3_pos_q ? GEN2_DC_RED_ONE_14 : GEN2_DC_RED_ZERO_14) : s3_data_q[119:112];
    wire [7:0] sym15_eff_w = (s3_ts_q && s3_fix15_q) ?
                             (s3_pos_q ? GEN2_DC_RED_ONE_15 : GEN2_DC_RED_ZERO_15) : s3_data_q[127:120];

    // Zero-interlock pipeline backpressure: 1 block/cycle sustained!
    wire s3_ready_w = !s3_v_q || m_ready;
    wire s2_ready_w = !s2_v_q || s3_ready_w;
    wire s1_ready_w = !s1_v_q || s2_ready_w;
    wire s0_ready_w = !s0_v_q || s1_ready_w;

    always_ff @(posedge clk) begin
        if (rst) begin
            s0_v_q <= 1'b0; s0_hdr_q <= 4'd0; s0_data_q <= 192'd0;
            s0_skp_q <= 1'b0; s0_ts_q <= 1'b0; s0_dcr_q <= 1'b0;

            s1_v_q <= 1'b0; s1_hdr_q <= 4'd0; s1_data_q <= 192'd0;
            s1_skp_q <= 1'b0; s1_ts_q <= 1'b0; s1_dcr_q <= 1'b0;
            s1_p0_q <= 5'd0; s1_p1_q <= 5'd0; s1_p2_q <= 5'd0;
            s1_p3_q <= 5'd0; s1_p4_q <= 5'd0; s1_p5_q <= 5'd0;
            s1_ph_q <= 3'd0;

            s2_v_q <= 1'b0; s2_hdr_q <= 4'd0; s2_data_q <= 192'd0;
            s2_skp_q <= 1'b0; s2_ts_q <= 1'b0; s2_dcr_q <= 1'b0;
            s2_ones100_q <= 8'd0; s2_ones12_13_q <= 5'd0;
            s2_ones14_q <= 4'd0; s2_ones15_q <= 4'd0;

            s3_v_q <= 1'b0; s3_hdr_q <= 4'd0; s3_data_q <= 192'd0;
            s3_skp_q <= 1'b0; s3_ts_q <= 1'b0;
            s3_pos_q <= 1'b0; s3_fix14_q <= 1'b0; s3_fix15_q <= 1'b0;
            dc_bal_q  <= 11'sd0;
        end else begin
            // Stage 3 (output).
            if (s3_ready_w) begin
                s3_v_q <= s2_v_q;
                if (s2_v_q) begin
                    s3_hdr_q       <= s2_hdr_q;
                    s3_data_q      <= s2_data_q;
                    s3_skp_q       <= s2_skp_q;
                    s3_ts_q        <= s2_ts_q;
                    s3_pos_q       <= pos_w;
                    s3_fix14_q     <= fix14_w;
                    s3_fix15_q     <= fix15_w;
                    if (s2_ts_q) begin
                        dc_bal_q <= bal_next_sat_w;
                    end else if (s2_dcr_q) begin
                        dc_bal_q <= 11'sd0;
                    end
                end
            end

            // Stage 2.
            if (s2_ready_w) begin
                s2_v_q <= s1_v_q;
                if (s1_v_q) begin
                    s2_hdr_q       <= s1_hdr_q;
                    s2_data_q      <= s1_data_q;
                    s2_skp_q       <= s1_skp_q;
                    s2_ts_q        <= s1_ts_q;
                    s2_dcr_q       <= s1_dcr_q;
                    s2_ones100_q   <= pop100_w;
                    s2_ones12_13_q <= pop12_13_w;
                    s2_ones14_q    <= pop14_w;
                    s2_ones15_q    <= pop15_w;
                end
            end

            // Stage 1.
            if (s1_ready_w) begin
                s1_v_q <= s0_v_q;
                if (s0_v_q) begin
                    s1_hdr_q  <= s0_hdr_q;
                    s1_data_q <= s0_data_q;
                    s1_skp_q  <= s0_skp_q;
                    s1_ts_q   <= s0_ts_q;
                    s1_dcr_q  <= s0_dcr_q;
                    s1_p0_q   <= p0_w;
                    s1_p1_q   <= p1_w;
                    s1_p2_q   <= p2_w;
                    s1_p3_q   <= p3_w;
                    s1_p4_q   <= p4_w;
                    s1_p5_q   <= p5_w;
                    s1_ph_q   <= ph_w;
                end
            end

            // Stage 0.
            if (s0_ready_w) begin
                s0_v_q <= s_valid;
                if (s_valid) begin
                    s0_hdr_q  <= s_header;
                    s0_data_q <= s_data;
                    s0_skp_q  <= s_skp;
                    s0_ts_q   <= s_ts;
                    s0_dcr_q  <= s_dc_reset;
                end
            end
        end
    end

    assign s_ready  = s0_ready_w;
    assign m_valid  = s3_v_q;
    assign m_header = s3_hdr_q;
    assign m_data   = {s3_data_q[191:128], sym15_eff_w, sym14_eff_w, s3_data_q[111:0]};
    assign m_skp    = s3_skp_q;

endmodule

`default_nettype wire
