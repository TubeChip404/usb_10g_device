//==============================================================================
// Module Name  : usb3_ltssm
// Description  : Simplified USB3 Gen1x1 device LTSSM:
//                Polling.LFPS -> Polling.RxEQ -> Polling.Active ->
//                Polling.Configuration -> Polling.Idle -> U0, plus Recovery,
//                U1/U2/U3, LPMA/PM_ENTRY entry, Ux LFPS exit/wakeup
//                handshake, remote wakeup, U2 Inactivity Timeout, Hot Reset,
//                Warm Reset, Loopback, Compliance, eSS.Inactive and automatic
//                retraining. Warm Reset is the only Compliance exit.
//                Loopback/Ux polling exits remain simplified.
//                Training-sequence requests are one-shot start pulses; the TS
//                unit is aborted in states that do not transmit training sets.
// Clock Domain : sys (125 MHz).
// Reset Type   : rst, active-high synchronous.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_ltssm #(
    parameter int SYS_CLK_HZ   = 125_000_000,
    parameter int TIMER_SCALE  = 1,
    parameter bit GEN2_CAPABLE = 1'b0
) (
    input  wire        clk,
    input  wire        rst,

    // Transceiver / PIPE training status.
    input  wire [15:0] lfps_tx_count,
    input  wire        lfps_rx_polling,
    input  wire        lfps_rx_u1_exit,
    input  wire        lfps_rx_u2_exit,
    input  wire        rx_idle,
    input  wire        lfps_rx_ping,
    input  wire        lfps_rx_reset,
    input  wire        lfps_tx_burst,
    input  wire        ts_active,
    input  wire        ts_tx_done,
    input  wire        ts_rx_ts1,
    input  wire        ts_rx_ts1_inv,
    input  wire        ts_rx_ts2,
    input  wire [7:0]  ts_rx_ts2_link_cfg,
    input  wire        idle_handshake_done,
    input  wire        phy_ready,
    // SuperSpeedPlus (Gen 2) Polling handshake inputs (tie 0 for Gen 1 only).
    input  wire        ssp_done,
    input  wire        ssp_fallback,
    input  wire        ssp_fail,
    input  wire        ssp_gen2,

    // Link layer.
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

    // Transmitter control.
    output wire        lfps_tx_polling,
    output wire        lfps_tx_exit,
    output wire        lfps_tx_idle,
    output wire        serdes_rx_align,
    output wire        ts_tx_tseq,
    output wire        ts_abort,
    output wire        ts_start_tseq,
    output wire        ts_start_ts1,
    output wire        ts_start_ts2,
    output wire        ts_tx_ts2_reset,
    output wire        ts_tx_ts2_loopback,
    output wire        ts_tx_ts2_scrambling,
    output wire        idle_handshake,

    // Link interface gating and status.
    output wire        tx_ready,
    output wire        rx_ready,
    output wire        u0,
    output wire        recovery,
    output wire        polling_idle,
    output wire        ess_inactive,
    output wire        hot_reset,
    output wire        loopback,
    output wire        compliance,
    output wire [15:0] compliance_ping_count,
    output wire        u1,
    output wire        u2,
    output wire        u3,
    output wire        rx_polarity,
    output wire        warm_reset,
    output wire        link_reset,
    output wire        ssp_polling,
    output wire        gen2_active,
    output wire        rx_keep,
    output wire [4:0]  state,
    // Allow one bounded re-handshake if the peer is still training.
    input  wire        rec_ts2_retry = 1'b1,
    input  wire        rx_stream_active = 1'b0
);
    localparam logic [4:0] ST_POLL_ENTRY  = 5'd0;
    localparam logic [4:0] ST_POLL_LFPS   = 5'd1;
    localparam logic [4:0] ST_POLL_RXEQ   = 5'd2;
    localparam logic [4:0] ST_POLL_ACTIVE = 5'd3;
    localparam logic [4:0] ST_POLL_CONFIG = 5'd4;
    localparam logic [4:0] ST_POLL_IDLE   = 5'd5;
    localparam logic [4:0] ST_U0          = 5'd6;
    localparam logic [4:0] ST_REC_ACTIVE  = 5'd7;
    localparam logic [4:0] ST_REC_CONFIG  = 5'd8;
    localparam logic [4:0] ST_REC_IDLE    = 5'd9;
    localparam logic [4:0] ST_ESS_INACTIVE = 5'd10;
    localparam logic [4:0] ST_U1          = 5'd11;
    localparam logic [4:0] ST_U2          = 5'd12;
    localparam logic [4:0] ST_U3          = 5'd13;
    localparam logic [4:0] ST_HOT_RESET_ACTIVE = 5'd14;
    localparam logic [4:0] ST_HOT_RESET_EXIT   = 5'd15;
    localparam logic [4:0] ST_LOOPBACK    = 5'd16;
    localparam logic [4:0] ST_COMPLIANCE  = 5'd17;
    localparam logic [4:0] ST_WARM_RESET  = 5'd18;

    localparam logic [1:0] TS_MODE_TSEQ = 2'd0;
    localparam logic [1:0] TS_MODE_TS1  = 2'd1;
    localparam logic [1:0] TS_MODE_TS2  = 2'd2;

    localparam int T_360MS = ((SYS_CLK_HZ / 1000) * 360) / TIMER_SCALE;
    // Divide before multiplying to prevent 32-bit signed integer overflow
    // (e.g. 125_000_000 * 900 or * 256 overflows signed 32-bit int!).
    localparam int T_12MS  = ((SYS_CLK_HZ / 1000) * 12) / TIMER_SCALE;
    localparam int T_6MS   = ((SYS_CLK_HZ / 1000) * 6)  / TIMER_SCALE;
    localparam int T_2MS   = ((SYS_CLK_HZ / 1000) * 2)  / TIMER_SCALE;
    localparam int T_1MS   = (SYS_CLK_HZ / 1000)        / TIMER_SCALE;
    localparam int T_8US_RAW = ((SYS_CLK_HZ / 1000000) * 8) / TIMER_SCALE;
    localparam int T_8US   = (T_8US_RAW < 1) ? 1 : T_8US_RAW;
    localparam int T_10MS  = ((SYS_CLK_HZ / 1000) * 10) / TIMER_SCALE;
    localparam int T_100MS = ((SYS_CLK_HZ / 1000) * 100) / TIMER_SCALE;
    localparam int T_200MS = ((SYS_CLK_HZ / 1000) * 200) / TIMER_SCALE;
    localparam int T_U1_EXIT_RAW = ((SYS_CLK_HZ / 1000000) * 750 / 1000) / TIMER_SCALE;
    localparam int T_U2_EXIT_RAW = ((SYS_CLK_HZ / 1000000) * 100) / TIMER_SCALE;
    localparam int T_U3_WAKE_RAW = (SYS_CLK_HZ / 1000) / TIMER_SCALE;
    localparam int T_U1_RES_RAW  = ((SYS_CLK_HZ / 1000000) * 3) / TIMER_SCALE;
    localparam int T_U1_EXIT = (T_U1_EXIT_RAW < 1) ? 1 : T_U1_EXIT_RAW;
    localparam int T_U2_EXIT = (T_U2_EXIT_RAW < 1) ? 1 : T_U2_EXIT_RAW;
    localparam int T_U3_WAKE = (T_U3_WAKE_RAW < 1) ? 1 : T_U3_WAKE_RAW;
    localparam int T_U1_RES  = (T_U1_RES_RAW  < 1) ? 1 : T_U1_RES_RAW;
    localparam int T_256US_RAW = ((SYS_CLK_HZ / 1000000) * 256) / TIMER_SCALE;
    localparam int T_256US = (T_256US_RAW < 1) ? 1 : T_256US_RAW;
    localparam int T_HR_DELAY_RAW = 256 / TIMER_SCALE;
    localparam int T_HR_DELAY = (T_HR_DELAY_RAW < 16) ? 16 : T_HR_DELAY_RAW;

    logic [4:0]  state_q, state_d;
    logic [31:0] timer_q, timer_d;
    logic        start_req_q, start_req_d;
    logic [1:0]  start_mode_q, start_mode_d;
    logic        lfps_rx_seen_q, lfps_rx_seen_d;
    logic [15:0] lfps_target_q, lfps_target_d;
    logic        rx_ts_seen_q, rx_ts_seen_d;
    logic        rx_ts2_seen_q, rx_ts2_seen_d;
    logic        ts2_after_q, ts2_after_d;
    logic        rec_retried_q;
    logic [2:0] late_ts2_count_q;
    logic        lb_seen_q, lb_seen_d;
    logic        hr_seen_q, hr_seen_d;
    // Each Gen 2 indication represents eight consecutive TS2s. Ignore the
    // expected in-flight tail, then require eight more indications during
    // clocks 128..255 of Idle. Never retry after receiving SDS or on silence.
    wire late_ts2_w = gen2_active && rec_ts2_retry && !rec_retried_q &&
                      state_q == ST_REC_IDLE && timer_q[31:7] == 25'd1 &&
                      !rx_stream_active && ts_rx_ts2 && !ts_rx_ts2_link_cfg[2] &&
                      !ts_rx_ts2_link_cfg[0];
    wire retry_config_w = late_ts2_w && (&late_ts2_count_q);
    logic        wakeup_q, wakeup_d;
    logic        lfps_ok_q, lfps_ok_d;
    logic        hr_rx_clear_q, hr_rx_clear_d;
    logic [1:0]  pm_acc_kind_q, pm_acc_kind_d;
    logic [31:0] pm_timer_q, pm_timer_d;
    logic        hs_active_q, hs_active_d;
    logic [1:0]  hs_mode_q, hs_mode_d;
    logic        hs_init_q, hs_init_d;
    logic        hs_rx_seen_q, hs_rx_seen_d;
    logic        ux_idle_seen_q, ux_idle_seen_d;
    logic [31:0] hs_timer_q, hs_timer_d;
    logic        hs_burst_hit_q;
    logic        hs_to_hit_q;
    logic [31:0] u1_res_timer_q, u1_res_timer_d;
    logic        u3_retry_wait_q, u3_retry_wait_d;
    logic [31:0] u3_retry_timer_q, u3_retry_timer_d;
    logic [31:0] u2_tick_timer_q, u2_tick_timer_d;
    logic [7:0]  u2_cnt_q, u2_cnt_d;
    logic        hr_tx_reset_q, hr_tx_reset_d;
    logic [15:0] hr_cnt_q, hr_cnt_d;
    logic        hr_tx_after_q, hr_tx_after_d;
    logic [15:0] compliance_ping_count_q;
    logic        rx_polarity_q, rx_polarity_d;
    logic        rx_ts1_inv_seen_q, rx_ts1_inv_seen_d;
    logic        wr_seen_q, wr_seen_d;
    logic        lb_pending_q, lb_pending_d;
    logic        loopback_master_q, loopback_master_d;
    wire [31:0] hs_burst_len_w = (hs_mode_q == 2'd1) ? T_U1_EXIT :
                                 (hs_mode_q == 2'd2) ? T_U2_EXIT : T_U3_WAKE;
    wire [31:0] hs_to_len_w    = (hs_mode_q == 2'd3) ? T_10MS : T_2MS;
    wire        hs_success_w   = hs_active_q && hs_rx_seen_q && hs_burst_hit_q;
    wire        hs_timeout_w   = hs_active_q && hs_to_hit_q;

    logic        timeout_raw_w;
    logic        timeout_q;
    wire         timeout_w = timeout_q;
    logic        gen2_latched_q, gen2_latched_d;
    logic        gen2_active_q;

    // Timer limits for the active state.
    always_comb begin
        case (state_q)
            ST_POLL_LFPS:    timeout_raw_w = (timer_q >= T_360MS);
            ST_POLL_RXEQ:    timeout_raw_w = (timer_q >= T_12MS);
            ST_POLL_ACTIVE:  timeout_raw_w = (timer_q >= T_12MS);
            ST_POLL_CONFIG:  timeout_raw_w = (timer_q >= T_12MS);
            ST_POLL_IDLE:    timeout_raw_w = (timer_q >= T_2MS);
            ST_U0:           timeout_raw_w = (timer_q >= T_1MS);
            ST_REC_ACTIVE:   timeout_raw_w = (timer_q >= T_12MS);
            ST_REC_CONFIG:   timeout_raw_w = (timer_q >= T_6MS);
            ST_REC_IDLE:     timeout_raw_w = (timer_q >= T_2MS);
            ST_ESS_INACTIVE: timeout_raw_w = (timer_q >= T_12MS);
            ST_HOT_RESET_ACTIVE: timeout_raw_w = (timer_q >= T_12MS);
            ST_HOT_RESET_EXIT:   timeout_raw_w = (timer_q >= T_2MS);
            ST_WARM_RESET:       timeout_raw_w = (timer_q >= T_200MS);
            default:         timeout_raw_w = 1'b0;
        endcase
    end

    // Training-sequence generator control.
    // Accept a start both when idle and on the final cycle of the previous
    // burst (ts_tx_done) so consecutive TS1/TS2 bursts have no 1-cycle gap.
    // Restrict ts_tx_done chaining to the training states that actually issue
    // back-to-back bursts (breaks false combinational path from U1/U2/U3 FSM).
    wire chain_state_w = (state_q == ST_POLL_RXEQ) |
                         (state_q == ST_POLL_ACTIVE) |
                         (state_q == ST_POLL_CONFIG) |
                         (state_q == ST_REC_ACTIVE) |
                         (state_q == ST_REC_CONFIG) |
                         (state_q == ST_HOT_RESET_ACTIVE);
    wire chain_ts1_w = chain_state_w & ts_tx_done &
                       ((state_q == ST_POLL_RXEQ) |
                        ((state_q == ST_POLL_ACTIVE) & ~(rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)) |
                        ((state_q == ST_REC_ACTIVE)  & ~(rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)));
    wire chain_ts2_w = chain_state_w & ts_tx_done &
                       (((state_q == ST_POLL_ACTIVE) & (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)) |
                        ((state_q == ST_POLL_CONFIG) & ~ts2_after_q) |
                        ((state_q == ST_REC_ACTIVE)  & (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2)) |
                         ((state_q == ST_REC_CONFIG)  & ~ts2_after_q) |
                        ((state_q == ST_HOT_RESET_ACTIVE) & ~hr_tx_after_q));
    wire chain_any_w = chain_ts1_w | chain_ts2_w;

    assign ts_start_tseq = start_req_q & ~ts_active & (start_mode_q == TS_MODE_TSEQ);
    assign ts_start_ts1  = (start_req_q & ~ts_active & (start_mode_q == TS_MODE_TS1)) | chain_ts1_w;
    assign ts_start_ts2  = (start_req_q & ~ts_active & (start_mode_q == TS_MODE_TS2)) | chain_ts2_w;

    // Abort a training burst when the LTSSM is not in a training-sequence state.
    assign ts_abort = (state_q == ST_POLL_ENTRY) |
                      (state_q == ST_POLL_LFPS)  |
                      (state_q == ST_POLL_IDLE)  |
                      (state_q == ST_U0)         |
                      (state_q == ST_REC_IDLE)   |
                      (state_q == ST_ESS_INACTIVE) |
                      (state_q == ST_U1) |
                      (state_q == ST_U2) |
                      (state_q == ST_U3) |
                      (state_q == ST_LOOPBACK) |
                      (state_q == ST_COMPLIANCE) |
                      (state_q == ST_WARM_RESET);

    // Next-state, timer and flag logic.
    always_comb begin
        state_d         = state_q;
        timer_d         = (timer_q == 32'hFFFF_FFFF) ? timer_q : timer_q + 32'd1;
        start_req_d     = start_req_q;
        start_mode_d    = start_mode_q;
        lfps_rx_seen_d  = lfps_rx_seen_q;
        lfps_target_d   = lfps_target_q;
        rx_ts_seen_d    = rx_ts_seen_q;
        rx_ts2_seen_d   = rx_ts2_seen_q;
        ts2_after_d     = ts2_after_q;
        wakeup_d        = wakeup_q;
        lfps_ok_d       = lfps_ok_q;
        lb_seen_d       = lb_seen_q;
        hr_seen_d       = hr_seen_q;
        hr_rx_clear_d   = hr_rx_clear_q;
        pm_acc_kind_d   = pm_acc_kind_q;
        pm_timer_d      = pm_timer_q;
        hs_active_d     = hs_active_q;
        hs_mode_d       = hs_mode_q;
        hs_init_d       = hs_init_q;
        hs_rx_seen_d    = hs_rx_seen_q;
        ux_idle_seen_d  = ux_idle_seen_q;
        hs_timer_d      = hs_timer_q;
        u1_res_timer_d  = u1_res_timer_q;
        u3_retry_wait_d = u3_retry_wait_q;
        u3_retry_timer_d = u3_retry_timer_q;
        u2_tick_timer_d = u2_tick_timer_q;
        u2_cnt_d        = u2_cnt_q;
        hr_tx_reset_d   = hr_tx_reset_q;
        hr_cnt_d        = hr_cnt_q;
        hr_tx_after_d   = hr_tx_after_q;
        lb_pending_d    = lb_pending_q;
        loopback_master_d = loopback_master_q;
        rx_polarity_d = rx_polarity_q;
        rx_ts1_inv_seen_d = rx_ts1_inv_seen_q;
        wr_seen_d = wr_seen_q;
        gen2_latched_d = gen2_latched_q;

        // A requested burst is accepted by the training generator on the cycle
        // where the generator is idle and the start pulse is high.
        if (start_req_q && !ts_active) begin
            start_req_d = 1'b0;
        end

        if (state_q == ST_U0 && link_activity) begin
            timer_d = 32'd0;
        end

        case (state_q)
            ST_POLL_ENTRY: begin
                timer_d        = 32'd0;
                start_req_d    = 1'b0;
                lfps_rx_seen_d = 1'b0;
                lfps_target_d  = 16'd0;
                rx_ts_seen_d   = 1'b0;
                rx_ts2_seen_d  = 1'b0;
                ts2_after_d    = 1'b0;
                rx_ts1_inv_seen_d = 1'b0;
                wr_seen_d      = 1'b0;
                gen2_latched_d = 1'b0;
                if (phy_ready) begin
                    state_d = ST_POLL_LFPS;
                end
            end

            ST_POLL_LFPS: begin
                if (GEN2_CAPABLE) begin
                    if (ssp_done) begin
                        gen2_latched_d = ssp_gen2;
                        state_d        = ST_POLL_RXEQ;
                        timer_d        = 32'd0;
                        start_req_d    = 1'b1;
                        start_mode_d   = TS_MODE_TSEQ;
                        lfps_ok_d      = 1'b1;
                        lfps_rx_seen_d = 1'b0;
                        lfps_target_d  = 16'd0;
                    end else if (ssp_fallback) begin
                        gen2_latched_d = 1'b0;
                        if (!lfps_rx_seen_q) begin
                            lfps_rx_seen_d = 1'b1;
                            lfps_target_d  = lfps_tx_count + 16'd4;
                        end
                        if (lfps_rx_seen_q && (lfps_target_q != 0) &&
                            (lfps_tx_count >= lfps_target_q) && !lfps_tx_burst) begin
                            state_d        = ST_POLL_RXEQ;
                            timer_d        = 32'd0;
                            start_req_d    = 1'b1;
                            start_mode_d   = TS_MODE_TSEQ;
                            lfps_ok_d      = 1'b1;
                            lfps_rx_seen_d = 1'b0;
                            lfps_target_d  = 16'd0;
                        end
                    end else if (ssp_fail || timeout_w) begin
                        // Do not trap in Compliance on SSP LBPM mismatch/timeout;
                        // retry Polling cleanly (Compliance only on 360ms LFPS timeout
                        // before any handshake).
                        gen2_latched_d = 1'b0;
                        state_d        = (ssp_fail || lfps_ok_q) ? ST_POLL_ENTRY : ST_COMPLIANCE;
                        timer_d        = 32'd0;
                        start_req_d    = 1'b0;
                    end
                end else begin
                    if (lfps_rx_polling) begin
                        lfps_rx_seen_d = 1'b1;
                    end
                    if (lfps_rx_seen_q && (lfps_tx_count >= 16) && (lfps_target_q == 0)) begin
                        lfps_target_d = lfps_tx_count + 16'd4;
                    end
                    if ((lfps_target_q != 0) &&
                        (lfps_tx_count >= lfps_target_q) &&
                        !lfps_tx_burst) begin
                        state_d        = ST_POLL_RXEQ;
                        timer_d        = 32'd0;
                        start_req_d    = 1'b1;
                        start_mode_d   = TS_MODE_TSEQ;
                        lfps_ok_d      = 1'b1;
                        lfps_rx_seen_d = 1'b0;
                        lfps_target_d  = 16'd0;
                    end else if (timeout_w) begin
                        state_d     = lfps_ok_q ? ST_POLL_ENTRY : ST_COMPLIANCE;
                        timer_d     = 32'd0;
                        start_req_d = 1'b0;
                    end
                end
            end

            ST_POLL_RXEQ: begin
                if (ts_tx_done) begin
                    state_d       = ST_POLL_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end else if (timeout_w) begin
                    state_d     = ST_POLL_ENTRY;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_POLL_ACTIVE: begin
                lb_seen_d     = 1'b0;
                hr_seen_d     = 1'b0;
                hr_rx_clear_d = 1'b0;
                if (ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                    rx_ts_seen_d = 1'b1;
                end
                if (ts_rx_ts1_inv)
                    rx_ts1_inv_seen_d = 1'b1;
                if (ts_tx_done) begin
                    if (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                        if (rx_ts1_inv_seen_q | ts_rx_ts1_inv)
                            rx_polarity_d = ~rx_polarity_q;
                        rx_ts1_inv_seen_d = 1'b0;
                        state_d       = ST_POLL_CONFIG;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS2;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS1;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_POLL_ENTRY;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_POLL_CONFIG: begin
                if (ts_rx_ts2) begin
                    rx_ts2_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[2]) lb_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[0]) hr_seen_d = 1'b1;
                end
                if (ts_tx_done) begin
                    if (ts2_after_q) begin
                        state_d       = ST_POLL_IDLE;
                        timer_d       = 32'd0;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else if (rx_ts2_seen_q | ts_rx_ts2) begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                        ts2_after_d  = 1'b1;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_POLL_ENTRY;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_POLL_IDLE: begin
                if (lb_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[2])) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b0;
                end else if (hr_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[0])) begin
                    state_d       = ST_HOT_RESET_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    hr_seen_d     = 1'b1;
                    hr_rx_clear_d = 1'b0;
                end else if (idle_handshake_done) begin
                    state_d = ST_U0;
                    timer_d = 32'd0;
                end else if (timeout_w) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end
            end

            ST_U0: begin
                lb_pending_d = 1'b0;
                if (pm_acc_kind_q == 2'd0) begin
                    if (lgo_u3) begin
                        pm_acc_kind_d = 2'd3;
                        pm_timer_d    = 32'd0;
                    end else if (lgo_u2) begin
                        pm_acc_kind_d = 2'd2;
                        pm_timer_d    = 32'd0;
                    end else if (lgo_u1) begin
                        pm_acc_kind_d = 2'd1;
                        pm_timer_d    = 32'd0;
                    end
                end else begin
                    if (pm_timer_q != 32'hFFFF_FFFF)
                        pm_timer_d = pm_timer_q + 32'd1;
                    if (lpma || (pm_timer_q >= T_8US)) begin
                        if (pm_acc_kind_q == 2'd1)
                            state_d = ST_U1;
                        else if (pm_acc_kind_q == 2'd2)
                            state_d = ST_U2;
                        else
                            state_d = ST_U3;
                        timer_d       = 32'd0;
                        wakeup_d      = 1'b0;
                        pm_acc_kind_d = 2'd0;
                        pm_timer_d    = 32'd0;
                    end else if (ts_rx_ts1 || ts_rx_ts1_inv) begin
                        // LAU was corrupted: recover before PM_ENTRY_TIMER.
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        pm_acc_kind_d = 2'd0;
                        pm_timer_d    = 32'd0;
                    end
                end
                if (pm_acc_kind_q == 2'd0) begin
                if (lgo_u3 || lgo_u2 || lgo_u1) begin
                    // Wait for LPMA or PM_ENTRY_TIMER before entering Ux.
                end else if (directed_loopback && loopback_capable) begin
                    lb_pending_d  = 1'b1;
                    state_d       = ST_REC_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end else if (ts_rx_ts2 & ts_rx_ts2_link_cfg[2]) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b0;
                end else if (ts_rx_ts2 & ts_rx_ts2_link_cfg[0]) begin
                    state_d       = ST_HOT_RESET_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    hr_seen_d     = 1'b1;
                    hr_rx_clear_d = 1'b0;
                end else if (directed_recovery | ts_rx_ts1 | (timeout_w & ~link_activity)) begin
                    state_d       = ST_REC_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end
                end
            end

            ST_U1: begin
                if (rx_idle)
                    ux_idle_seen_d = 1'b1;
                if (u1_res_timer_q != 32'hFFFF_FFFF)
                    u1_res_timer_d = u1_res_timer_q + 32'd1;
                if (hs_active_q) begin
                    if (hs_init_q && !hs_rx_seen_q && ux_idle_seen_q && lfps_rx_u1_exit) begin
                        hs_rx_seen_d = 1'b1;
                        hs_timer_d   = 32'd0;
                    end else if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        hs_active_d   = 1'b0;
                        hs_timer_d    = 32'd0;
                    end else if (hs_timeout_w) begin
                        state_d     = ST_ESS_INACTIVE;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end
                end else if (ux_idle_seen_q && lfps_rx_u1_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd1;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end else if ((tx_pending || remote_wakeup_req) &&
                             (u1_res_timer_q >= T_U1_RES)) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd1;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end else if ((u2_timeout != 8'h00) &&
                             (u2_timeout != 8'hFF)) begin
                    if (u2_tick_timer_q >= T_256US) begin
                        u2_tick_timer_d = 32'd0;
                        if (u2_cnt_q != 8'hFF)
                            u2_cnt_d = u2_cnt_q + 8'd1;
                        if ((u2_cnt_q + 8'd1) >= u2_timeout) begin
                            state_d = ST_U2;
                            timer_d = 32'd0;
                        end
                    end else if (u2_tick_timer_q != 32'hFFFF_FFFF) begin
                        u2_tick_timer_d = u2_tick_timer_q + 32'd1;
                    end
                end
            end

            ST_U2: begin
                if (rx_idle)
                    ux_idle_seen_d = 1'b1;
                if (hs_active_q) begin
                    if (hs_init_q && ux_idle_seen_q && lfps_rx_u2_exit)
                        hs_rx_seen_d = 1'b1;
                    if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        hs_active_d   = 1'b0;
                        hs_timer_d    = 32'd0;
                    end else if (hs_timeout_w) begin
                        state_d     = ST_ESS_INACTIVE;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end
                end else if (ux_idle_seen_q && lfps_rx_u2_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end else if (tx_pending || remote_wakeup_req) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end
            end

            ST_U3: begin
                if (rx_idle)
                    ux_idle_seen_d = 1'b1;
                if (u3_retry_wait_q) begin
                    if (u3_retry_timer_q != 32'hFFFF_FFFF)
                        u3_retry_timer_d = u3_retry_timer_q + 32'd1;
                    if (u3_retry_timer_q >= T_100MS) begin
                        u3_retry_wait_d  = 1'b0;
                        u3_retry_timer_d = 32'd0;
                    end
                end
                if (hs_active_q) begin
                    if (hs_init_q && ux_idle_seen_q && lfps_rx_u2_exit)
                        hs_rx_seen_d = 1'b1;
                    if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d       = ST_REC_ACTIVE;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS1;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        hs_active_d   = 1'b0;
                        hs_timer_d    = 32'd0;
                        u3_retry_wait_d  = 1'b0;
                        u3_retry_timer_d = 32'd0;
                    end else if (hs_timeout_w) begin
                        hs_active_d      = 1'b0;
                        hs_timer_d       = 32'd0;
                        u3_retry_wait_d  = 1'b1;
                        u3_retry_timer_d = 32'd0;
                    end
                end else if (ux_idle_seen_q && lfps_rx_u2_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd3;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end else if (remote_wakeup_req && !u3_retry_wait_q) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd3;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end
            end

            ST_REC_ACTIVE: begin
                lb_seen_d     = 1'b0;
                hr_seen_d     = 1'b0;
                hr_rx_clear_d = 1'b0;
                if (ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                    rx_ts_seen_d = 1'b1;
                end
                if (ts_tx_done) begin
                    if (rx_ts_seen_q | ts_rx_ts1 | ts_rx_ts1_inv | ts_rx_ts2) begin
                        state_d       = ST_REC_CONFIG;
                        timer_d       = 32'd0;
                        start_req_d   = 1'b1;
                        start_mode_d  = TS_MODE_TS2;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS1;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_ESS_INACTIVE;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_REC_CONFIG: begin
                if (ts_rx_ts2) begin
                    rx_ts2_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[2]) lb_seen_d = 1'b1;
                    if (ts_rx_ts2_link_cfg[0]) hr_seen_d = 1'b1;
                end
                if (ts_tx_done) begin
                    if (ts2_after_q) begin
                        state_d       = ST_REC_IDLE;
                        timer_d       = 32'd0;
                        rx_ts_seen_d  = 1'b0;
                        rx_ts2_seen_d = 1'b0;
                        ts2_after_d   = 1'b0;
                    end else if (rx_ts2_seen_q | ts_rx_ts2) begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                        ts2_after_d  = 1'b1;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_ESS_INACTIVE;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_REC_IDLE: begin
                if (directed_loopback && loopback_capable) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b1;
                    lb_pending_d = 1'b0;
                end else if (lb_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[2])) begin
                    state_d = ST_LOOPBACK;
                    timer_d = 32'd0;
                    loopback_master_d = 1'b0;
                    lb_pending_d = 1'b0;
                end else if (hr_seen_q | (ts_rx_ts2 & ts_rx_ts2_link_cfg[0])) begin
                    state_d       = ST_HOT_RESET_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    hr_seen_d     = 1'b1;
                    hr_rx_clear_d = 1'b0;
                end else if (idle_handshake_done) begin
                    state_d = ST_U0;
                    timer_d = 32'd0;
                end else if (ts_rx_ts1) begin
                    state_d       = ST_REC_ACTIVE;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS1;
                    rx_ts_seen_d  = 1'b0;
                    rx_ts2_seen_d = 1'b0;
                end else if (retry_config_w && !timeout_w) begin
                    state_d       = ST_REC_CONFIG;
                    timer_d       = 32'd0;
                    start_req_d   = 1'b1;
                    start_mode_d  = TS_MODE_TS2;
                    rx_ts2_seen_d = 1'b0;
                    ts2_after_d   = 1'b0;
                end else if (timeout_w) begin
                    state_d = ST_ESS_INACTIVE;
                    timer_d = 32'd0;
                end
            end

            ST_HOT_RESET_ACTIVE: begin
                if (ts_rx_ts2) begin
                    if (ts_rx_ts2_link_cfg[0]) begin
                        hr_seen_d = 1'b1;
                    end else if (hr_seen_q) begin
                        hr_rx_clear_d = 1'b1;
                    end
                end
                if (hr_cnt_q < T_HR_DELAY) begin
                    hr_cnt_d = hr_cnt_q + 16'd1;
                    if ((hr_cnt_q + 16'd1) >= T_HR_DELAY)
                        hr_tx_reset_d = 1'b0;
                end
                if (ts_tx_done) begin
                    if (hr_rx_clear_q && !hr_tx_reset_q)
                        hr_tx_after_d = 1'b1;
                    if (hr_tx_after_q) begin
                        state_d      = ST_HOT_RESET_EXIT;
                        timer_d      = 32'd0;
                        start_req_d  = 1'b0;
                    end else begin
                        start_req_d  = 1'b1;
                        start_mode_d = TS_MODE_TS2;
                    end
                end else if (timeout_w) begin
                    state_d     = ST_ESS_INACTIVE;
                    timer_d     = 32'd0;
                    start_req_d = 1'b0;
                end
            end

            ST_HOT_RESET_EXIT: begin
                if (idle_handshake_done) begin
                    state_d = ST_U0;
                    timer_d = 32'd0;
                end else if (timeout_w) begin
                    state_d = ST_ESS_INACTIVE;
                    timer_d = 32'd0;
                end
            end

            ST_LOOPBACK: begin
                if (hs_active_q) begin
                    if (hs_init_q && lfps_rx_u2_exit)
                        hs_rx_seen_d = 1'b1;
                    if (hs_timer_q != 32'hFFFF_FFFF)
                        hs_timer_d = hs_timer_q + 32'd1;
                    if (hs_success_w) begin
                        state_d     = ST_POLL_ENTRY;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end else if (hs_timeout_w) begin
                        state_d     = ST_ESS_INACTIVE;
                        timer_d     = 32'd0;
                        hs_active_d = 1'b0;
                        hs_timer_d  = 32'd0;
                    end
                end else if (lfps_rx_polling) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end else if (loopback_master_q && !directed_loopback) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b1;
                    hs_rx_seen_d = 1'b0;
                    hs_timer_d   = 32'd0;
                end else if (!loopback_master_q && lfps_rx_u2_exit) begin
                    hs_active_d  = 1'b1;
                    hs_mode_d    = 2'd2;
                    hs_init_d    = 1'b0;
                    hs_rx_seen_d = 1'b1;
                    hs_timer_d   = 32'd0;
                end
            end

            ST_COMPLIANCE: begin
                // Compliance is only left by Warm Reset (6.9 / 7.5.5.2).
            end

            ST_WARM_RESET: begin
                lfps_ok_d = 1'b0;
                if (lfps_rx_reset)
                    wr_seen_d = 1'b1;
                if ((wr_seen_q | lfps_rx_reset) && !lfps_rx_reset) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end else if (timeout_w) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end
            end

            ST_ESS_INACTIVE: begin
                if (timeout_w) begin
                    state_d = ST_POLL_ENTRY;
                    timer_d = 32'd0;
                end
            end

            default: begin
                state_d = ST_POLL_ENTRY;
                timer_d = 32'd0;
            end
        endcase

        if (state_q != ST_U0) begin
            pm_acc_kind_d = 2'd0;
            pm_timer_d    = 32'd0;
        end
        if (state_q != ST_U1)
            u1_res_timer_d = 32'd0;
        if (state_q != ST_U1 && state_q != ST_U2 && state_q != ST_U3 &&
            state_q != ST_LOOPBACK) begin
            hs_active_d = 1'b0;
            hs_timer_d  = 32'd0;
            ux_idle_seen_d = 1'b0;
        end else if (state_d != state_q) begin
            // Wait for electrical idle again if transitioning directly U1 -> U2.
            if (state_q == ST_U1 && state_d == ST_U2)
                ux_idle_seen_d = ux_idle_seen_q;
            else
                ux_idle_seen_d = 1'b0;
        end
        if (state_q != ST_U3) begin
            u3_retry_wait_d  = 1'b0;
            u3_retry_timer_d = 32'd0;
        end
        if (state_q != ST_U1) begin
            u2_tick_timer_d = 32'd0;
            u2_cnt_d        = 8'd0;
        end
        if ((state_q != ST_HOT_RESET_ACTIVE) &&
            (state_d == ST_HOT_RESET_ACTIVE)) begin
            hr_tx_reset_d = 1'b1;
            hr_cnt_d      = 16'd0;
            hr_tx_after_d = 1'b0;
        end
        if (state_d != ST_HOT_RESET_ACTIVE) begin
            hr_tx_reset_d = 1'b0;
            hr_cnt_d      = 16'd0;
            hr_tx_after_d = 1'b0;
            // The TS2 reset bit is sampled in Configuration, but consumed
            // in Idle. A one-cycle detection need not coincide with tx_done.
            if (state_d != ST_POLL_CONFIG && state_d != ST_POLL_IDLE &&
                state_d != ST_REC_CONFIG && state_d != ST_REC_IDLE)
                hr_seen_d = 1'b0;
            hr_rx_clear_d = 1'b0;
        end
        if (state_d != ST_U0 && state_d != ST_REC_ACTIVE &&
            state_d != ST_REC_CONFIG && state_d != ST_REC_IDLE)
            lb_pending_d = 1'b0;
        if (state_d != ST_LOOPBACK)
            loopback_master_d = 1'b0;
        // Warm Reset LFPS is detected in any state except Polling.Entry.
        if (lfps_rx_reset && (state_q != ST_POLL_ENTRY) &&
            (state_d != ST_POLL_ENTRY) && (state_d != ST_WARM_RESET)) begin
            state_d       = ST_WARM_RESET;
            timer_d       = 32'd0;
            start_req_d   = 1'b0;
            hs_active_d   = 1'b0;
            hs_timer_d    = 32'd0;
            lfps_ok_d     = 1'b0;
            wr_seen_d     = 1'b1;
            lb_pending_d  = 1'b0;
            loopback_master_d = 1'b0;
        end
    end

    always_ff @(posedge clk) begin
        if (rst || state_q != ST_REC_IDLE || rx_stream_active)
            late_ts2_count_q <= 3'd0;
        else if (late_ts2_w && !(&late_ts2_count_q))
            late_ts2_count_q <= late_ts2_count_q + 1'b1;
        if (rst || !recovery) rec_retried_q <= 1'b0;
        else if (retry_config_w) rec_retried_q <= 1'b1;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state_q        <= ST_POLL_ENTRY;
            timer_q        <= 32'd0;
            start_req_q    <= 1'b0;
            start_mode_q   <= TS_MODE_TSEQ;
            lfps_rx_seen_q <= 1'b0;
            lfps_target_q  <= 16'd0;
            rx_ts_seen_q   <= 1'b0;
            rx_ts2_seen_q  <= 1'b0;
            ts2_after_q    <= 1'b0;
            wakeup_q       <= 1'b0;
            lfps_ok_q      <= 1'b0;
            lb_seen_q      <= 1'b0;
            hr_seen_q      <= 1'b0;
            hr_rx_clear_q  <= 1'b0;
            pm_acc_kind_q  <= 2'd0;
            pm_timer_q     <= 32'd0;
            hs_active_q    <= 1'b0;
            hs_mode_q      <= 2'd0;
            hs_init_q      <= 1'b0;
            hs_rx_seen_q   <= 1'b0;
            ux_idle_seen_q <= 1'b0;
            hs_timer_q     <= 32'd0;
            hs_burst_hit_q <= 1'b0;
            hs_to_hit_q    <= 1'b0;
            timeout_q      <= 1'b0;
            u1_res_timer_q <= 32'd0;
            u3_retry_wait_q <= 1'b0;
            u3_retry_timer_q <= 32'd0;
            u2_tick_timer_q <= 32'd0;
            u2_cnt_q        <= 8'd0;
            hr_tx_reset_q   <= 1'b0;
            hr_cnt_q        <= 16'd0;
            hr_tx_after_q   <= 1'b0;
            compliance_ping_count_q <= 16'd0;
            lb_pending_q    <= 1'b0;
            loopback_master_q <= 1'b0;
            rx_polarity_q   <= 1'b0;
            rx_ts1_inv_seen_q <= 1'b0;
            wr_seen_q <= 1'b0;
            gen2_latched_q <= 1'b0;
            gen2_active_q  <= 1'b0;
        end else begin
            state_q        <= state_d;
            timer_q        <= timer_d;
            // If ts_tx_done immediately chained the next burst into usb3_ts_gen,
            // clear start_req_q so it is not launched twice.
            start_req_q    <= chain_any_w ? 1'b0 : start_req_d;
            start_mode_q   <= start_mode_d;
            lfps_rx_seen_q <= lfps_rx_seen_d;
            lfps_target_q  <= lfps_target_d;
            rx_ts_seen_q   <= rx_ts_seen_d;
            rx_ts2_seen_q  <= rx_ts2_seen_d;
            ts2_after_q    <= ts2_after_d;
            wakeup_q       <= wakeup_d;
            lfps_ok_q      <= lfps_ok_d;
            lb_seen_q      <= lb_seen_d;
            hr_seen_q      <= hr_seen_d;
            hr_rx_clear_q  <= hr_rx_clear_d;
            pm_acc_kind_q  <= pm_acc_kind_d;
            pm_timer_q     <= pm_timer_d;
            hs_active_q    <= hs_active_d;
            hs_mode_q      <= hs_mode_d;
            hs_init_q      <= hs_init_d;
            hs_rx_seen_q   <= hs_rx_seen_d;
            ux_idle_seen_q <= ux_idle_seen_d;
            hs_timer_q     <= hs_timer_d;
            // Pipeline handshake timer comparisons (breaks 12-level critical path).
            // Require hs_active_d so a newly started handshake cannot see a stale hit.
            hs_burst_hit_q <= hs_active_q && hs_active_d && !hs_success_w && !hs_timeout_w &&
                              !((hs_mode_q == 2'd1) && hs_init_q && !hs_rx_seen_q) &&
                              (hs_timer_q >= hs_burst_len_w);
            hs_to_hit_q    <= hs_active_q && hs_active_d && !hs_success_w && !hs_timeout_w &&
                              (hs_timer_q >= hs_to_len_w);
            timeout_q      <= (state_d == state_q) &&
                              !((state_q == ST_U0) && link_activity) &&
                              timeout_raw_w;
            u1_res_timer_q <= u1_res_timer_d;
            u3_retry_wait_q <= u3_retry_wait_d;
            u3_retry_timer_q <= u3_retry_timer_d;
            u2_tick_timer_q <= u2_tick_timer_d;
            u2_cnt_q        <= u2_cnt_d;
            hr_tx_reset_q   <= hr_tx_reset_d;
            hr_cnt_q        <= hr_cnt_d;
            hr_tx_after_q   <= hr_tx_after_d;
            if (lfps_rx_ping && (state_q == ST_COMPLIANCE))
                compliance_ping_count_q <= compliance_ping_count_q + 16'd1;
            lb_pending_q      <= lb_pending_d;
            loopback_master_q <= loopback_master_d;
            rx_polarity_q   <= rx_polarity_d;
            rx_ts1_inv_seen_q <= rx_ts1_inv_seen_d;
            wr_seen_q <= wr_seen_d;
            gen2_latched_q <= gen2_latched_d;
            gen2_active_q  <= GEN2_CAPABLE && gen2_latched_d &&
                              (state_d != ST_POLL_ENTRY) && (state_d != ST_POLL_LFPS) &&
                              (state_d != ST_WARM_RESET);
        end
    end

    // State-derived outputs.
    assign ssp_polling            = GEN2_CAPABLE && (state_q == ST_POLL_LFPS);
    assign gen2_active            = gen2_active_q;
    assign rx_keep                = (state_q == ST_REC_IDLE);
    assign lfps_tx_polling        = (state_q == ST_POLL_LFPS) && (!GEN2_CAPABLE || ssp_fallback);
    assign lfps_tx_exit           = hs_active_q | (state_q == ST_WARM_RESET);
    assign lfps_tx_idle           = (state_q == ST_POLL_ENTRY) |
                                    (state_q == ST_ESS_INACTIVE) |
                                    (state_q == ST_U1) |
                                    (state_q == ST_U2) |
                                    (state_q == ST_U3);
    assign serdes_rx_align        = (state_q == ST_POLL_RXEQ) |
                                    (state_q == ST_POLL_ACTIVE) |
                                    (state_q == ST_POLL_CONFIG) |
                                    (state_q == ST_REC_ACTIVE) |
                                    (state_q == ST_REC_CONFIG) |
                                    (state_q == ST_HOT_RESET_ACTIVE);
    assign ts_tx_tseq             = (state_q == ST_POLL_RXEQ);
    assign idle_handshake         = (state_q == ST_POLL_IDLE) |
                                    (state_q == ST_REC_IDLE) |
                                    (state_q == ST_HOT_RESET_EXIT);
    assign tx_ready               = (state_q == ST_U0);
    assign rx_ready               = (state_q == ST_U0);
    assign u0                     = (state_q == ST_U0);
    assign recovery               = (state_q == ST_REC_ACTIVE) |
                                    (state_q == ST_REC_CONFIG) |
                                    (state_q == ST_REC_IDLE);
    assign polling_idle           = (state_q == ST_POLL_IDLE);
    assign ess_inactive           = (state_q == ST_ESS_INACTIVE);
    assign hot_reset              = (state_q == ST_HOT_RESET_ACTIVE) |
                                    (state_q == ST_HOT_RESET_EXIT);
    assign loopback               = (state_q == ST_LOOPBACK);
    assign compliance             = (state_q == ST_COMPLIANCE);
    assign warm_reset             = (state_q == ST_WARM_RESET);
    assign compliance_ping_count   = compliance_ping_count_q;
    assign u1                     = (state_q == ST_U1);
    assign u2                     = (state_q == ST_U2);
    assign u3                     = (state_q == ST_U3);
    assign rx_polarity            = rx_polarity_q;
    assign ts_tx_ts2_reset        = hr_tx_reset_q;
    assign ts_tx_ts2_loopback     =
        (lb_pending_q & ((state_q == ST_REC_CONFIG) |
                         (state_q == ST_REC_IDLE))) |
        (directed_loopback & loopback_capable &
         ((state_q == ST_POLL_CONFIG) | (state_q == ST_POLL_IDLE)));
    assign ts_tx_ts2_scrambling   = 1'b1;
    assign link_reset             = (state_q == ST_POLL_ENTRY) |
                                    (state_q == ST_POLL_LFPS) |
                                    (state_q == ST_POLL_RXEQ) |
                                    (state_q == ST_POLL_ACTIVE) |
                                    (state_q == ST_POLL_CONFIG) |
                                    (state_q == ST_POLL_IDLE) |
                                    (state_q == ST_ESS_INACTIVE) |
                                    (state_q == ST_HOT_RESET_ACTIVE) |
                                    (state_q == ST_HOT_RESET_EXIT) |
                                    (state_q == ST_LOOPBACK) |
                                    (state_q == ST_COMPLIANCE) |
                                    (state_q == ST_WARM_RESET);
    assign state                  = state_q;

endmodule

`default_nettype wire
