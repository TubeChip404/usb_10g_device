//==============================================================================
// Module Name  : usb3_phy
// Description  : Dual-speed USB 3.2 Gen 2x1 (10 Gbps, 128b/132b) + Gen 1x1
//                (5 Gbps, 8b/10b fallback) device PHY for Kintex-7 GTXE2.
//                - Instantiates usb3_gtx10g_serdes (QPLL @ 10.0 GHz, 80-bit
//                  interface: 62.5 MHz @ 5 Gbps, 125 MHz @ 10 Gbps, dynamic
//                  DRP SSC RXCDR_CFG switch).
//                - Runs SuperSpeedPlus Polling (SCD1/SCD2 + LBPM) when
//                  GEN2_CAPABLE=1; negotiates 10 Gbps with Gen 2 hosts and
//                  falls back cleanly to 5 Gbps with Gen 1 hosts.
//                - Gen 1 datapath: 8-symbol 8b/10b enc/dec (80b @ 62.5 MHz),
//                  16-bit scrambler/descrambler, SKP inserter/filter, COM &
//                  framing word aligners.
//                - Gen 2 datapath: usb3_gen2_pipe (128b/132b block aligner,
//                  23-bit scrambler/descrambler, DC balance, 80b gearbox,
//                  byte-level framing + fast source_lc bypass).
// Clock Domain : sys_clk (125 MHz), tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G),
//                oob_clk (15.625 MHz).
// Reset Type   : sys_rst, active-high synchronous in sys_clk.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_phy #(
    parameter int          TIMER_SCALE       = 1,
    parameter int          TSEQ_SETS_GEN1    = 65536,
    parameter int          TSEQ_SETS_GEN2    = 524288,
    parameter bit          GEN2_CAPABLE      = 1'b1,
    parameter bit          USE_FABRIC_REFCLK = 1'b0,
    parameter bit          USE_NORTH_REFCLK  = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1    = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2    = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2   = 1'b1,
    parameter bit          WIDE_BULK         = 1'b0,
    parameter bit          EARLY_BULK_IN     = 1'b0
) (
    input  wire        sys_clk,
    input  wire        sys_rst,
    input  wire        refclk_p,
    input  wire        refclk_n,
    input  wire        refclk_fabric,
    input  wire        oob_clk,

    input  wire        tx_polarity,
    input  wire        rx_polarity,
    output wire        tx_p,
    output wire        tx_n,
    input  wire        rx_p,
    input  wire        rx_n,

    // Link layer TX (first symbol on data[7:0]).
    input  wire        tx_valid,
    output wire        tx_ready,
    input  wire [31:0] tx_data,
    input  wire        tx_hi_valid = 1'b0,
    input  wire [31:0] tx_hi_data = 32'd0,
    input  wire [3:0]  tx_ctrl,
    input  wire        tx_first,
    input  wire        tx_last,
    // Fast TX Link Command bypass (Gen 2).
    input  wire        tx_lc_valid = 1'b0,
    output wire        tx_lc_ready,
    input  wire [31:0] tx_lc_data  = 32'd0,

    // Link layer RX (valid-only main stream + Gen 2 fast source_lc bypass).
    output wire        rx_valid,
    output wire [31:0] rx_data,
    output wire        rx_hi_valid,
    output wire [31:0] rx_hi_data,
    output wire [3:0]  rx_ctrl,
    output wire        rx_lc_valid,
    input  wire        rx_lc_ready,
    output wire [31:0] rx_lc_data,

    // LTSSM / link control and status.
    input  wire        directed_recovery,
    input  wire        link_activity,
    input  wire        lgo_u1,
    input  wire        lgo_u2,
    input  wire        lgo_u3,
    input  wire        lpma,
    input  wire        tx_pending,
    input  wire [7:0]  u2_timeout,
    input  wire        directed_loopback,
    input  wire        loopback_capable,
    input  wire        remote_wakeup_req,
    output wire        phy_ready,
    output wire        gen2_active,
    output wire        u0,
    output wire        recovery,
    output wire        polling_idle,
    output wire        ess_inactive,
    output wire        hot_reset,
    output wire        loopback,
    output wire        compliance,
    output wire        warm_reset,
    output wire [15:0] compliance_ping_count,
    output wire [15:0] rx_error_count,
    output wire        u1,
    output wire        u2,
    output wire        u3,
    output wire [4:0]  ltssm_state,
    output wire [63:0] dbg_phy,
    output wire [21:0] dbg_clk_cnt,
    input  wire [31:0] dbg_ctrl,
    output wire [31:0] dbg_stat,
    output wire        link_reset,
    input  wire        tx_quad_valid = 1'b0,
    input  wire [63:0] tx_quad_data = 64'd0
);
    import usb3_pkg::*;

    function automatic logic [7:0] gray2bin8(input logic [7:0] g);
        logic [7:0] b;
        begin
            b[7] = g[7];
            for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ g[i];
            gray2bin8 = b;
        end
    endfunction

    // -------------------------------------------------------------------------
    // GTXE2 clocks, resets, and 80-bit line-code interface.
    // -------------------------------------------------------------------------
    logic tx_clk, rx_clk;
    logic tx_path_rst, rx_path_rst;
    logic gt_phy_ready, pll_lock;
    logic tx_init_done, rx_init_done;
    logic [79:0] g1_tx_code_w, g2_tx_code_w, tx_code_mux_w;
    logic        g2_tx_valid_w;
    logic [79:0] rx_code_w;
    logic rx_elecidle_raw;
    logic rx_realign_raw;
    logic [2:0] rx_bufstatus_raw;
    logic rx_cdrlock_raw;
    logic [4:0] ltssm_state_prev_q;
    logic       rx_reinit_w;
    logic       vio_disconnect_w;
    logic       vio_reinit_d_q, vio_reinit_pulse_w;
    logic       vio_drp_go_d_q, vio_drp_en_w;
    logic [15:0] dbg_drp_do_w;
    logic        dbg_drp_rdy_w;
    logic [15:0] dbg_drp_do_q;
    logic [7:0]  dbg_drp_cnt_q;
    (* ASYNC_REG = "TRUE" *) logic       rx_realign_s1_q, rx_realign_s2_q;
    (* ASYNC_REG = "TRUE" *) logic [2:0] rx_bufstatus_s1_q, rx_bufstatus_s2_q;
    (* ASYNC_REG = "TRUE" *) logic       rx_cdrlock_s1_q, rx_cdrlock_s2_q;
    logic [7:0] tx_cyc_bin_q, tx_cyc_gray_q;
    logic [7:0] rx_cyc_bin_q, rx_cyc_gray_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] tx_cyc_gray_s1_q, tx_cyc_gray_s2_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] rx_cyc_gray_s1_q, rx_cyc_gray_s2_q;
    logic [7:0]  tx_cyc_last_q, rx_cyc_last_q;
    logic [10:0] tx_cyc_cnt_q, rx_cyc_cnt_q;
    logic [79:0] lb_rd_data_w, lb_code_q;
    logic lb_rd_valid_w, lb_rd_empty_w, lb_wr_full_w;

    // -------------------------------------------------------------------------
    // Training, LFPS, SSP Polling, and LTSSM signals.
    // -------------------------------------------------------------------------
    logic lfps_tx_polling, lfps_rx_polling, lfps_tx_exit;
    logic ltssm_lfps_tx_idle, ltssm_serdes_rx_align;
    logic lfps_rx_u1_exit, lfps_rx_u2_exit, lfps_rx_ping, lfps_rx_reset;
    logic rx_errors_rx, rx_errors_g1_sys, rx_errors_g2_sys, rx_errors_eff_sys;
    logic [4:0] rx_err_hold_q;
    (* ASYNC_REG = "TRUE" *) logic rx_errors_sync1_q, rx_errors_sync2_q;
    logic lfps_tx_g1, lfps_tx_idle_g1;
    logic [19:0] lfps_tx_pattern_g1;
    logic [15:0] lfps_tx_count;
    logic rx_idle_filtered;

    // SSP Polling signals.
    logic ssp_polling_w, ssp_tx_active_w, ssp_tx_lfps_w;
    logic ssp_done_w, ssp_fallback_w, ssp_fail_w, ssp_gen2_w;
    logic [3:0] ssp_state_w;
    logic gen2_active_w;

    // LFPS square wave clock (~20.8 MHz) shared for SSP bursts.
    logic [2:0] ssp_lfps_div_q;
    logic       ssp_lfps_clk_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ssp_lfps_div_q <= 3'd0;
            ssp_lfps_clk_q <= 1'b0;
        end else if (ssp_lfps_div_q == 3'd2) begin
            ssp_lfps_div_q <= 3'd0;
            ssp_lfps_clk_q <= ~ssp_lfps_clk_q;
        end else begin
            ssp_lfps_div_q <= ssp_lfps_div_q + 3'd1;
        end
    end

    wire        lfps_tx_eff      = ssp_tx_active_w ? ssp_tx_lfps_w : lfps_tx_g1;
    wire        lfps_tx_idle_eff = ssp_tx_active_w ? ~ssp_tx_lfps_w : lfps_tx_idle_g1;
    wire [19:0] lfps_tx_pat_eff  = ssp_tx_active_w ? {20{ssp_lfps_clk_q}} : lfps_tx_pattern_g1;

    logic ts_start_tseq, ts_start_ts1, ts_start_ts2;
    logic ts_abort, ts_active_g1, ts_valid_g1, ts_done_g1, ts_first_g1, ts_last_g1;
    logic [31:0] ts_data_g1;
    logic [3:0]  ts_ctrl_g1;
    logic ts_rx_ts1_g1, ts_rx_ts1_inv_g1, ts_rx_ts2_g1;
    logic [7:0] ts_rx_ts2_cfg_g1;
    logic ts_tx_tseq;
    logic ltssm_rx_polarity;
    logic ts_tx_ts2_reset_w, ts_tx_ts2_loopback_w, ts_tx_ts2_scrambling_w;

    // Gen 2 PIPE signals.
    logic g2_ts_tx_done_w, g2_ts_rx_ts1_w, g2_ts_rx_ts2_w;
    logic [7:0] g2_ts_rx_cfg_w;
    logic g2_idle_hs_done_w, g2_rx_aligned_w, g2_rx_locked_w;
    logic g2_link_tx_ready_w;
    logic g2_link_rx_valid_w;
    logic [31:0] g2_link_rx_data_w;
    logic [3:0]  g2_link_rx_ctrl_w;
    logic [15:0] g2_dbg_blk_cnt_w, g2_dbg_herr_cnt_w, g2_dbg_ferr_cnt_w;

    logic idle_handshake, idle_hs_done_g1;
    logic ltssm_tx_ready, ltssm_rx_ready;

    // Select active Gen 1 vs Gen 2 LTSSM feedback.
    wire ts_tx_done_eff      = gen2_active_w ? g2_ts_tx_done_w    : ts_done_g1;
    wire ts_rx_ts1_eff       = gen2_active_w ? g2_ts_rx_ts1_w     : ts_rx_ts1_g1;
    wire ts_rx_ts1_inv_eff   = gen2_active_w ? 1'b0               : ts_rx_ts1_inv_g1;
    wire ts_rx_ts2_eff       = gen2_active_w ? g2_ts_rx_ts2_w     : ts_rx_ts2_g1;
    wire [7:0] ts_rx_cfg_eff = gen2_active_w ? g2_ts_rx_cfg_w     : ts_rx_ts2_cfg_g1;
    wire idle_hs_done_eff    = gen2_active_w ? g2_idle_hs_done_w  : idle_hs_done_g1;
    wire ts_active_eff       = gen2_active_w ? 1'b0               : ts_active_g1;

    // Track Gen 2 TX training state directly from LTSSM state for usb3_gen2_pipe.
    wire g2_ts_tseq_w = (ltssm_state == 5'd2); // ST_POLL_RXEQ
    wire g2_ts_ts1_w  = (ltssm_state == 5'd3) || (ltssm_state == 5'd7); // POLL_ACTIVE / REC_ACTIVE
    wire g2_ts_ts2_w  = (ltssm_state == 5'd4) || (ltssm_state == 5'd8) || (ltssm_state == 5'd14);

    // -------------------------------------------------------------------------
    // Gen 1 link-side datapath (4 symbols @ 125 MHz).
    // -------------------------------------------------------------------------
    logic [31:0] raw_data_w, scr_data_w, pipe_data_w;
    logic [3:0]  raw_ctrl_w, scr_ctrl_w, pipe_ctrl_w;
    logic        raw_first_w, raw_last_w, pipe_valid_w, pipe_first_w, pipe_last_w;
    logic        tx_scrambler_clear_w, tx_scrambler_ce_w;
    logic        skp_s_ready_w;
    logic        dec_error_w;
    logic        dec_valid_w;
    logic        rx_skp_valid_w;
    logic [31:0] rx_skp_data_w;
    logic [3:0]  rx_skp_ctrl_w;
    logic        rx_fifo_full_w, rx_fifo_rd_valid_w, rx_fifo_rd_empty_w;
    logic [35:0] rx_fifo_rd_data_w;
    logic [7:0]  rx_err_bin_q, rx_err_gray_q;
    (* ASYNC_REG = "TRUE" *) logic [7:0] rx_err_gray_sync1_q, rx_err_gray_sync2_q;
    (* keep = "true" *) logic [15:0] rx_error_count_q;
    logic [7:0]  rx_err_bin_next_w, rx_err_bin_sync_w, rx_err_delta_w, rx_err_bin_last_q;
    logic        align_valid_w, align_valid_q;
    logic [31:0] align_data_w, align_data_q;
    logic [3:0]  align_ctrl_w, align_ctrl_q;
    logic [31:0] desc_data_w, desc_data_q;
    logic [3:0]  desc_ctrl_w, desc_ctrl_q;
    logic        desc_valid_q;
    logic        frame_valid_w;
    logic [31:0] frame_data_w;
    logic [3:0]  frame_ctrl_w;

    // -------------------------------------------------------------------------
    // GTXE2 Dual-Speed SerDes wrapper.
    // -------------------------------------------------------------------------
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ltssm_state_prev_q <= 5'd0;
            vio_reinit_d_q     <= 1'b0;
            vio_drp_go_d_q     <= 1'b0;
            dbg_drp_do_q       <= 16'd0;
            dbg_drp_cnt_q      <= 8'd0;
        end else begin
            ltssm_state_prev_q <= ltssm_state;
            vio_reinit_d_q     <= dbg_ctrl[1];
            vio_drp_go_d_q     <= dbg_ctrl[5];
            if (dbg_drp_rdy_w) begin
                dbg_drp_do_q  <= dbg_drp_do_w;
                dbg_drp_cnt_q <= dbg_drp_cnt_q + 8'd1;
            end
        end
    end
    assign vio_disconnect_w   = dbg_ctrl[0];
    assign vio_reinit_pulse_w = dbg_ctrl[1] & ~vio_reinit_d_q;
    assign vio_drp_en_w       = dbg_ctrl[5] & ~vio_drp_go_d_q;
    assign rx_reinit_w        = ((ltssm_state == 5'd0) && (ltssm_state_prev_q != 5'd0)) ||
                                vio_reinit_pulse_w;

    // Synchronize mode selects in their destination domains, including raw echo.
    (* ASYNC_REG = "TRUE" *) logic g2_tx_sel_s1_q, g2_tx_sel_s2_q;
    (* ASYNC_REG = "TRUE" *) logic lb_tx_s1_q, lb_tx_s2_q, lb_rx_s1_q, lb_rx_s2_q;
    always_ff @(posedge tx_clk) begin
        if (tx_path_rst) begin
            g2_tx_sel_s1_q <= 1'b0;
            g2_tx_sel_s2_q <= 1'b0;
        end else begin
            g2_tx_sel_s1_q <= gen2_active_w;
            g2_tx_sel_s2_q <= g2_tx_sel_s1_q;
        end
    end

    always_ff @(posedge tx_clk) begin
        lb_tx_s1_q <= !tx_path_rst && loopback;
        lb_tx_s2_q <= !tx_path_rst && lb_tx_s1_q;
    end
    always_ff @(posedge rx_clk) begin
        lb_rx_s1_q <= !rx_path_rst && loopback;
        lb_rx_s2_q <= !rx_path_rst && lb_rx_s1_q;
    end

    assign tx_code_mux_w = lb_tx_s2_q     ? lb_code_q    :
                           g2_tx_sel_s2_q ? g2_tx_code_w : g1_tx_code_w;

    usb3_gtx10g_serdes #(
        .USE_FABRIC_REFCLK (USE_FABRIC_REFCLK),
        .USE_NORTH_REFCLK  (USE_NORTH_REFCLK),
        .RXCDR_CFG_GEN1    (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2    (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2   (ENABLE_DFE_GEN2)
    ) u_gt (
        .sys_clk        (sys_clk),
        .rst            (sys_rst),
        .refclk_p       (refclk_p),
        .refclk_n       (refclk_n),
        .refclk_fabric  (refclk_fabric),
        .oob_clk        (oob_clk),
        .rate_10g       (gen2_active_w),
        .rx_eq_training (g2_ts_tseq_w),
        .tx_polarity    (tx_polarity),
        .rx_polarity    (rx_polarity ^ ltssm_rx_polarity),
        .rx_align       (ltssm_serdes_rx_align & ~gen2_active_w),
        .tx_elecidle    (lfps_tx_idle_eff),
        .tx_lfps        (lfps_tx_eff),
        .tx_pattern     (lfps_tx_pat_eff),
        .tx_code        (tx_code_mux_w),
        .rx_code        (rx_code_w),
        .rx_elecidle    (rx_elecidle_raw),
        .rx_reinit      (rx_reinit_w),
        .dbg_disconnect (vio_disconnect_w),
        .dbg_rxcdr_hold (dbg_ctrl[4]),
        .dbg_cdr_ovrd   (dbg_ctrl[2]),
        .dbg_dfe_en     (dbg_ctrl[3]),
        .dbg_drp_en     (vio_drp_en_w),
        .dbg_drp_we     (dbg_ctrl[6]),
        .dbg_drp_addr   (dbg_ctrl[15:7]),
        .dbg_drp_di     (dbg_ctrl[31:16]),
        .dbg_drp_do     (dbg_drp_do_w),
        .dbg_drp_rdy    (dbg_drp_rdy_w),
        .tx_p           (tx_p),
        .tx_n           (tx_n),
        .rx_p           (rx_p),
        .rx_n           (rx_n),
        .tx_clk         (tx_clk),
        .rx_clk         (rx_clk),
        .pll_lock       (pll_lock),
        .tx_init_done   (tx_init_done),
        .rx_init_done   (rx_init_done),
        .phy_ready      (gt_phy_ready),
        .rx_realign     (rx_realign_raw),
        .rx_bufstatus   (rx_bufstatus_raw),
        .rx_cdrlock     (rx_cdrlock_raw)
    );

    // Loopback slave 80-bit raw echo FIFO.
    usb3_async_fifo #(
        .DATA_WIDTH (80),
        .ADDR_WIDTH (4)
    ) u_loopback_fifo (
        .wr_clk   (rx_clk),
        .wr_rst   (rx_path_rst),
        .wr_en    (lb_rx_s2_q),
        .wr_data  (rx_code_w),
        .wr_full  (lb_wr_full_w),
        .rd_clk   (tx_clk),
        .rd_rst   (tx_path_rst),
        .rd_en    (~lb_rd_empty_w),
        .rd_data  (lb_rd_data_w),
        .rd_valid (lb_rd_valid_w),
        .rd_empty (lb_rd_empty_w)
    );

    always_ff @(posedge tx_clk) begin
        if (tx_path_rst) lb_code_q <= 80'd0;
        else if (lb_rd_valid_w) lb_code_q <= lb_rd_data_w;
    end

    // Reset synchronizers for transceiver clock domains (local pipeline flops
    // per domain break high-fanout synchronous reset routing).
    logic tx_path_rst_raw_w, rx_path_rst_raw_w;
    (* max_fanout = 64 *) logic tx_path_rst_g1_q, tx_path_rst_g2_q;
    (* max_fanout = 64 *) logic rx_path_rst_g1_q, rx_path_rst_g2_q;

    usb3_reset_sync u_tx_path_rst (
        .clk        (tx_clk),
        .pll_locked (~sys_rst & tx_init_done),
        .rst        (tx_path_rst_raw_w)
    );

    usb3_reset_sync u_rx_path_rst (
        .clk        (rx_clk),
        .pll_locked (~sys_rst & rx_init_done),
        .rst        (rx_path_rst_raw_w)
    );

    always_ff @(posedge tx_clk) begin
        tx_path_rst_g1_q <= tx_path_rst_raw_w;
        tx_path_rst_g2_q <= tx_path_rst_raw_w;
    end
    always_ff @(posedge rx_clk) begin
        rx_path_rst_g1_q <= rx_path_rst_raw_w;
        rx_path_rst_g2_q <= rx_path_rst_raw_w;
    end
    assign tx_path_rst = tx_path_rst_g1_q;
    assign rx_path_rst = rx_path_rst_g1_q;

    assign phy_ready   = gt_phy_ready;
    assign gen2_active = gen2_active_w;

    // -------------------------------------------------------------------------
    // LFPS TX/RX, RX idle filter, and SSP Polling (SCD1/SCD2 + LBPM).
    // -------------------------------------------------------------------------
    usb3_lfps_tx u_lfps_tx (
        .clk         (sys_clk),
        .rst         (sys_rst),
        .enable      (lfps_tx_polling),
        .exit_active (lfps_tx_exit),
        .idle_req    (ltssm_lfps_tx_idle),
        .tx_lfps     (lfps_tx_g1),
        .tx_idle     (lfps_tx_idle_g1),
        .tx_pattern  (lfps_tx_pattern_g1),
        .tx_count    (lfps_tx_count)
    );

    usb3_rx_idle_filter u_rx_idle_filter (
        .clk         (sys_clk),
        .rst         (sys_rst),
        .rx_elecidle (rx_elecidle_raw),
        .rx_idle     (rx_idle_filtered)
    );

    assign rx_errors_eff_sys = gen2_active_w ? rx_errors_g2_sys : rx_errors_g1_sys;

    usb3_lfps_rx u_lfps_rx (
        .clk        (sys_clk),
        .rst        (sys_rst),
        .rx_idle    (rx_idle_filtered),
        .rx_errors  (rx_errors_eff_sys),
        .rx_polling (lfps_rx_polling),
        .rx_u1_exit (lfps_rx_u1_exit),
        .rx_u2_exit (lfps_rx_u2_exit),
        .rx_ping    (lfps_rx_ping),
        .rx_reset   (lfps_rx_reset)
    );

    usb3_ssp_polling #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (TIMER_SCALE),
        .GEN2_CAPABLE (GEN2_CAPABLE)
    ) u_ssp_polling (
        .clk         (sys_clk),
        .rst         (sys_rst),
        .start       (ssp_polling_w),
        .rx_idle     (rx_idle_filtered),
        .tx_active   (ssp_tx_active_w),
        .tx_lfps     (ssp_tx_lfps_w),
        .done        (ssp_done_w),
        .ss_fallback (ssp_fallback_w),
        .fail        (ssp_fail_w),
        .gen2        (ssp_gen2_w),
        .state       (ssp_state_w)
    );

    // -------------------------------------------------------------------------
    // Gen 2x1 128b/132b PIPE (parallel to Gen 1 PIPE).
    // -------------------------------------------------------------------------
    wire g2_stream_active_w;
    usb3_gen2_pipe #(
        .DW        (80),
        .WIDE_BULK (WIDE_BULK),
        .EARLY_BULK_IN (EARLY_BULK_IN),
        .TSEQ_SETS (TSEQ_SETS_GEN2),
        .TS_SETS   (16)
    ) u_gen2_pipe (
        .sys_clk             (sys_clk),
        .sys_rst             (sys_rst),
        .tx_clk              (tx_clk),
        .tx_rst              (tx_path_rst_g2_q),
        .rx_clk              (rx_clk),
        .rx_rst              (rx_path_rst_g2_q),
        .gen2_active         (gen2_active_w),
        .ts_tx_tseq          (g2_ts_tseq_w),
        .ts_tx_ts1           (g2_ts_ts1_w),
        .ts_tx_ts2           (g2_ts_ts2_w),
        .ts_tx_ts2_reset     (ts_tx_ts2_reset_w),
        .ts_tx_ts2_loopback  (ts_tx_ts2_loopback_w),
        .idle_handshake      (idle_handshake),
        .tx_ready            (ltssm_tx_ready),
        .rx_ready            (ltssm_rx_ready),
        .ts_tx_done          (g2_ts_tx_done_w),
        .ts_rx_ts1           (g2_ts_rx_ts1_w),
        .ts_rx_ts2           (g2_ts_rx_ts2_w),
        .ts_rx_ts2_link_cfg  (g2_ts_rx_cfg_w),
        .idle_handshake_done (g2_idle_hs_done_w),
        .rx_aligned_sys      (g2_rx_aligned_w),
        .rx_locked_sys       (g2_rx_locked_w),
        .rx_stream_active_sys(g2_stream_active_w),
        .rx_errors_sys       (rx_errors_g2_sys),
        .link_tx_valid       (tx_valid),
        .link_tx_ready       (g2_link_tx_ready_w),
        .link_tx_data        (tx_data),
        .link_tx_hi_valid    (tx_hi_valid && gen2_active_w),
        .link_tx_hi_data     (tx_hi_data),
        .link_tx_quad_valid  (tx_quad_valid && gen2_active_w),
        .link_tx_quad_data   (tx_quad_data),
        .link_tx_ctrl        (tx_ctrl),
        .link_tx_lc_valid    (tx_lc_valid),
        .link_tx_lc_ready    (tx_lc_ready),
        .link_tx_lc_data     (tx_lc_data),
        .link_rx_valid       (g2_link_rx_valid_w),
        .link_rx_data        (g2_link_rx_data_w),
        .link_rx_hi_valid    (rx_hi_valid),
        .link_rx_hi_data     (rx_hi_data),
        .link_rx_ctrl        (g2_link_rx_ctrl_w),
        .link_lc_valid       (rx_lc_valid),
        .link_lc_ready       (rx_lc_ready),
        .link_lc_data        (rx_lc_data),
        .raw_tx_valid        (g2_tx_valid_w),
        .raw_tx_data         (g2_tx_code_w),
        .raw_rx_valid        (1'b1),
        .raw_rx_data         (rx_code_w),
        .dbg_rx_blk_cnt      (g2_dbg_blk_cnt_w),
        .dbg_rx_hdr_err_cnt  (g2_dbg_herr_cnt_w),
        .dbg_rx_frm_err_cnt  (g2_dbg_ferr_cnt_w)
    );

    // -------------------------------------------------------------------------
    // Gen 1 training sequence generator/detector & dual-speed LTSSM.
    // -------------------------------------------------------------------------
    usb3_gen1_training80 #(
        .TSEQ_SETS (TSEQ_SETS_GEN1)
    ) u_ts_gen (
        .clk            (sys_clk),
        .rst            (sys_rst),
        .start_tseq     (ts_start_tseq & ~gen2_active_w),
        .start_ts1      (ts_start_ts1  & ~gen2_active_w),
        .start_ts2      (ts_start_ts2  & ~gen2_active_w),
        .abort          (ts_abort | gen2_active_w),
        .ts2_reset      (ts_tx_ts2_reset_w),
        .ts2_loopback   (ts_tx_ts2_loopback_w),
        .ts2_scrambling (ts_tx_ts2_scrambling_w),
        .tx_ready       (skp_s_ready_w),
        .valid          (ts_valid_g1),
        .data           (ts_data_g1),
        .ctrl           (ts_ctrl_g1),
        .first          (ts_first_g1),
        .last           (ts_last_g1),
        .done           (ts_done_g1),
        .active         (ts_active_g1)
    );

    usb3_ts_detect u_ts_detect (
        .clk             (sys_clk),
        .rst             (sys_rst),
        .valid           (align_valid_q & ~gen2_active_w),
        .data            (align_data_q),
        .ctrl            (align_ctrl_q),
        .rx_ts1          (ts_rx_ts1_g1),
        .rx_ts1_inv      (ts_rx_ts1_inv_g1),
        .rx_ts2          (ts_rx_ts2_g1),
        .rx_ts2_link_cfg (ts_rx_ts2_cfg_g1)
    );

    // VIO-only lab commands: single local Recovery on a rising command;
    // compare baseline vs bounded TS2 retry. Production stub drives zero. The
    // low 16 bits must be zero so these commands cannot issue a DRP access.
    wire lab_recovery_w = (dbg_ctrl == 32'he5010000) || (dbg_ctrl == 32'he5020000);
    logic lab_recovery_d, rec_short_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            lab_recovery_d <= 1'b0;
            rec_short_q <= 1'b0;
        end else begin
            lab_recovery_d <= lab_recovery_w;
            if (u0) rec_short_q <= (dbg_ctrl == 32'he5010000);
        end
    end
    wire lab_recovery_pulse = u0 && gen2_active_w && lab_recovery_w && !lab_recovery_d;

    usb3_ltssm #(
        .SYS_CLK_HZ   (125_000_000),
        .TIMER_SCALE  (TIMER_SCALE),
        .GEN2_CAPABLE (GEN2_CAPABLE)
    ) u_ltssm (
        .clk                   (sys_clk),
        .rst                   (sys_rst | vio_disconnect_w),
        .lfps_tx_count         (lfps_tx_count),
        .lfps_rx_polling       (lfps_rx_polling),
        .lfps_rx_u1_exit       (lfps_rx_u1_exit),
        .lfps_rx_u2_exit       (lfps_rx_u2_exit),
        .rx_idle               (rx_idle_filtered),
        .lfps_rx_ping          (lfps_rx_ping),
        .lfps_rx_reset         (lfps_rx_reset),
        .lfps_tx_burst         (lfps_tx_eff),
        .ts_active             (ts_active_eff),
        .ts_tx_done            (ts_tx_done_eff),
        .ts_rx_ts1             (ts_rx_ts1_eff),
        .ts_rx_ts1_inv         (ts_rx_ts1_inv_eff),
        .ts_rx_ts2             (ts_rx_ts2_eff),
        .ts_rx_ts2_link_cfg    (ts_rx_cfg_eff),
        .idle_handshake_done   (idle_hs_done_eff),
        .phy_ready             (gt_phy_ready & ~rx_reinit_w),
        .ssp_done              (ssp_done_w),
        .ssp_fallback          (ssp_fallback_w),
        .ssp_fail              (ssp_fail_w),
        .ssp_gen2              (ssp_gen2_w),
        .directed_recovery     (directed_recovery || lab_recovery_pulse),
        .rec_ts2_retry         (!rec_short_q),
        .rx_stream_active      (g2_stream_active_w),
        .link_activity         (link_activity),
        .lgo_u1                (lgo_u1),
        .lgo_u2                (lgo_u2),
        .lgo_u3                (lgo_u3),
        .lpma                  (lpma),
        .tx_pending            (tx_pending),
        .u2_timeout            (u2_timeout),
        .directed_loopback     (directed_loopback),
        .loopback_capable      (loopback_capable),
        .remote_wakeup_req     (remote_wakeup_req),
        .lfps_tx_polling       (lfps_tx_polling),
        .lfps_tx_exit          (lfps_tx_exit),
        .lfps_tx_idle          (ltssm_lfps_tx_idle),
        .serdes_rx_align       (ltssm_serdes_rx_align),
        .ts_tx_tseq            (ts_tx_tseq),
        .ts_abort              (ts_abort),
        .ts_start_tseq         (ts_start_tseq),
        .ts_start_ts1          (ts_start_ts1),
        .ts_start_ts2          (ts_start_ts2),
        .ts_tx_ts2_reset       (ts_tx_ts2_reset_w),
        .ts_tx_ts2_loopback    (ts_tx_ts2_loopback_w),
        .ts_tx_ts2_scrambling  (ts_tx_ts2_scrambling_w),
        .idle_handshake        (idle_handshake),
        .tx_ready              (ltssm_tx_ready),
        .rx_ready              (ltssm_rx_ready),
        .u0                    (u0),
        .recovery              (recovery),
        .polling_idle          (polling_idle),
        .ess_inactive          (ess_inactive),
        .hot_reset             (hot_reset),
        .loopback              (loopback),
        .compliance            (compliance),
        .warm_reset            (warm_reset),
        .compliance_ping_count (compliance_ping_count),
        .u1                    (u1),
        .u2                    (u2),
        .u3                    (u3),
        .rx_polarity           (ltssm_rx_polarity),
        .link_reset            (link_reset),
        .ssp_polling           (ssp_polling_w),
        .gen2_active           (gen2_active_w),
        .rx_keep               (),
        .state                 (ltssm_state)
    );

    // -------------------------------------------------------------------------
    // Gen 1 TX: scramble four symbols per sys_clk before packing for the GT.
    // -------------------------------------------------------------------------
    assign tx_scrambler_clear_w = ~(ltssm_tx_ready | idle_handshake) | ts_active_g1 | gen2_active_w;

    always_comb begin
        if (ltssm_tx_ready && tx_valid && !gen2_active_w) begin
            raw_data_w  = tx_data;
            raw_ctrl_w  = tx_ctrl;
            raw_first_w = tx_first;
            raw_last_w  = tx_last;
        end else begin
            raw_data_w  = 32'h0000_0000;
            raw_ctrl_w  = 4'b0000;
            raw_first_w = 1'b0;
            raw_last_w  = 1'b0;
        end
    end

    usb3_scrambler #(
        .INIT_STATE (16'h7DBD)
    ) u_tx_scrambler (
        .clk      (sys_clk),
        .rst      (sys_rst),
        .clear    (tx_scrambler_clear_w),
        .ce       (tx_scrambler_ce_w),
        .enable   (1'b1),
        .data_in  (raw_data_w),
        .ctrl_in  (raw_ctrl_w),
        .data_out (scr_data_w),
        .ctrl_out (scr_ctrl_w)
    );

    assign tx_scrambler_ce_w = ~ts_active_g1 & skp_s_ready_w & ~gen2_active_w;

    always_comb begin
        if (compliance) begin
            pipe_valid_w = 1'b1;
            pipe_data_w  = compliance_ping_count[0] ? 32'hBCBC_BCBC : 32'h4A4A_4A4A;
            pipe_ctrl_w  = compliance_ping_count[0] ? 4'b1111 : 4'b0000;
            pipe_first_w = 1'b0;
            pipe_last_w  = 1'b0;
        end else if (ts_active_g1) begin
            pipe_valid_w = ts_valid_g1;
            pipe_data_w  = ts_data_g1;
            pipe_ctrl_w  = ts_ctrl_g1;
            pipe_first_w = ts_first_g1;
            pipe_last_w  = ts_last_g1;
        end else begin
            pipe_valid_w = 1'b1;
            pipe_data_w  = scr_data_w;
            pipe_ctrl_w  = scr_ctrl_w;
            pipe_first_w = (ltssm_tx_ready && tx_valid) ? tx_first : 1'b0;
            pipe_last_w  = (ltssm_tx_ready && tx_valid) ? tx_last  : 1'b0;
        end
    end

    assign tx_ready = gen2_active_w ? (ltssm_tx_ready & g2_link_tx_ready_w) :
                                      (ltssm_tx_ready & ~ts_active_g1 & skp_s_ready_w);

    // Stop both sides of each Gen 1 FIFO during Gen 2 and GT re-lock.
    // TX and RX resets are independent: an RX-only reinit must not stop TX.
    wire g1_tx_sys_rst = sys_rst || gen2_active_w || !tx_init_done;
    wire g1_rx_sys_rst = sys_rst || gen2_active_w || !rx_init_done;
    wire g1_tx_rst, g1_rx_rst;
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_g1_tx_reset (
        .clk(tx_clk), .pll_locked(!g1_tx_sys_rst), .rst(g1_tx_rst));
    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_g1_rx_reset (
        .clk(rx_clk), .pll_locked(!g1_rx_sys_rst), .rst(g1_rx_rst));
    usb3_gen1_tx80 u_g1_tx (
        .sys_clk(sys_clk), .sys_rst(g1_tx_sys_rst),
        .tx_clk(tx_clk), .tx_rst(g1_tx_rst || tx_path_rst),
        .tseq(ts_tx_tseq && ts_active_g1),
        .enable_skp(!ts_tx_tseq && !compliance),
        .s_valid(pipe_valid_w), .s_ready(skp_s_ready_w),
        .s_data(pipe_data_w), .s_ctrl(pipe_ctrl_w),
        .s_first(pipe_first_w), .s_last(pipe_last_w),
        .tx_code(g1_tx_code_w)
    );
    wire [35:0] rx_debug_word;
    usb3_gen1_rx80 u_g1_rx (
        .sys_clk(sys_clk), .sys_rst(g1_rx_sys_rst),
        .rx_clk(rx_clk), .rx_rst(g1_rx_rst || rx_path_rst),
        .rx_code(rx_code_w), .dec_valid(dec_valid_w), .dec_error(dec_error_w),
        .packed_valid(rx_skp_valid_w), .packed_low(rx_debug_word),
        .fifo_full(rx_fifo_full_w), .fifo_empty(rx_fifo_rd_empty_w),
        .m_valid(rx_fifo_rd_valid_w), .m_word(rx_fifo_rd_data_w)
    );
    assign {rx_skp_ctrl_w, rx_skp_data_w} = rx_debug_word;

    // 8b/10b decode-error counter & Warm Reset error activity level (Gen 1).
    assign rx_err_bin_next_w = rx_err_bin_q + ((dec_valid_w && dec_error_w) ? 8'd1 : 8'd0);

    always_ff @(posedge rx_clk) begin
        if (rx_path_rst) begin
            rx_err_bin_q  <= 8'd0;
            rx_err_gray_q <= 8'd0;
            rx_err_hold_q <= 5'd0;
        end else begin
            rx_err_bin_q  <= rx_err_bin_next_w;
            rx_err_gray_q <= rx_err_bin_next_w ^ (rx_err_bin_next_w >> 1);
            if (dec_valid_w && dec_error_w) rx_err_hold_q <= 5'd16;
            else if (rx_err_hold_q != 5'd0) rx_err_hold_q <= rx_err_hold_q - 5'd1;
        end
    end
    assign rx_errors_rx = (rx_err_hold_q != 5'd0);

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            rx_err_gray_sync1_q <= 8'd0;
            rx_err_gray_sync2_q <= 8'd0;
            rx_err_bin_last_q   <= 8'd0;
            rx_error_count_q    <= 16'd0;
            rx_errors_sync1_q   <= 1'b0;
            rx_errors_sync2_q   <= 1'b0;
        end else begin
            rx_err_gray_sync1_q <= rx_err_gray_q;
            rx_err_gray_sync2_q <= rx_err_gray_sync1_q;
            rx_err_bin_last_q   <= rx_err_bin_sync_w;
            rx_error_count_q    <= rx_error_count_q + {8'd0, rx_err_delta_w};
            rx_errors_sync1_q   <= rx_errors_rx;
            rx_errors_sync2_q   <= rx_errors_sync1_q;
        end
    end

    assign rx_err_bin_sync_w = gray2bin8(rx_err_gray_sync2_q);
    assign rx_err_delta_w    = rx_err_bin_sync_w - rx_err_bin_last_q;
    assign rx_error_count    = rx_error_count_q;
    assign rx_errors_g1_sys  = rx_errors_sync2_q;

    usb3_word_aligner u_word_aligner (
        .clk       (sys_clk),
        .rst       (sys_rst),
        .enable    (~gen2_active_w),
        .in_valid  (rx_fifo_rd_valid_w & ~gen2_active_w),
        .in_data   (rx_fifo_rd_data_w[31:0]),
        .in_ctrl   (rx_fifo_rd_data_w[35:32]),
        .out_valid (align_valid_w),
        .out_data  (align_data_w),
        .out_ctrl  (align_ctrl_w)
    );

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            align_valid_q <= 1'b0;
            align_data_q  <= 32'd0;
            align_ctrl_q  <= 4'd0;
        end else begin
            align_valid_q <= align_valid_w;
            align_data_q  <= align_data_w;
            align_ctrl_q  <= align_ctrl_w;
        end
    end

    usb3_scrambler #(
        .INIT_STATE (16'hFFFF)
    ) u_rx_descrambler (
        .clk      (sys_clk),
        .rst      (sys_rst),
        .clear    (1'b0),
        .ce       (align_valid_q),
        .enable   (1'b1),
        .data_in  (align_data_q),
        .ctrl_in  (align_ctrl_q),
        .data_out (desc_data_w),
        .ctrl_out (desc_ctrl_w)
    );

    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            desc_valid_q <= 1'b0;
            desc_data_q  <= 32'd0;
            desc_ctrl_q  <= 4'd0;
        end else begin
            desc_valid_q <= align_valid_q;
            desc_data_q  <= desc_data_w;
            desc_ctrl_q  <= desc_ctrl_w;
        end
    end

    usb3_word_aligner #(
        .FRAMING (1'b1)
    ) u_frame_aligner (
        .clk       (sys_clk),
        .rst       (sys_rst),
        .enable    ((ltssm_rx_ready | idle_handshake) & ~gen2_active_w),
        .in_valid  (desc_valid_q),
        .in_data   (desc_data_q),
        .in_ctrl   (desc_ctrl_q),
        .out_valid (frame_valid_w),
        .out_data  (frame_data_w),
        .out_ctrl  (frame_ctrl_w)
    );

    usb3_idle_handshake u_idle_handshake (
        .clk          (sys_clk),
        .rst          (sys_rst),
        .enable       (idle_handshake & ~gen2_active_w),
        .rx_valid     (desc_valid_q),
        .rx_data      (desc_data_q),
        .rx_ctrl      (desc_ctrl_q),
        .tx_idle_sent (idle_handshake & ~ts_active_g1 & skp_s_ready_w & ~gen2_active_w),
        .done         (idle_hs_done_g1)
    );

    // Mux Link Layer RX between Gen 2 and Gen 1 paths.
    assign rx_valid = gen2_active_w ? g2_link_rx_valid_w : (frame_valid_w & ltssm_rx_ready);
    assign rx_data  = gen2_active_w ? g2_link_rx_data_w  : frame_data_w;
    assign rx_ctrl  = gen2_active_w ? g2_link_rx_ctrl_w  : frame_ctrl_w;

    // -------------------------------------------------------------------------
    // Debug probe buses and clock counters.
    // -------------------------------------------------------------------------
    assign dbg_phy[0]     = pll_lock;
    assign dbg_phy[1]     = gt_phy_ready;
    assign dbg_phy[2]     = tx_init_done;
    assign dbg_phy[3]     = rx_init_done;
    assign dbg_phy[4]     = tx_path_rst;
    assign dbg_phy[5]     = rx_path_rst;
    assign dbg_phy[6]     = rx_elecidle_raw;
    assign dbg_phy[7]     = rx_idle_filtered;
    assign dbg_phy[8]     = lfps_rx_polling;
    assign dbg_phy[9]     = gen2_active_w;
    assign dbg_phy[10]    = g2_rx_aligned_w;
    assign dbg_phy[11]    = g2_rx_locked_w;
    assign dbg_phy[12]    = lfps_rx_reset;
    assign dbg_phy[13]    = lfps_tx_polling;
    assign dbg_phy[14]    = lfps_tx_idle_eff;
    assign dbg_phy[15]    = ssp_tx_active_w;
    assign dbg_phy[19:16] = ssp_state_w;
    assign dbg_phy[20]    = ts_rx_ts1_eff;
    assign dbg_phy[21]    = ts_rx_ts2_eff;
    assign dbg_phy[22]    = ts_tx_done_eff;
    assign dbg_phy[23]    = ssp_done_w;
    assign dbg_phy[24]    = ssp_fallback_w;
    assign dbg_phy[25]    = ltssm_tx_ready;
    assign dbg_phy[26]    = ltssm_rx_ready;
    assign dbg_phy[27]    = idle_handshake;
    assign dbg_phy[28]    = idle_hs_done_eff;
    assign dbg_phy[29]    = u0;
    assign dbg_phy[30]    = recovery;
    assign dbg_phy[31]    = polling_idle;
    assign dbg_phy[32]    = ess_inactive;
    assign dbg_phy[33]    = hot_reset;
    assign dbg_phy[34]    = loopback;
    assign dbg_phy[35]    = compliance;
    assign dbg_phy[36]    = warm_reset;
    assign dbg_phy[37]    = link_reset;
    assign dbg_phy[38]    = ltssm_rx_polarity;
    assign dbg_phy[39]    = rx_fifo_full_w;
    assign dbg_phy[40]    = rx_fifo_rd_valid_w;
    assign dbg_phy[41]    = rx_fifo_rd_empty_w;
    assign dbg_phy[42]    = rx_errors_eff_sys;
    assign dbg_phy[43]    = rx_realign_s2_q;
    assign dbg_phy[46:44] = rx_bufstatus_s2_q;
    assign dbg_phy[47]    = rx_cdrlock_s2_q;
    assign dbg_phy[63:48] = gen2_active_w ? g2_dbg_blk_cnt_w : lfps_tx_count;

    assign dbg_clk_cnt = {rx_cyc_cnt_q, tx_cyc_cnt_q};
    assign dbg_stat    = {gt_phy_ready, gen2_active_w, u0, ltssm_state,
                          dbg_drp_cnt_q, dbg_drp_do_q};

    wire [7:0] tx_cyc_next_w = tx_cyc_bin_q + 8'd1;
    wire [7:0] rx_cyc_next_w = rx_cyc_bin_q + 8'd1;
    always_ff @(posedge tx_clk) begin
        if (tx_path_rst) begin
            tx_cyc_bin_q  <= 8'd0;
            tx_cyc_gray_q <= 8'd0;
        end else begin
            tx_cyc_bin_q  <= tx_cyc_next_w;
            tx_cyc_gray_q <= tx_cyc_next_w ^ (tx_cyc_next_w >> 1);
        end
    end
    always_ff @(posedge rx_clk) begin
        if (rx_path_rst) begin
            rx_cyc_bin_q  <= 8'd0;
            rx_cyc_gray_q <= 8'd0;
        end else begin
            rx_cyc_bin_q  <= rx_cyc_next_w;
            rx_cyc_gray_q <= rx_cyc_next_w ^ (rx_cyc_next_w >> 1);
        end
    end
    wire [7:0] tx_cyc_sync_w = gray2bin8(tx_cyc_gray_s2_q);
    wire [7:0] rx_cyc_sync_w = gray2bin8(rx_cyc_gray_s2_q);
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            rx_realign_s1_q   <= 1'b0; rx_realign_s2_q   <= 1'b0;
            rx_bufstatus_s1_q <= 3'd0; rx_bufstatus_s2_q <= 3'd0;
            rx_cdrlock_s1_q   <= 1'b0; rx_cdrlock_s2_q   <= 1'b0;
            tx_cyc_gray_s1_q  <= 8'd0; tx_cyc_gray_s2_q  <= 8'd0;
            rx_cyc_gray_s1_q  <= 8'd0; rx_cyc_gray_s2_q  <= 8'd0;
            tx_cyc_last_q     <= 8'd0; rx_cyc_last_q     <= 8'd0;
            tx_cyc_cnt_q      <= 11'd0; rx_cyc_cnt_q     <= 11'd0;
        end else begin
            rx_realign_s1_q   <= rx_realign_raw;   rx_realign_s2_q   <= rx_realign_s1_q;
            rx_bufstatus_s1_q <= rx_bufstatus_raw; rx_bufstatus_s2_q <= rx_bufstatus_s1_q;
            rx_cdrlock_s1_q   <= rx_cdrlock_raw;   rx_cdrlock_s2_q   <= rx_cdrlock_s1_q;
            tx_cyc_gray_s1_q  <= tx_cyc_gray_q;    tx_cyc_gray_s2_q  <= tx_cyc_gray_s1_q;
            rx_cyc_gray_s1_q  <= rx_cyc_gray_q;    rx_cyc_gray_s2_q  <= rx_cyc_gray_s1_q;
            tx_cyc_last_q     <= tx_cyc_sync_w;
            rx_cyc_last_q     <= rx_cyc_sync_w;
            tx_cyc_cnt_q      <= tx_cyc_cnt_q + {3'd0, tx_cyc_sync_w - tx_cyc_last_q};
            rx_cyc_cnt_q      <= rx_cyc_cnt_q + {3'd0, rx_cyc_sync_w - rx_cyc_last_q};
        end
    end

    usb3_ila_rx u_ila_rx_debug (
        .clk      (rx_clk),
        .rx_code  (rx_code_w[19:0]),
        .rx_flags ({rx_err_bin_q, 1'b0, rx_errors_rx, rx_fifo_full_w,
                    rx_skp_valid_w, dec_valid_w, dec_error_w,
                    g2_tx_valid_w, rx_path_rst, 1'b0}),
        .rx_word  ({rx_skp_ctrl_w, rx_skp_data_w})
    );

endmodule

// The last 16 symbols of every TSEQ are D10.2. Represent this fixed tail
// by a tag on word 3 rather than spending four sys_clk cycles on it. This
// keeps even the longest SKP-free training burst ahead of a faster GT.
module usb3_gen1_training80 #(parameter int TSEQ_SETS = 65536) (
    input wire clk, rst, start_tseq, start_ts1, start_ts2, abort,
    input wire ts2_reset, ts2_loopback, ts2_scrambling, tx_ready,
    output wire valid, first, last, done, active,
    output wire [31:0] data,
    output wire [3:0] ctrl
);
    import usb3_pkg::*;
    logic tseq_q;
    logic [17:0] pos_q;
    wire ts_valid, ts_first, ts_last, ts_done, ts_active;
    wire [31:0] ts_data;
    wire [3:0] ts_ctrl;
    wire final_word = pos_q == 4*TSEQ_SETS-1;
    always_ff @(posedge clk) begin
        if (rst || abort) begin
            tseq_q <= 0;
            pos_q <= 0;
        end else if (start_tseq && !active) begin
            tseq_q <= 1;
            pos_q <= 0;
        end else if (tseq_q && tx_ready) begin
            pos_q <= pos_q + 1'b1;
            if (final_word) tseq_q <= 0;
        end
    end
    // The LTSSM may assert start_ts1 on the final accepted TSEQ word.
    usb3_ts_gen u_ts (
        .clk(clk), .rst(rst), .abort(abort), .start_tseq(1'b0),
        .start_ts1(start_ts1), .start_ts2(start_ts2), .tx_ready(tx_ready),
        .ts2_reset(ts2_reset), .ts2_loopback(ts2_loopback), .ts2_scrambling(ts2_scrambling),
        .valid(ts_valid), .first(ts_first), .last(ts_last), .done(ts_done),
        .active(ts_active), .data(ts_data), .ctrl(ts_ctrl)
    );
    assign active = tseq_q || ts_active;
    assign valid = tseq_q || ts_valid;
    assign first = tseq_q ? pos_q == 0 : ts_first;
    assign last = tseq_q ? final_word : ts_last;
    assign done = tseq_q ? final_word && tx_ready : ts_done;
    assign ctrl = tseq_q ? {3'b0,pos_q[1:0]==0} : ts_ctrl;
    assign data = !tseq_q ? ts_data : pos_q[1] ? (pos_q[0] ? TSEQ_W3 : TSEQ_W2)
                                               : (pos_q[0] ? TSEQ_W1 : TSEQ_W0);
endmodule

// Encode in serial order, using one RD state for both halves. A completed
// pair has a holding slot so FIFO full cannot discard an in-flight codeword.
module usb3_gen1_tx80 (
    input wire sys_clk, sys_rst, tx_clk, tx_rst,
    input wire tseq, enable_skp, s_valid,
    output wire s_ready,
    input wire [31:0] s_data,
    input wire [3:0] s_ctrl,
    input wire s_first, s_last,
    output wire [79:0] tx_code
);
    wire full, empty, rd_valid, rd;
    wire [39:0] code;
    wire [85:0] rd_code;
    logic [1:0] ce_q;
    logic half_q, pending_q;
    logic [42:0] low_q;
    logic [85:0] pair_q;
    assign s_ready = !sys_rst && !full && !pending_q;
    wire fire = s_valid && s_ready;

    // Same 176-word cadence and two-word debt limit as usb3_tx_skp_inserter.
    // Tag the last accepted word before a legal SKP slot. Neither four SKPs
    // nor a D10.2 tail changes RD; inserting them in tx_clk supplies the
    // margin for independent reference clocks without stalling the source.
    logic [7:0] interval_q;
    logic [1:0] debt_q, tag_d, tag_q;
    logic in_packet_q;
    wire due = interval_q == 8'd175;
    wire [1:0] owed = (due && debt_q != 2) ? debt_q + 1'b1 : debt_q;
    wire protected_word = !s_last && (in_packet_q || s_first);
    wire [1:0] tag = tseq && (s_data == usb3_pkg::TSEQ_W3) ? 2'd3 :
                     enable_skp && !protected_word ? owed : 2'd0;
    always_ff @(posedge sys_clk) begin
        if (sys_rst || !enable_skp) begin
            interval_q <= 0;
            debt_q <= 0;
            in_packet_q <= 0;
        end else if (fire) begin
            interval_q <= due ? 0 : interval_q + 1'b1;
            debt_q <= protected_word ? owed : 0;
            in_packet_q <= protected_word;
        end
        tag_d <= tag;
        tag_q <= tag_d;
    end
    usb3_8b10b_enc4 u_encoder (
        .clk(sys_clk), .rst(sys_rst), .ce(fire), .data_in(s_data),
        .ctrl_in(s_ctrl), .code_out(code), .rd_out(rd)
    );
    wire [42:0] entry = {tag_q,rd,code};
    wire pair_valid = ce_q[1] && half_q;
    always_ff @(posedge sys_clk) begin
        if (sys_rst) begin
            ce_q <= 0;
            half_q <= 0;
            pending_q <= 0;
        end else begin
            ce_q <= {ce_q[0], fire};
            if (ce_q[1]) begin
                half_q <= !half_q;
                if (!half_q) low_q <= entry;
            end
            if (!full) pending_q <= 0;
            if (pair_valid && (full || pending_q)) begin
                pair_q <= {entry, low_q};
                pending_q <= 1;
            end
        end
    end
    wire read_next;
    usb3_async_fifo #(.DATA_WIDTH(86), .ADDR_WIDTH(4)) u_fifo (
        .wr_clk(sys_clk), .wr_rst(sys_rst), .wr_en(pending_q || pair_valid),
        .wr_data(pending_q ? pair_q : {entry, low_q}), .wr_full(full),
        .rd_clk(tx_clk), .rd_rst(tx_rst), .rd_en(read_next && !empty),
        .rd_data(rd_code), .rd_valid(rd_valid), .rd_empty(empty)
    );
    // Each pair expands into 2..6 words. At most one TSEQ tail occurs per
    // pair, and it cannot coincide with SKPs. Keep up to five extra words.
    localparam logic [39:0] D10_2 = {4{10'h2aa}};
    function automatic logic [39:0] skp_word(input logic rd_in);
        // K28.1 alternates RD, starting at RD after the tagged data word.
        skp_word = rd_in ? {2{10'h27c,10'h183}} : {2{10'h183,10'h27c}};
    endfunction
    wire [1:0] tag0 = rd_code[42:41], tag1 = rd_code[85:84];
    wire [2:0] n0 = tag0 == 3 ? 3'd4 : {1'b0,tag0};
    wire [2:0] n1 = tag1 == 3 ? 3'd4 : {1'b0,tag1};
    wire [39:0] fill0 = tag0 == 3 ? D10_2 : skp_word(rd_code[40]);
    wire [39:0] fill1 = tag1 == 3 ? D10_2 : skp_word(rd_code[83]);
    wire [199:0] upper = {{4{fill1}},rd_code[82:43]};
    logic [239:0] expanded;
    always_comb begin
        case (tag0)
            0: expanded = {upper,rd_code[39:0]};
            1: expanded = {upper[159:0],fill0,rd_code[39:0]};
            2: expanded = {upper[119:0],{2{fill0}},rd_code[39:0]};
            default: expanded = {upper[39:0],{4{fill0}},rd_code[39:0]};
        endcase
    end
    logic [199:0] tail_q;
    logic [2:0] count_q;
    logic [79:0] tx_q;
    wire [279:0] stream = count_q >= 2 ? {80'b0,tail_q} :
                          count_q == 1 ? {expanded,tail_q[39:0]} : {40'b0,expanded};
    wire [2:0] remaining = rd_valid ? count_q+n0+n1 : count_q-3'd2;
    assign read_next = (count_q < 2 && !rd_valid) || remaining < 2;
    always_ff @(posedge tx_clk) begin
        if (tx_rst) begin
            count_q <= 0;
            tx_q <= {2{D10_2}};
        end else if (rd_valid || count_q >= 2) begin
            count_q <= remaining;
            tail_q <= stream[279:80];
            tx_q <= stream[79:0];
        end else begin
            tx_q <= {2{D10_2}};
        end
    end
    assign tx_code = tx_q;
endmodule

// Decode and remove SKPs *before* crossing clocks. A recovered clock may
// outrun sys_clk; filtering after the CDC would lose data even in U0.
module usb3_gen1_rx80 (
    input wire sys_clk, sys_rst, rx_clk, rx_rst,
    input wire [79:0] rx_code,
    output logic dec_valid, dec_error,
    output logic packed_valid,
    output wire [35:0] packed_low,
    output wire fifo_full, fifo_empty,
    output wire m_valid,
    output wire [35:0] m_word
);
    import usb3_8b10b_pkg::*;
    import usb3_pkg::*;
    logic [12:0] lut_q [0:7];
    logic lut_valid_q, rd_q;
    logic [8:0] rd;
    logic [7:0] error;
    logic [8:0] symbol [0:7], symbol_q [0:7];

    // Same disparity recovery as dec4: correct RD using the alternative
    // spelling on disparity error, hold RD on an unknown 10-bit group.
    assign rd[0] = rd_q;
    for (genvar i=0; i<8; i++) begin : g_decode
        wire [12:0] d = lut_q[i];
        assign error[i] = !(rd[i] ? d[2] : d[3]);
        assign rd[i+1] = (d[3:2] == 2'b00) ? rd[i] :
                         (rd[i] ^ error[i]) ? d[0] : d[1];
        assign symbol[i] = error[i] ? {SYM_SUB, 1'b1} : d[12:4];
    end
    always_ff @(posedge rx_clk) begin
        for (int i=0; i<8; i++) begin
            lut_q[i] <= dec_lut(rx_code[i*10 +: 10]);
            symbol_q[i] <= symbol[i];
        end
        if (rx_rst) begin
            lut_valid_q <= 0;
            dec_valid <= 0;
            dec_error <= 0;
            rd_q <= 0;
        end else begin
            lut_valid_q <= 1;
            dec_valid <= lut_valid_q;
            dec_error <= lut_valid_q && |error;
            if (lut_valid_q) rd_q <= rd[8];
        end
    end

    // Compact each half in parallel. Every lane is {byte, K}, not {K, byte}.
    logic [35:0] frag [0:1], frag_q [0:1];
    logic [2:0] count [0:1], count_q [0:1];
    logic frag_valid_q;
    always_comb begin
        for (int h=0; h<2; h++) begin
            frag[h] = 0;
            count[h] = 0;
            for (int j=0; j<4; j++) begin
                if (symbol_q[4*h+j] != {SYM_SKP, 1'b1}) begin
                    frag[h][9*count[h] +: 9] = symbol_q[4*h+j];
                    count[h] = count[h] + 1'b1;
                end
            end
        end
    end
    always_ff @(posedge rx_clk) begin
        frag_valid_q <= !rx_rst && dec_valid;
        for (int h=0; h<2; h++) begin
            frag_q[h] <= frag[h];
            count_q[h] <= count[h];
        end
    end
    // Join the two fragments and the previous 0..7 leftover symbols. Emit
    // only complete pairs; a beat may contain any number of SKPs (0..8).
    logic [62:0] tail_q;
    logic [2:0] used_q;
    wire [3:0] boundary = {1'b0,used_q} + {1'b0,count_q[0]};
    wire [3:0] total = boundary + {1'b0,count_q[1]};
    wire [134:0] joined = {72'b0,tail_q} |
        ({99'b0,frag_q[0]} << (9*used_q)) | ({99'b0,frag_q[1]} << (9*boundary));
    logic [71:0] pair_q;
    always_ff @(posedge rx_clk) begin
        if (rx_rst) begin
            packed_valid <= 0;
            used_q <= 0;
            tail_q <= 0;
        end else begin
            packed_valid <= frag_valid_q && total[3];
            if (frag_valid_q) begin
                used_q <= total[2:0];
                tail_q <= total[3] ? joined[134:72] : joined[62:0];
                for (int i=0; i<8; i++) begin
                    pair_q[(i/4)*36+(i%4)*8 +: 8] <= joined[i*9+1 +: 8];
                    pair_q[(i/4)*36+32+i%4] <= joined[i*9];
                end
            end
        end
    end
    assign packed_low = pair_q[35:0];
    // 262144 raw TSEQ beats x 600 ppm = 158 beats before SKP removal
    // resumes. Allow headroom for pointer synchronization and phase drift.
    wire [71:0] rd_pair;
    wire rd_valid;
    logic high_q;
    usb3_async_fifo #(.DATA_WIDTH(72), .ADDR_WIDTH(8)) u_fifo (
        .wr_clk(rx_clk), .wr_rst(rx_rst), .wr_en(packed_valid),
        .wr_data(pair_q), .wr_full(fifo_full),
        .rd_clk(sys_clk), .rd_rst(sys_rst), .rd_en(!rd_valid && !fifo_empty),
        .rd_data(rd_pair), .rd_valid(rd_valid), .rd_empty(fifo_empty)
    );
    // Registered FIFO data holds through the upper-half cycle; the next
    // request on that cycle presents the next low word without a bubble.
    always_ff @(posedge sys_clk) high_q <= !sys_rst && rd_valid;
    assign m_valid = !sys_rst && (rd_valid || high_q);
    assign m_word = high_q ? rd_pair[71:36] : rd_pair[35:0];
endmodule

`default_nettype wire
