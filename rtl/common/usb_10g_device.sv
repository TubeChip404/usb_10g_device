//==============================================================================
// Module Name  : usb_10g_device
// Description  : Core top-level USB 3.2 Gen 2x1 (10 Gbps SuperSpeedPlus, with
//                Gen 1x1 5 Gbps fallback) device: clock generation, reset sync,
//                dual-speed Kintex-7 GTXE2 QPLL PHY, SuperSpeedPlus Link Layer,
//                vendor Bulk or optional CDC-ACM (with 42B BOS SSP capability)
//                and 32 KB internal loopback FIFO.
// Clock Domain : clk200_p/n (200 MHz), internal clk125 (125 MHz) & clk_oob
//                (15.625 MHz), GTX tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G).
// Reset Type   : internal active-high core reset from PLL lock.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb_10g_device #(
    parameter bit          DIRECTED_LOOPBACK   = 1'b0,
    parameter bit          LOOPBACK_CAPABLE    = 1'b1,
    parameter bit          WITH_LPM            = 1'b0,
    parameter int          MAX_BURST           = 16,
    parameter int          BULK_IN_IDLE_CYCLES = 1024,
    parameter bit          ENABLE_CDC          = 1'b0,
    parameter bit          GEN2_CAPABLE        = 1'b1,
    parameter bit          RX_POLARITY_INVERT  = 1'b0,
    parameter bit          USE_FABRIC_REFCLK   = 1'b0,
    parameter bit          USE_NORTH_REFCLK    = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1      = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2      = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2     = 1'b1,
    parameter bit          WIDE_BULK           = 1'b1,
    parameter bit          EARLY_BULK_IN       = 1'b1,
    parameter logic [1:0]  BULK_T2_HOLD        = 2'd3,
    parameter bit          STREAM_BENCH        = 1'b0
) (
    input  wire clk200_p,
    input  wire clk200_n,
    input  wire ref125_p,
    input  wire ref125_n,
    output wire sfp_tx_p,
    output wire sfp_tx_n,
    input  wire sfp_rx_p,
    input  wire sfp_rx_n,
    output wire user_led0,
    output wire user_led1,
    output wire user_led2
);
    wire clk125_w;
    wire clk_oob_w;
    wire pll_locked_w;
    wire core_rst_w;

    localparam int BULK_BYTES = WIDE_BULK ? 8 : 4;
    wire        bulk_out_valid_w, bulk_out_ready_w, bulk_out_last_w;
    wire [BULK_BYTES*8-1:0] bulk_out_data_w;
    wire [BULK_BYTES-1:0]   bulk_out_keep_w;
    wire        bulk_in_valid_w, bulk_in_ready_w, bulk_in_last_w;
    wire [BULK_BYTES*8-1:0] bulk_in_data_w;
    wire [BULK_BYTES-1:0]   bulk_in_keep_w;
    wire        cdc_dtr_w, cdc_rts_w;

    wire        phy_rx_valid_w;
    wire [31:0] phy_rx_data_w;
    wire        phy_rx_hi_valid_w, phy_tx_hi_valid_w;
    wire [31:0] phy_rx_hi_data_w, phy_tx_hi_data_w;
    wire        phy_tx_quad_valid_w;
    wire [63:0] phy_tx_quad_data_w;
    wire [3:0]  phy_rx_ctrl_w;
    wire        phy_lc_valid_w, phy_lc_ready_w;
    wire [31:0] phy_lc_data_w;
    wire        phy_tx_valid_w, phy_tx_ready_w, phy_tx_first_w, phy_tx_last_w;
    wire [31:0] phy_tx_data_w;
    wire [3:0]  phy_tx_ctrl_w;
    wire        phy_tx_lc_valid_w, phy_tx_lc_ready_w;
    wire [31:0] phy_tx_lc_data_w;
    wire        u0_w, gen2_active_w, link_reset_w, link_activity_w;
    wire        recovery_req_w, usb_configured_w;
    wire        lgo_u1_w, lgo_u2_w, lgo_u3_w, lpma_w, tx_pending_w;
    wire [7:0]  u2_timeout_w;
    wire [15:0] compliance_ping_w;
    (* keep = "true" *) wire [15:0] rx_error_count_w;
    wire        warm_reset_w, remote_wakeup_w, u1_enable_w, u2_enable_w;
    wire [4:0]  ltssm_state_w;
    wire [63:0] dbg_phy_w, dbg_top_w;
    wire [21:0] dbg_clk_cnt_w;
    wire [31:0] dbg_ctrl_w, dbg_stat_w;
    wire        phy_ready_w;
    wire        ep0_req_setup_w, ep0_req_valid_w, ep0_req_stall_w, ep0_req_done_w;
    wire [7:0]  ep0_req_type_w, ep0_req_request_w;
    wire [15:0] ep0_req_value_w, ep0_req_index_w, ep0_req_length_w;
    wire        ep0_req_in_valid_w, ep0_req_in_ready_w, ep0_req_in_last_w;
    wire [31:0] ep0_req_in_data_w;
    wire [3:0]  ep0_req_in_be_w;
    wire        ep0_req_out_valid_w, ep0_req_out_last_w;
    wire [31:0] ep0_req_out_data_w;
    wire [3:0]  ep0_req_out_be_w;

    usb3_clockgen u_clockgen (
        .clk200_p (clk200_p),
        .clk200_n (clk200_n),
        .clk125   (clk125_w),
        .clk_oob  (clk_oob_w),
        .locked   (pll_locked_w)
    );

    usb3_reset_sync #(.SYNC_OUTPUT(1'b1)) u_reset_sync (
        .clk        (clk125_w),
        .pll_locked (pll_locked_w),
        .rst        (core_rst_w)
    );

    localparam bit STREAM = STREAM_BENCH && WIDE_BULK && !ENABLE_CDC && GEN2_CAPABLE;
    wire [127:0] stream_status_w;
    if (STREAM) begin : g_stream
        usb3_bulk_stream u_stream (
            .clk(clk125_w), .rst(core_rst_w | link_reset_w),
            .configured(usb_configured_w), .gen2_active(gen2_active_w),
            .out_valid(bulk_out_valid_w), .out_ready(bulk_out_ready_w),
            .out_data(bulk_out_data_w), .out_keep(bulk_out_keep_w), .out_last(bulk_out_last_w),
            .in_valid(bulk_in_valid_w), .in_ready(bulk_in_ready_w),
            .in_data(bulk_in_data_w), .in_keep(bulk_in_keep_w), .in_last(bulk_in_last_w),
            .status(stream_status_w)
        );
    end else begin : g_loopback
        assign stream_status_w = '0;
        usb3_bulk_loopback #(
            .DATA_WIDTH (8*BULK_BYTES),
            .KEEP_WIDTH (BULK_BYTES),
            .FIFO_DEPTH (32768/BULK_BYTES)
        ) u_bulk_loopback (
            .clk           (clk125_w),
            // Keep data across Recovery, not across link reset.
            .rst           (core_rst_w | link_reset_w),
            .s_axis_tvalid (bulk_out_valid_w),
            .s_axis_tready (bulk_out_ready_w),
            .s_axis_tdata  (bulk_out_data_w),
            .s_axis_tkeep  (bulk_out_keep_w),
            .s_axis_tlast  (bulk_out_last_w),
            .m_axis_tvalid (bulk_in_valid_w),
            .m_axis_tready (bulk_in_ready_w),
            .m_axis_tdata  (bulk_in_data_w),
            .m_axis_tkeep  (bulk_in_keep_w),
            .m_axis_tlast  (bulk_in_last_w)
        );
    end

    usb3_phy #(
        .WIDE_BULK         (WIDE_BULK),
        .EARLY_BULK_IN     (EARLY_BULK_IN),
        .GEN2_CAPABLE      (GEN2_CAPABLE),
        .USE_FABRIC_REFCLK (USE_FABRIC_REFCLK),
        .USE_NORTH_REFCLK  (USE_NORTH_REFCLK),
        .RXCDR_CFG_GEN1    (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2    (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2   (ENABLE_DFE_GEN2)
    ) u_phy (
        .sys_clk               (clk125_w),
        .sys_rst               (core_rst_w),
        .refclk_p              (ref125_p),
        .refclk_n              (ref125_n),
        .refclk_fabric         (clk125_w),
        .oob_clk               (clk_oob_w),
        .tx_polarity           (1'b0),
        .rx_polarity           (RX_POLARITY_INVERT),
        .tx_p                  (sfp_tx_p),
        .tx_n                  (sfp_tx_n),
        .rx_p                  (sfp_rx_p),
        .rx_n                  (sfp_rx_n),
        .tx_valid              (phy_tx_valid_w),
        .tx_ready              (phy_tx_ready_w),
        .tx_data               (phy_tx_data_w),
        .tx_hi_valid           (phy_tx_hi_valid_w),
        .tx_hi_data            (phy_tx_hi_data_w),
        .tx_quad_valid         (phy_tx_quad_valid_w),
        .tx_quad_data          (phy_tx_quad_data_w),
        .tx_ctrl               (phy_tx_ctrl_w),
        .tx_first              (phy_tx_first_w),
        .tx_last               (phy_tx_last_w),
        .tx_lc_valid           (phy_tx_lc_valid_w),
        .tx_lc_ready           (phy_tx_lc_ready_w),
        .tx_lc_data            (phy_tx_lc_data_w),
        .rx_valid              (phy_rx_valid_w),
        .rx_data               (phy_rx_data_w),
        .rx_hi_valid           (phy_rx_hi_valid_w),
        .rx_hi_data            (phy_rx_hi_data_w),
        .rx_ctrl               (phy_rx_ctrl_w),
        .rx_lc_valid           (phy_lc_valid_w),
        .rx_lc_ready           (phy_lc_ready_w),
        .rx_lc_data            (phy_lc_data_w),
        .directed_recovery     (recovery_req_w),
        .link_activity         (link_activity_w),
        .lgo_u1                (lgo_u1_w),
        .lgo_u2                (lgo_u2_w),
        .lgo_u3                (lgo_u3_w),
        .lpma                  (lpma_w),
        .tx_pending            (tx_pending_w),
        .u2_timeout            (u2_timeout_w),
        .directed_loopback     (DIRECTED_LOOPBACK),
        .loopback_capable      (LOOPBACK_CAPABLE),
        .remote_wakeup_req     (remote_wakeup_w),
        .phy_ready             (phy_ready_w),
        .gen2_active           (gen2_active_w),
        .u0                    (u0_w),
        .recovery              (),
        .polling_idle          (),
        .ess_inactive          (),
        .hot_reset             (),
        .loopback              (),
        .compliance            (),
        .warm_reset            (warm_reset_w),
        .compliance_ping_count (compliance_ping_w),
        .rx_error_count        (rx_error_count_w),
        .u1                    (),
        .u2                    (),
        .u3                    (),
        .ltssm_state           (ltssm_state_w),
        .dbg_phy               (dbg_phy_w),
        .dbg_clk_cnt           (dbg_clk_cnt_w),
        .dbg_ctrl              (dbg_ctrl_w),
        .dbg_stat              (dbg_stat_w),
        .link_reset            (link_reset_w)
    );

    usb3_device_core #(
        .QUAD_TX             (STREAM),
        .WIDE_BULK           (WIDE_BULK),
        // Single-direction OUT has no competing IN ACK traffic to protect.
        .BULK_T2_HOLD        (STREAM ? 2'd0 : BULK_T2_HOLD),
        .WITH_LPM            (WITH_LPM),
        .MAX_BURST           (MAX_BURST),
        .BULK_IN_IDLE_CYCLES (BULK_IN_IDLE_CYCLES),
        .ENABLE_CDC          (ENABLE_CDC),
        .WITH_SSP            (GEN2_CAPABLE),
        .WITH_FAST_TX_LC     (GEN2_CAPABLE)
    ) u_device_core (
        .clk               (clk125_w),
        .rst               (core_rst_w),
        .link_reset        (link_reset_w),
        .u0                (u0_w),
        .gen2_active       (gen2_active_w),
        .phy_rx_valid      (phy_rx_valid_w),
        .phy_rx_data       (phy_rx_data_w),
        .phy_rx_hi_valid   (phy_rx_hi_valid_w),
        .phy_rx_hi_data    (phy_rx_hi_data_w),
        .phy_rx_ctrl       (phy_rx_ctrl_w),
        .phy_lc_valid      (phy_lc_valid_w),
        .phy_lc_ready      (phy_lc_ready_w),
        .phy_lc_data       (phy_lc_data_w),
        .phy_tx_valid      (phy_tx_valid_w),
        .phy_tx_ready      (phy_tx_ready_w),
        .phy_tx_data       (phy_tx_data_w),
        .phy_tx_hi_valid   (phy_tx_hi_valid_w),
        .phy_tx_hi_data    (phy_tx_hi_data_w),
        .phy_tx_quad_valid (phy_tx_quad_valid_w),
        .phy_tx_quad_data  (phy_tx_quad_data_w),
        .phy_tx_ctrl       (phy_tx_ctrl_w),
        .phy_tx_first      (phy_tx_first_w),
        .phy_tx_last       (phy_tx_last_w),
        .phy_tx_lc_valid   (phy_tx_lc_valid_w),
        .phy_tx_lc_ready   (phy_tx_lc_ready_w),
        .phy_tx_lc_data    (phy_tx_lc_data_w),
        .bulk_out_valid    (bulk_out_valid_w),
        .bulk_out_ready    (bulk_out_ready_w),
        .bulk_out_data     (bulk_out_data_w),
        .bulk_out_keep     (bulk_out_keep_w),
        .bulk_out_last     (bulk_out_last_w),
        .bulk_in_valid     (bulk_in_valid_w),
        .bulk_in_ready     (bulk_in_ready_w),
        .bulk_in_data      (bulk_in_data_w),
        .bulk_in_keep      (bulk_in_keep_w),
        .bulk_in_last      (bulk_in_last_w),
        .bulk_in_flush     (1'b0),
        .ep0_req_setup     (ep0_req_setup_w),
        .ep0_req_valid     (ep0_req_valid_w),
        .ep0_req_type      (ep0_req_type_w),
        .ep0_req_request   (ep0_req_request_w),
        .ep0_req_value     (ep0_req_value_w),
        .ep0_req_index     (ep0_req_index_w),
        .ep0_req_length    (ep0_req_length_w),
        .ep0_req_stall     (ep0_req_stall_w),
        .ep0_req_in_valid  (ep0_req_in_valid_w),
        .ep0_req_in_ready  (ep0_req_in_ready_w),
        .ep0_req_in_data   (ep0_req_in_data_w),
        .ep0_req_in_be     (ep0_req_in_be_w),
        .ep0_req_in_last   (ep0_req_in_last_w),
        .ep0_req_out_valid (ep0_req_out_valid_w),
        .ep0_req_out_data  (ep0_req_out_data_w),
        .ep0_req_out_be    (ep0_req_out_be_w),
        .ep0_req_out_last  (ep0_req_out_last_w),
        .ep0_req_done      (ep0_req_done_w),
        .link_activity     (link_activity_w),
        .recovery_req      (recovery_req_w),
        .usb_configured    (usb_configured_w),
        .lgo_u1            (lgo_u1_w),
        .lgo_u2            (lgo_u2_w),
        .lgo_u3            (lgo_u3_w),
        .lpma              (lpma_w),
        .tx_pending        (tx_pending_w),
        .u2_timeout        (u2_timeout_w),
        .remote_wakeup_req (remote_wakeup_w),
        .u1_enable         (u1_enable_w),
        .u2_enable         (u2_enable_w)
    );

    usb3_ep0_handler #(
        .STREAM_BENCH (STREAM),
        .ENABLE_CDC (ENABLE_CDC)
    ) u_ep0_handler (
        .stream_status (stream_status_w),
        .clk           (clk125_w),
        .rst           (core_rst_w),
        .req_setup     (ep0_req_setup_w),
        .req_valid     (ep0_req_valid_w),
        .req_type      (ep0_req_type_w),
        .req_request   (ep0_req_request_w),
        .req_value     (ep0_req_value_w),
        .req_index     (ep0_req_index_w),
        .req_length    (ep0_req_length_w),
        .req_stall     (ep0_req_stall_w),
        .req_done      (ep0_req_done_w),
        .req_in_ready  (ep0_req_in_ready_w),
        .req_in_valid  (ep0_req_in_valid_w),
        .req_in_data   (ep0_req_in_data_w),
        .req_in_be     (ep0_req_in_be_w),
        .req_in_last   (ep0_req_in_last_w),
        .req_out_valid (ep0_req_out_valid_w),
        .req_out_data  (ep0_req_out_data_w),
        .req_out_be    (ep0_req_out_be_w),
        .req_out_last  (ep0_req_out_last_w),
        .cdc_dtr       (cdc_dtr_w),
        .cdc_rts       (cdc_rts_w)
    );

    assign user_led0 = u0_w;
    assign user_led1 = usb_configured_w;
    assign user_led2 = gen2_active_w;

    assign dbg_top_w[0]     = pll_locked_w;
    assign dbg_top_w[1]     = core_rst_w;
    assign dbg_top_w[2]     = link_reset_w;
    assign dbg_top_w[3]     = phy_ready_w;
    assign dbg_top_w[4]     = u0_w;
    assign dbg_top_w[5]     = usb_configured_w;
    assign dbg_top_w[6]     = link_activity_w;
    assign dbg_top_w[7]     = recovery_req_w;
    assign dbg_top_w[8]     = gen2_active_w;
    assign dbg_top_w[9]     = phy_lc_valid_w;
    assign dbg_top_w[10]    = lgo_u3_w;
    assign dbg_top_w[11]    = lpma_w;
    assign dbg_top_w[12]    = tx_pending_w;
    assign dbg_top_w[13]    = remote_wakeup_w;
    assign dbg_top_w[14]    = warm_reset_w;
    assign dbg_top_w[15]    = u1_enable_w;
    assign dbg_top_w[16]    = u2_enable_w;
    assign dbg_top_w[17]    = phy_tx_valid_w;
    assign dbg_top_w[18]    = phy_tx_ready_w;
    assign dbg_top_w[19]    = phy_rx_valid_w;
    assign dbg_top_w[20]    = phy_tx_first_w;
    assign dbg_top_w[21]    = phy_tx_last_w;
    assign dbg_top_w[25:22] = phy_rx_ctrl_w;
    assign dbg_top_w[29:26] = phy_tx_ctrl_w;
    // Mux RX vs TX 32-bit word into ILA (prefer RX when valid, else TX).
    assign dbg_top_w[61:30] = phy_rx_valid_w ? phy_rx_data_w :
                              phy_lc_valid_w ? phy_lc_data_w : phy_tx_data_w;
    // In Gen 2 expose double-word transfers without changing the probe width.
    assign dbg_top_w[63:62] = (WIDE_BULK && gen2_active_w) ?
        {phy_tx_hi_valid_w && phy_tx_ready_w, phy_rx_hi_valid_w} : rx_error_count_w[1:0];

    usb3_ila_sys u_ila_sys_debug (
        .clk         (clk125_w),
        .ltssm_state (ltssm_state_w),
        .dbg_phy     (dbg_phy_w),
        .dbg_top     (dbg_top_w),
        .dbg_stat    (dbg_stat_w),
        .dbg_ctrl    (dbg_ctrl_w)
    );

endmodule

`default_nettype wire
