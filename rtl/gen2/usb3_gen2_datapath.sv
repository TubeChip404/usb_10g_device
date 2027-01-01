//==============================================================================
// Module Name  : usb3_gen2_datapath (usb3_gen2_tx and usb3_gen2_rx)
// Description  : USB 3.2 Gen 2 (10 Gbps, 128b/132b) TX and RX block datapaths.
//                - usb3_gen2_tx: schedules SYNC, SKP (20x0xCC + 0x33 + 3B LFSR),
//                  SDS, TSEQ/TS1/TS2 Ordered Sets, and scrambled Data Blocks,
//                  feeding usb3_gen2_dc_balance -> usb3_gen2_tx_gearbox.
//                - usb3_gen2_rx: connects usb3_gen2_block_aligner ->
//                  23-bit descrambler, tracks SDS data stream state, detects 8
//                  consecutive TSEQ/TS1/TS2 Ordered Sets (ignoring Sym 14/15),
//                  and outputs descrambled 128-bit Data Blocks + counters.
// Clock Domain : independent TX/RX user clocks, 125 MHz with 80-bit raw words.
// Reset Type   : rst, active-high synchronous in respective clock domain.
// Latency      : TX: ~4-5 tx_clk cycles; RX: 4 rx_clk cycles.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gen2_tx #(
    parameter int DW                 = 80,
    parameter int SKP_INTERVAL       = 40,
    parameter int SYNC_INTERVAL_TS   = 32,
    parameter int SYNC_INTERVAL_TSEQ = 16384
) (
    input  wire         clk,
    input  wire         rst,

    // Control (already synchronized to tx_clk).
    input  wire         enable,
    input  wire         tx_tseq,
    input  wire         tx_ts1,
    input  wire         tx_ts2,
    input  wire         tx_data,
    input  wire [7:0]   link_config,

    // 128-bit Data Block stream (from Gen2LinkTX packer).
    input  wire         s_valid,
    output wire         s_ready,
    input  wire [127:0] s_data,
    input  wire         s_last,

    // Status to Gen2PIPE / Gen2LinkTX.
    output wire         tx_os_pulse,
    output wire         tx_idle_pulse,
    output wire         skp_pending_out,

    // DW-bit raw transceiver word output (80-bit @ 125 MHz or 40-bit @ 250 MHz).
    output wire          m_valid,
    output wire [DW-1:0] m_data
);
    import usb3_pkg::*;

    // Scrambler signals.
    logic         scr_init_w;
    logic         scr_ce_w;
    logic [15:0]  scr_mask_w;
    logic [127:0] scr_in_w;
    wire  [127:0] scr_out_w;
    wire  [22:0]  lfsr_state_w;

    usb3_gen2_scrambler #(
        .SEED (GEN2_LFSR_SEED)
    ) u_scrambler (
        .clk           (clk),
        .rst           (rst),
        .init          (scr_init_w),
        .ce            (scr_ce_w),
        .scramble_mask (scr_mask_w),
        .data_in       (scr_in_w),
        .data_out      (scr_out_w),
        .state_out     (lfsr_state_w)
    );

    // DC balance -> Gearbox handshake.
    wire         dc_s_ready_w;
    wire         dc_m_valid_w, dc_m_ready_w;
    wire [3:0]   dc_m_hdr_w;
    wire [191:0] dc_m_data_w;
    wire         dc_m_skp_w;

    logic         dc_s_valid_w;
    logic [3:0]   dc_s_hdr_w;
    logic [191:0] dc_s_data_w;
    logic         dc_s_skp_w;
    logic         dc_s_ts_w;
    logic         dc_s_dc_rst_w;

    usb3_gen2_dc_balance u_dc_balance (
        .clk        (clk),
        .rst        (rst),
        .s_valid    (dc_s_valid_w),
        .s_ready    (dc_s_ready_w),
        .s_header   (dc_s_hdr_w),
        .s_data     (dc_s_data_w),
        .s_skp      (dc_s_skp_w),
        .s_ts       (dc_s_ts_w),
        .s_dc_reset (dc_s_dc_rst_w),
        .m_valid    (dc_m_valid_w),
        .m_ready    (dc_m_ready_w),
        .m_header   (dc_m_hdr_w),
        .m_data     (dc_m_data_w),
        .m_skp      (dc_m_skp_w)
    );

    usb3_gen2_tx_gearbox #(
        .DW (DW)
    ) u_gearbox (
        .clk      (clk),
        .rst      (rst),
        .s_valid  (dc_m_valid_w),
        .s_ready  (dc_m_ready_w),
        .s_header (dc_m_hdr_w),
        .s_data   (dc_m_data_w),
        .s_skp    (dc_m_skp_w),
        .m_valid  (m_valid),
        .m_data   (m_data)
    );

    // Block scheduler state.
    logic [2:0]  sync_mode_q;
    logic [15:0] sync_cnt_q;
    logic        sync_zero_q;
    logic        sds_sent_q;
    logic [6:0]  skp_y_q;
    logic [1:0]  skp_pend_q;
    logic        skp_allowed_q;

    wire tx_os_mode_w = (tx_tseq | tx_ts1 | tx_ts2) & ~tx_data;
    wire [2:0] training_mode_w = {tx_tseq, tx_ts1, tx_ts2};
    wire [7:0] ts_id_w = tx_tseq ? GEN2_SYM_TSEQ :
                         tx_ts2  ? GEN2_SYM_TS2  : GEN2_SYM_TS1;
    wire [7:0] ts_cfg_w = tx_tseq ? 8'h00 : link_config;
    wire [127:0] ts_payload_w = {
        {10{ts_id_w}}, ts_cfg_w, 8'h00, {4{ts_id_w}}
    };
    wire [15:0] sync_limit_w = tx_tseq ? 16'(SYNC_INTERVAL_TSEQ - 1) :
                                         16'(SYNC_INTERVAL_TS - 1);

    // SKP Ordered Set: 20 x 0xCC + 0x33 + 3 LFSR bytes (LSB first: Sym0=CC..Sym19=CC,
    // Sym20=33, Sym21={~lfsr[22], lfsr[22:16]}, Sym22=lfsr[15:8], Sym23=lfsr[7:0]).
    wire [191:0] skp_payload_w = {
        lfsr_state_w[7:0],
        lfsr_state_w[15:8],
        {~lfsr_state_w[22], lfsr_state_w[22:16]},
        GEN2_SYM_SKPEND,
        {20{GEN2_SYM_SKP}}
    };

    // Priority selection when enable && dc_s_ready_w.
    logic sel_sync_w, sel_skp_w, sel_sds_w, sel_data_w, sel_ts_w;
    logic fire_w;

    always_comb begin
        sel_sync_w = 1'b0;
        sel_skp_w  = 1'b0;
        sel_sds_w  = 1'b0;
        sel_data_w = 1'b0;
        sel_ts_w   = 1'b0;

        if (enable) begin
            // Remember the mode of the last accepted SYNC, not the last clock:
            // transitions must open with SYNC even when dc_s_ready_w is low.
            if (tx_os_mode_w && (sync_zero_q || training_mode_w != sync_mode_q)) begin
                sel_sync_w = 1'b1;
            end else if ((skp_pend_q != 2'd0) && skp_allowed_q) begin
                sel_skp_w  = 1'b1;
            end else if (tx_data && !sds_sent_q) begin
                sel_sds_w  = 1'b1;
            end else if (tx_data && sds_sent_q) begin
                sel_data_w = 1'b1;
            end else if (tx_os_mode_w) begin
                sel_ts_w   = 1'b1;
            end
        end

        fire_w = enable && dc_s_ready_w &&
                 (sel_sync_w || sel_skp_w || sel_sds_w || sel_data_w || sel_ts_w);

        // Scrambler inputs.
        scr_init_w = fire_w && sel_sync_w;
        scr_ce_w   = fire_w && (sel_sds_w || sel_data_w || sel_ts_w);
        scr_mask_w = sel_data_w ? 16'hFFFF :
                     sel_ts_w   ? 16'hFFFE : 16'h0000;
        scr_in_w   = sel_sync_w ? GEN2_SYNC_PAYLOAD :
                     sel_sds_w  ? GEN2_SDS_PAYLOAD  :
                     sel_data_w ? (s_valid ? s_data : GEN2_IDLE_PAYLOAD) :
                                  ts_payload_w;

        // DC balance inputs.
        dc_s_valid_w  = fire_w;
        dc_s_hdr_w    = sel_data_w ? GEN2_HDR_DATA : GEN2_HDR_CTRL;
        dc_s_data_w   = sel_skp_w  ? skp_payload_w : {64'd0, scr_out_w};
        dc_s_skp_w    = sel_skp_w;
        dc_s_ts_w     = sel_ts_w;
        dc_s_dc_rst_w = sel_sds_w || sel_data_w;
    end

    always_ff @(posedge clk) begin
        if (rst || !enable) begin
            sync_mode_q   <= 3'b000;
            sync_cnt_q    <= 16'd0;
            sync_zero_q   <= 1'b1;
            sds_sent_q    <= 1'b0;
            skp_y_q       <= 7'd0;
            skp_pend_q    <= 2'd0;
            skp_allowed_q <= 1'b1;
        end else begin
            // Hold SKP counter at 0 during TSEQ (restarts in Polling.Active).
            if (tx_tseq && !tx_data) begin
                skp_y_q    <= 7'd0;
                skp_pend_q <= 2'd0;
            end

            if (fire_w) begin
                // SYNC / SDS tracking.
                if (sel_sync_w) begin
                    // Count the TS ordered sets *between* SYNCs, not SYNC itself.
                    sync_mode_q <= training_mode_w;
                    sync_cnt_q  <= 16'd0;
                    sync_zero_q <= 1'b0;
                    sds_sent_q  <= 1'b0;
                end else if (sel_sds_w) begin
                    sds_sent_q  <= 1'b1;
                    sync_cnt_q  <= 16'd0;
                    sync_zero_q <= 1'b1;
                end else if (sel_ts_w) begin
                    sds_sent_q <= 1'b0;
                    if (sync_cnt_q >= sync_limit_w) begin
                        sync_cnt_q  <= 16'd0;
                        sync_zero_q <= 1'b1;
                    end else begin
                        sync_cnt_q <= sync_cnt_q + 16'd1;
                    end
                end

                // SKP scheduling (1 SKP per 40 non-SKP blocks, never mid-packet).
                // USB 3.2 6.4.3: transmitter may buffer up to 3 SKP Ordered Sets
                // when deferred across a full 1024B packet (66 blocks).
                if (sel_skp_w) begin
                    if (skp_pend_q != 2'd0) begin
                        skp_pend_q <= skp_pend_q - 2'd1;
                    end
                end else begin
                    skp_allowed_q <= sel_sync_w || sel_sds_w ||
                                     (sel_ts_w && !tx_tseq) ||
                                     (sel_data_w && (!s_valid || s_last));
                    if (!(tx_tseq && !tx_data)) begin
                        if (skp_y_q >= 7'(SKP_INTERVAL - 1)) begin
                            skp_y_q <= 7'd0;
                            if (skp_pend_q < 2'd3) begin
                                skp_pend_q <= skp_pend_q + 2'd1;
                            end
                        end else begin
                            skp_y_q <= skp_y_q + 7'd1;
                        end
                    end
                end
            end
        end
    end

    assign s_ready         = fire_w && sel_data_w;
    assign tx_os_pulse     = fire_w && sel_ts_w;
    assign tx_idle_pulse   = fire_w && sel_data_w && !s_valid;
    assign skp_pending_out = (skp_pend_q != 2'd0);

endmodule


module usb3_gen2_rx #(
    parameter int DW   = 80,
    parameter int N_TS = 8
) (
    input  wire         clk,
    input  wire         rst,

    input  wire          s_valid,
    input  wire [DW-1:0] s_data,

    // Descrambled 128-bit Data Block stream (valid only when data_stream=1).
    output wire         m_valid,
    output wire [127:0] m_data,
    output wire         data_stream,

    // Ordered Set & alignment status (rx_clk domain).
    output wire         aligned,
    output wire         locked,
    output wire         polarity,
    output wire         align_err,
    output wire         rx_tseq,
    output wire         rx_ts1,
    output wire         rx_ts2,
    output wire [7:0]   rx_ts_link_cfg,
    output wire         rx_sds,
    output wire         rx_sync,
    output wire         rx_skp,
    output wire [15:0]  blk_count,
    output wire [15:0]  hdr_err_count
);
    import usb3_pkg::*;

    wire         aln_v_w;
    wire [3:0]   aln_hdr_w;
    wire [127:0] aln_data_w;
    wire         aln_sync_w;
    wire         aln_herr_w;
    wire         aln_aligned_w, aln_locked_w, aln_pol_w, aln_err_w;
    wire         aln_skp_w;
    wire [5:0]   aln_skp_cnt_w;
    wire [22:0]  aln_skp_lfsr_w;

    usb3_gen2_block_aligner #(
        .DW (DW)
    ) u_aligner (
        .clk          (clk),
        .rst          (rst),
        .s_valid      (s_valid),
        .s_data       (s_data),
        .m_valid      (aln_v_w),
        .m_header     (aln_hdr_w),
        .m_data       (aln_data_w),
        .m_sync       (aln_sync_w),
        .m_header_err (aln_herr_w),
        .aligned      (aln_aligned_w),
        .locked       (aln_locked_w),
        .polarity     (aln_pol_w),
        .align_err    (aln_err_w),
        .skp_valid    (aln_skp_w),
        .skp_count    (aln_skp_cnt_w),
        .skp_lfsr     (aln_skp_lfsr_w)
    );

    wire is_ctrl_w = (aln_hdr_w == GEN2_HDR_CTRL);
    wire is_sync_w = aln_v_w && is_ctrl_w && aln_sync_w;
    wire is_sds_w  = aln_v_w && is_ctrl_w && !aln_sync_w && (aln_data_w[7:0] == GEN2_SYM_SDS);

    wire [15:0] desc_mask_w = !is_ctrl_w ? 16'hFFFF :
                              (is_sync_w || is_sds_w) ? 16'h0000 : 16'hFFFE;
    wire        desc_ce_w   = aln_v_w && !is_sync_w;
    wire [127:0] desc_data_w;

    usb3_gen2_scrambler #(
        .SEED (GEN2_LFSR_SEED)
    ) u_descrambler (
        .clk           (clk),
        .rst           (rst),
        .init          (is_sync_w),
        .ce            (desc_ce_w),
        .scramble_mask (desc_mask_w),
        .data_in       (aln_data_w),
        .data_out      (desc_data_w),
        .state_out     ()
    );

    // Register descrambled block before TS matching and output.
    logic         d_v_q;
    logic         d_ctl_q;
    logic         d_sync_q;
    logic         d_sds_q;
    logic [127:0] d_data_q;

    logic         data_stream_q;
    logic [3:0]   tseq_cnt_q, ts1_cnt_q, ts2_cnt_q;
    logic         rx_tseq_q, rx_ts1_q, rx_ts2_q;
    logic [7:0]   link_cfg_q;
    logic [15:0]  blk_cnt_q, herr_cnt_q;

    // Match TS1/TS2/TSEQ on Symbols 0..13 (Symbols 14..15 are DC balance).
    function automatic logic match_ts(
        input logic [127:0] blk,
        input logic [7:0]   id,
        input logic         check_cfg_zero
    );
        logic ok;
        begin
            ok = (blk[7:0]   == id) &&
                 (blk[15:8]  == id) &&
                 (blk[23:16] == id) &&
                 (blk[31:24] == id) &&
                 (blk[39:32] == 8'h00) &&
                 (!check_cfg_zero || (blk[47:40] == 8'h00));
            for (int i = 6; i < 14; i++) begin
                ok = ok && (blk[i*8 +: 8] == id);
            end
            match_ts = ok;
        end
    endfunction

    wire m_tseq_w = d_v_q && d_ctl_q && !d_sync_q && match_ts(d_data_q, GEN2_SYM_TSEQ, 1'b1);
    wire m_ts1_w  = d_v_q && d_ctl_q && !d_sync_q && match_ts(d_data_q, GEN2_SYM_TS1,  1'b0);
    wire m_ts2_w  = d_v_q && d_ctl_q && !d_sync_q && match_ts(d_data_q, GEN2_SYM_TS2,  1'b0);

    always_ff @(posedge clk) begin
        if (rst) begin
            d_v_q         <= 1'b0;
            d_ctl_q       <= 1'b0;
            d_sync_q      <= 1'b0;
            d_sds_q       <= 1'b0;
            d_data_q      <= 128'd0;
            data_stream_q <= 1'b0;
            tseq_cnt_q    <= 4'd0;
            ts1_cnt_q     <= 4'd0;
            ts2_cnt_q     <= 4'd0;
            rx_tseq_q     <= 1'b0;
            rx_ts1_q      <= 1'b0;
            rx_ts2_q      <= 1'b0;
            link_cfg_q    <= 8'd0;
            blk_cnt_q     <= 16'd0;
            herr_cnt_q    <= 16'd0;
        end else begin
            d_v_q    <= aln_v_w;
            d_ctl_q  <= is_ctrl_w;
            d_sync_q <= is_sync_w;
            d_sds_q  <= is_sds_w;
            d_data_q <= desc_data_w;

            rx_tseq_q <= 1'b0;
            rx_ts1_q  <= 1'b0;
            rx_ts2_q  <= 1'b0;

            if (aln_v_w) begin
                blk_cnt_q <= blk_cnt_q + 16'd1;
                if (aln_herr_w) begin
                    herr_cnt_q <= herr_cnt_q + 16'd1;
                end
            end

            // Data stream enters on SDS and exits on any other control block or align error.
            if (aln_err_w) begin
                data_stream_q <= 1'b0;
            end else if (d_v_q && d_ctl_q) begin
                data_stream_q <= d_sds_q;
            end

            // Consecutive TS detection (SYNC and SKP do not reset counts).
            if (aln_err_w) begin
                tseq_cnt_q <= 4'd0;
                ts1_cnt_q  <= 4'd0;
                ts2_cnt_q  <= 4'd0;
            end else if (d_v_q && !d_sync_q) begin
                if (m_tseq_w) begin
                    if (tseq_cnt_q == 4'(N_TS - 1)) begin
                        rx_tseq_q  <= 1'b1;
                        tseq_cnt_q <= 4'd0;
                    end else begin
                        tseq_cnt_q <= tseq_cnt_q + 4'd1;
                    end
                end else begin
                    tseq_cnt_q <= 4'd0;
                end

                if (m_ts1_w) begin
                    link_cfg_q <= d_data_q[47:40];
                    if (ts1_cnt_q == 4'(N_TS - 1)) begin
                        rx_ts1_q  <= 1'b1;
                        ts1_cnt_q <= 4'd0;
                    end else begin
                        ts1_cnt_q <= ts1_cnt_q + 4'd1;
                    end
                end else begin
                    ts1_cnt_q <= 4'd0;
                end

                if (m_ts2_w) begin
                    link_cfg_q <= d_data_q[47:40];
                    if (ts2_cnt_q == 4'(N_TS - 1)) begin
                        rx_ts2_q  <= 1'b1;
                        ts2_cnt_q <= 4'd0;
                    end else begin
                        ts2_cnt_q <= ts2_cnt_q + 4'd1;
                    end
                end else begin
                    ts2_cnt_q <= 4'd0;
                end
            end
        end
    end

    assign m_valid        = d_v_q && !d_ctl_q && data_stream_q;
    assign m_data         = d_data_q;
    assign data_stream    = data_stream_q;
    assign aligned        = aln_aligned_w;
    assign locked         = aln_locked_w;
    assign polarity       = aln_pol_w;
    assign align_err      = aln_err_w;
    assign rx_tseq        = rx_tseq_q;
    assign rx_ts1         = rx_ts1_q;
    assign rx_ts2         = rx_ts2_q;
    assign rx_ts_link_cfg = link_cfg_q;
    assign rx_sds         = d_v_q && d_sds_q;
    assign rx_sync        = d_v_q && d_sync_q;
    assign rx_skp         = aln_skp_w;
    assign blk_count      = blk_cnt_q;
    assign hdr_err_count  = herr_cnt_q;

endmodule

`default_nettype wire
