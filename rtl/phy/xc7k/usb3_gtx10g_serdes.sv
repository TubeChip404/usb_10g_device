//==============================================================================
// Module Name  : usb3_gtx10g_serdes
// Description  : Dual-rate Kintex-7 GTXE2 transceiver wrapper for USB 3.2
//                Gen 2x1 (10 Gbps) with Gen 1x1 (5 Gbps) fallback.
//                - GTXE2_COMMON QPLL Upper Band (QPLL_CFG=27'h0680181, N=80,
//                  REFCLK_DIV=1): 125 MHz refclk -> 10.0 GHz VCO.
//                  Supports internal fabric 125 MHz refclk via GTGREFCLK
//                  (USE_FABRIC_REFCLK=1) or dedicated pads (AX7325 default).
//                - 80-bit raw fabric interface; the internal PCS stays 40 bits.
//                  TXRATE selects the TX divider, DRP 088 selects RXOUT_DIV.
//                  Only the GT USRCLK inputs require 250 MHz in Gen 2.
//                - Dynamic DRP reconfiguration of 72-bit SSC-tolerant
//                  RXCDR_CFG (9'h0A8..9'h0AC) upon every 5G <-> 10G rate
//                  change, plus live VIO/DRP debug override port.
// Clock Domain : sys_clk (125 MHz), tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G),
//                oob_clk (15.625 MHz).
// Reset Type   : rst, active-high synchronous in sys_clk.
// Latency      : 1 rx_clk pipeline register on rx_code.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb3_gtx10g_serdes #(
    parameter bit          USE_FABRIC_REFCLK = 1'b0,
    parameter bit          USE_NORTH_REFCLK  = 1'b1,
    parameter logic [71:0] RXCDR_CFG_GEN1    = 72'h0388008BFF40200008,
    parameter logic [71:0] RXCDR_CFG_GEN2    = 72'h0380008BFF10200010,
    parameter bit          ENABLE_DFE_GEN2   = 1'b1
) (
    input  wire        sys_clk,
    input  wire        rst,
    input  wire        refclk_p,
    input  wire        refclk_n,
    input  wire        refclk_fabric,
    input  wire        oob_clk,

    input  wire        rate_10g,
    input  wire        rx_eq_training,
    input  wire        tx_polarity,
    input  wire        rx_polarity,
    input  wire        rx_align,
    input  wire        tx_elecidle,
    input  wire        tx_lfps,
    input  wire [19:0] tx_pattern,
    input  wire [79:0] tx_code,
    output wire [79:0] rx_code,
    output wire        rx_elecidle,
    input  wire        rx_reinit,
    input  wire        dbg_disconnect,
    input  wire        dbg_rxcdr_hold,
    input  wire        dbg_cdr_ovrd,
    input  wire        dbg_dfe_en,
    input  wire        dbg_drp_en,
    input  wire        dbg_drp_we,
    input  wire [8:0]  dbg_drp_addr,
    input  wire [15:0] dbg_drp_di,
    output wire [15:0] dbg_drp_do,
    output wire        dbg_drp_rdy,

    output wire        tx_p,
    output wire        tx_n,
    input  wire        rx_p,
    input  wire        rx_n,

    output wire        tx_clk,
    output wire        rx_clk,
    output wire        pll_lock,
    output wire        tx_init_done,
    output wire        rx_init_done,
    output wire        phy_ready,
    output wire        rx_realign,
    output wire [2:0]  rx_bufstatus,
    output wire        rx_cdrlock
);
    logic refclk_gt, refclk_gtg;
    logic qpll_clk, qpll_refclk, qpll_lock, qpll_reset;
    logic tx_gttxreset, tx_userrdy;
    logic rx_gtrxreset, rx_rxpd, rx_userrdy;
    logic init_drp_busy, init_drp_en, init_drp_we;
    logic [8:0]  init_drp_addr;
    logic [15:0] init_drp_di;
    logic        gt_drp_en, gt_drp_we;
    logic [8:0]  gt_drp_addr;
    logic [15:0] gt_drp_di, drp_do;
    logic        drp_rdy;
    logic txoutclk_raw, rxoutclk_raw;
    logic tx_clk_int, rx_clk_int;
    wire tx_pcs_clk, rx_pcs_clk, tx_clocks_ok, rx_clocks_ok;
    wire tx_fsm_done, rx_fsm_done;
    logic tx_reset_done, rx_reset_done;
    logic [63:0] gt_rxdata;
    logic [7:0]  gt_rxcharisk, gt_rxdisperr;
    logic rx_elecidle_raw;
    logic rx_realign_raw;
    logic [2:0] rx_bufstatus_raw;
    logic rx_cdrlock_raw;
    wire [79:0] tx_code_eff, rx_code_w;
    wire [63:0] gt_txdata;
    wire [7:0] gt_txmode, gt_txval;
    logic [79:0] rx_code_q;

    // Synchronize sys_clk controls to tx_clk and rx_clk domains.
    (* ASYNC_REG = "TRUE" *) logic tx_lfps_s1_q, tx_lfps_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_pat_bit_s1_q, tx_pat_bit_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_ei_s1_q, tx_ei_s2_q;
    (* ASYNC_REG = "TRUE" *) logic tx_rate_s1_q, tx_rate_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_align_s1_q, rx_align_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_pol_s1_q, rx_pol_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_rate_s1_q, rx_rate_s2_q;
    (* ASYNC_REG = "TRUE" *) logic rx_dfe_s1_q, rx_dfe_s2_q;

    always_ff @(posedge tx_clk_int) begin
        tx_lfps_s1_q    <= tx_lfps;
        tx_lfps_s2_q    <= tx_lfps_s1_q;
        tx_pat_bit_s1_q <= tx_pattern[0];
        tx_pat_bit_s2_q <= tx_pat_bit_s1_q;
        tx_ei_s1_q      <= tx_elecidle | dbg_disconnect;
        tx_ei_s2_q      <= tx_ei_s1_q;
        tx_rate_s1_q    <= rate_10g;
        tx_rate_s2_q    <= tx_rate_s1_q;
    end

    always_ff @(posedge rx_clk_int) begin
        rx_align_s1_q <= rx_align;
        rx_align_s2_q <= rx_align_s1_q;
        rx_pol_s1_q   <= rx_polarity;
        rx_pol_s2_q   <= rx_pol_s1_q;
        rx_rate_s1_q  <= rate_10g;
        rx_rate_s2_q  <= rx_rate_s1_q;
        rx_dfe_s1_q   <= dbg_dfe_en;
        rx_dfe_s2_q   <= rx_dfe_s1_q;
    end

    assign tx_code_eff = tx_lfps_s2_q ? {80{tx_pat_bit_s2_q}} : tx_code;

    // Reference clock selection: internal fabric 125 MHz via GTGREFCLK or
    // external dedicated MGTREFCLK0 pads via IBUFDS_GTE2.
    generate
        if (USE_FABRIC_REFCLK) begin : g_fabric_refclk
            assign refclk_gt  = 1'b0;
            assign refclk_gtg = refclk_fabric;
        end else begin : g_pad_refclk
            IBUFDS_GTE2 u_refclk_buf (
                .CEB (1'b0),
                .I   (refclk_p),
                .IB  (refclk_n),
                .O   (refclk_gt)
            );
            assign refclk_gtg = 1'b0;
        end
    endgenerate

    // GTXE2_COMMON QPLL Upper Band: 125 MHz * 80 / 1 = 10.0 GHz VCO ->
    // 10.0 Gbps at OUT_DIV=1 (Gen 2) and 5.0 Gbps at OUT_DIV=2 (Gen 1).
    // QPLLREFCLKSEL:
    //   3'b111 = GTGREFCLK (internal fabric clock, USE_FABRIC_REFCLK=1)
    //   3'b001 = GTREFCLK0 (dedicated MGTREFCLK0 via IBUFDS_GTE2; per UG476
    //            Table 2-6, when only one dedicated reference clock drives
    //            GTXE2_COMMON, connect it to GTREFCLK0 with QPLLREFCLKSEL=3'b001
    //            and let Vivado map local or north/south routing automatically,
    //            or connect GTSOUTHREFCLK1 with 3'b110 for Quad above -> below).
    //            Using GTREFCLK0 + 3'b001 is Xilinx's recommended single-clock
    //            form; Vivado swaps the pin AND updates QPLLREFCLKSEL in bitgen.
    localparam logic [2:0] QPLL_REFSEL_P =
        USE_FABRIC_REFCLK ? 3'b111 : 3'b001;
    GTXE2_COMMON #(
        .SIM_QPLLREFCLK_SEL       (QPLL_REFSEL_P),
        .SIM_RESET_SPEEDUP        ("FALSE"),
        .SIM_VERSION              ("4.0"),
        .BIAS_CFG                 (64'h0000040000001000),
        .COMMON_CFG               (32'h00000000),
        .QPLL_CFG                 (27'h0680181),       // bit[6]=0 -> Upper Band (9.8-12.5 GHz)
        .QPLL_CLKOUT_CFG          (4'b0000),
        .QPLL_COARSE_FREQ_OVRD    (6'b010000),
        .QPLL_COARSE_FREQ_OVRD_EN (1'b0),
        .QPLL_CP                  (10'b0000011111),
        .QPLL_CP_MONITOR_EN       (1'b0),
        .QPLL_DMONITOR_SEL        (1'b0),
        .QPLL_FBDIV               (10'b0100100000),    // N = 80
        .QPLL_FBDIV_MONITOR_EN    (1'b0),
        .QPLL_FBDIV_RATIO         (1'b1),
        .QPLL_INIT_CFG            (24'h000006),
        .QPLL_LOCK_CFG            (16'h21E8),
        .QPLL_LPF                 (4'b1101),
        .QPLL_REFCLK_DIV          (1)
    ) u_qpll (
        .BGBYPASSB      (1'b1),
        .BGMONITORENB   (1'b1),
        .BGPDB          (1'b1),
        .BGRCALOVRD     (5'b11111),
        .DRPADDR        (8'd0),
        .DRPCLK         (sys_clk),
        .DRPDI          (16'd0),
        .DRPEN          (1'b0),
        .DRPWE          (1'b0),
        .GTGREFCLK      (refclk_gtg),
        .GTNORTHREFCLK0 (1'b0),
        .GTNORTHREFCLK1 (1'b0),
        .GTREFCLK0      (refclk_gt),
        .GTREFCLK1      (1'b0),
        .GTSOUTHREFCLK0 (1'b0),
        .GTSOUTHREFCLK1 (1'b0),
        .PMARSVD        (8'd0),
        .QPLLLOCKDETCLK (sys_clk),
        .QPLLLOCKEN     (1'b1),
        .QPLLOUTRESET   (1'b0),
        .QPLLPD         (1'b0),
        .QPLLREFCLKSEL  (QPLL_REFSEL_P),
        .QPLLRESET      (qpll_reset),
        .QPLLRSVD1      (16'd0),
        .QPLLRSVD2      (5'b11111),
        .RCALENB        (1'b1),
        .DRPDO          (),
        .DRPRDY         (),
        .QPLLDMONITOR   (),
        .QPLLFBCLKLOST  (),
        .QPLLLOCK       (qpll_lock),
        .QPLLOUTCLK     (qpll_clk),
        .QPLLOUTREFCLK  (qpll_refclk),
        .QPLLREFCLKLOST (),
        .REFCLKOUTMONITOR ()
    );

    usb3_gtx10g_tx_init u_tx_init (
        .clk           (sys_clk),
        .rst           (rst),
        .restart       (1'b0),
        .pll_lock      (qpll_lock),
        .tx_reset_done (tx_reset_done),
        .pll_reset     (qpll_reset),
        .gttxreset     (tx_gttxreset),
        .txuserrdy     (tx_userrdy),
        .ready         (tx_fsm_done)
    );

    usb3_gtx10g_rx_init #(
        .RXCDR_CFG_GEN1 (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2 (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2(ENABLE_DFE_GEN2)
    ) u_rx_init (
        .clk           (sys_clk),
        .rst           (rst),
        .restart       (rx_reinit),
        .cdr_ovrd_en   (dbg_cdr_ovrd),
        .rate_10g      (rate_10g),
        .pll_lock      (qpll_lock),
        .rx_reset_done (rx_reset_done),
        .drp_rdy       (drp_rdy),
        .drp_do        (drp_do),
        .gtrxreset     (rx_gtrxreset),
        .rxpd          (rx_rxpd),
        .rxuserrdy     (rx_userrdy),
        .drp_busy      (init_drp_busy),
        .drp_en        (init_drp_en),
        .drp_we        (init_drp_we),
        .drp_addr      (init_drp_addr),
        .drp_di        (init_drp_di),
        .ready         (rx_fsm_done)
    );

    // Never feed RX from the TX or board clock: host SSC must be tracked.
    // The buffers isolate the PMA outputs from the two independent CMTs.
    // TXRATE is sampled by the old TXUSRCLK2 before resetting its MMCM.
    // Keep the rate synchronizer running independently of tx_init_done.
    (* ASYNC_REG = "TRUE" *) logic tx_rate_ack1_q, tx_rate_ack2_q;
    always_ff @(posedge sys_clk) begin
        tx_rate_ack1_q <= tx_rate_s2_q;
        tx_rate_ack2_q <= tx_rate_ack1_q;
    end
    usb3_gtx80_clocks u_tx_clocks (
        .sys_clk(sys_clk), .reset(rst || tx_gttxreset),
        .rate(tx_rate_ack2_q), .outclk(txoutclk_raw),
        .pcs_clk(tx_pcs_clk), .fabric_clk(tx_clk_int), .ready(tx_clocks_ok)
    );
    usb3_gtx80_clocks u_rx_clocks (
        .sys_clk(sys_clk), .reset(rst || rx_gtrxreset),
        .rate(rate_10g), .outclk(rxoutclk_raw),
        .pcs_clk(rx_pcs_clk), .fabric_clk(rx_clk_int), .ready(rx_clocks_ok)
    );
    assign tx_init_done = tx_fsm_done && tx_clocks_ok && (tx_rate_ack2_q == rate_10g);
    assign rx_init_done = rx_fsm_done && rx_clocks_ok;

    assign tx_clk       = tx_clk_int;
    assign rx_clk       = rx_clk_int;
    assign pll_lock     = qpll_lock;
    assign phy_ready    = tx_init_done & rx_init_done & qpll_lock;
    assign rx_elecidle  = rx_elecidle_raw;
    assign rx_realign   = rx_realign_raw;
    assign rx_bufstatus = rx_bufstatus_raw;
    assign rx_cdrlock   = rx_cdrlock_raw;

    // Re-center the GTX elastic buffer once the recovered clock has settled.
    // Only during Gen 2 Polling.RxEQ: never reset an active packet or retrigger
    // on a latched RXBUFSTATUS. TSEQ lasts ~6.9 ms at the board settings.
    wire rx_buf_reset;
    usb3_gtx10g_buf_init u_buf_init (
        .clk(sys_clk), .rst(rst),
        .training(rate_10g && rx_eq_training && rx_init_done),
        .buf_reset(rx_buf_reset)
    );

    // Mux DRP between RX rate-switch RXCDR_CFG loader and live VIO debug port.
    assign gt_drp_en   = init_drp_busy ? init_drp_en   : dbg_drp_en;
    assign gt_drp_we   = init_drp_busy ? init_drp_we   : dbg_drp_we;
    assign gt_drp_addr = init_drp_busy ? init_drp_addr : dbg_drp_addr;
    assign gt_drp_di   = init_drp_busy ? init_drp_di   : dbg_drp_di;
    assign dbg_drp_do  = drp_do;
    assign dbg_drp_rdy = (~init_drp_busy) & drp_rdy;

    // Raw 8b/10b bypass: the two sideband bits extend each lane to 10 bits.
    // Lane zero is earliest on the wire (including in Gen 1 fallback).
    for (genvar lane = 0; lane < 8; lane++) begin : g_raw_lane
        assign gt_txdata[lane*8 +: 8] = tx_code_eff[lane*10 +: 8];
        assign gt_txval[lane] = tx_code_eff[lane*10 + 8];
        assign gt_txmode[lane] = tx_code_eff[lane*10 + 9];
        assign rx_code_w[lane*10 +: 10] = {gt_rxdisperr[lane], gt_rxcharisk[lane],
                                          gt_rxdata[lane*8 +: 8]};
    end

    always_ff @(posedge rx_clk_int) begin
        rx_code_q <= rx_code_w;
    end
    assign rx_code = rx_code_q;

    GTXE2_CHANNEL #(
        .SIM_CPLLREFCLK_SEL             (3'b001),
        .SIM_RECEIVER_DETECT_PASS       ("TRUE"),
        .SIM_RESET_SPEEDUP              ("FALSE"),
        .SIM_TX_EIDLE_DRIVE_LEVEL       ("X"),
        .SIM_VERSION                    ("4.0"),

        // CPLL unused (powered down); channel runs off QPLL.
        .CPLL_CFG                       (24'hBC07DC),
        .CPLL_FBDIV                     (4),
        .CPLL_FBDIV_45                  (5),
        .CPLL_INIT_CFG                  (24'h00001E),
        .CPLL_LOCK_CFG                  (16'h01E8),
        .CPLL_REFCLK_DIV                (1),

        // Two 40-bit internal PCS words per 80-bit fabric transfer.
        .TXOUT_DIV                      (2),
        .RXOUT_DIV                      (2),
        .TX_CLK25_DIV                   (5),
        .RX_CLK25_DIV                   (5),
        .TX_CLKMUX_PD                   (1'b1),
        .RX_CLKMUX_PD                   (1'b1),
        .TX_DATA_WIDTH                  (80),
        .TX_INT_DATAWIDTH               (1),
        .RX_DATA_WIDTH                  (80),
        .RX_INT_DATAWIDTH               (1),
        .TX_XCLK_SEL                    ("TXOUT"),
        .RX_XCLK_SEL                    ("RXREC"),
        .OUTREFCLK_SEL_INV              (2'b11),

        // Reset timing.
        .TXPCSRESET_TIME                (5'b00001),
        .RXPCSRESET_TIME                (5'b00001),
        .TXPMARESET_TIME                (5'b00001),
        .RXPMARESET_TIME                (5'b00011),
        .RXBUFRESET_TIME                (5'b00001),
        .RXCDRFREQRESET_TIME            (5'b00001),
        .RXCDRPHRESET_TIME              (5'b00001),
        .RXISCANRESET_TIME              (5'b00001),
        .RXDFELPMRESET_TIME             (7'b0001111),

        // Comma alignment on any byte (enabled only in Gen 1; disabled in Gen 2).
        .ALIGN_COMMA_DOUBLE             ("FALSE"),
        .ALIGN_COMMA_ENABLE             (10'b1111111111),
        .ALIGN_COMMA_WORD               (1),
        .ALIGN_MCOMMA_DET               ("TRUE"),
        .ALIGN_MCOMMA_VALUE             (10'b1010000011),
        .ALIGN_PCOMMA_DET               ("TRUE"),
        .ALIGN_PCOMMA_VALUE             (10'b0101111100),
        .DEC_MCOMMA_DETECT              ("TRUE"),
        .DEC_PCOMMA_DETECT              ("TRUE"),
        .DEC_VALID_COMMA_ONLY           ("TRUE"),
        .SHOW_REALIGN_COMMA             ("TRUE"),
        .RXSLIDE_AUTO_WAIT              (7),
        .RXSLIDE_MODE                   ("OFF"),

        // Clock correction & channel bonding disabled (handled in fabric).
        .CBCC_DATA_SOURCE_SEL           ("DECODED"),
        .CHAN_BOND_KEEP_ALIGN           ("FALSE"),
        .CHAN_BOND_MAX_SKEW             (1),
        .CHAN_BOND_SEQ_1_1              (10'b0000000000),
        .CHAN_BOND_SEQ_1_2              (10'b0000000000),
        .CHAN_BOND_SEQ_1_3              (10'b0000000000),
        .CHAN_BOND_SEQ_1_4              (10'b0000000000),
        .CHAN_BOND_SEQ_1_ENABLE         (4'b1111),
        .CHAN_BOND_SEQ_2_1              (10'b0000000000),
        .CHAN_BOND_SEQ_2_2              (10'b0000000000),
        .CHAN_BOND_SEQ_2_3              (10'b0000000000),
        .CHAN_BOND_SEQ_2_4              (10'b0000000000),
        .CHAN_BOND_SEQ_2_ENABLE         (4'b1111),
        .CHAN_BOND_SEQ_2_USE            ("FALSE"),
        .CHAN_BOND_SEQ_LEN              (1),
        .CLK_CORRECT_USE                ("FALSE"),
        .CLK_COR_KEEP_IDLE              ("FALSE"),
        .CLK_COR_MAX_LAT                (10),
        .CLK_COR_MIN_LAT                (8),
        .CLK_COR_PRECEDENCE             ("TRUE"),
        .CLK_COR_REPEAT_WAIT            (0),
        .CLK_COR_SEQ_1_1                (10'b0100000000),
        .CLK_COR_SEQ_1_2                (10'b0000000000),
        .CLK_COR_SEQ_1_3                (10'b0000000000),
        .CLK_COR_SEQ_1_4                (10'b0000000000),
        .CLK_COR_SEQ_1_ENABLE           (4'b1111),
        .CLK_COR_SEQ_2_1                (10'b0100000000),
        .CLK_COR_SEQ_2_2                (10'b0000000000),
        .CLK_COR_SEQ_2_3                (10'b0000000000),
        .CLK_COR_SEQ_2_4                (10'b0000000000),
        .CLK_COR_SEQ_2_ENABLE           (4'b1111),
        .CLK_COR_SEQ_2_USE              ("FALSE"),
        .CLK_COR_SEQ_LEN                (1),
        .FTS_DESKEW_SEQ_ENABLE          (4'b1111),
        .FTS_LANE_DESKEW_CFG            (4'b1111),
        .FTS_LANE_DESKEW_EN             ("FALSE"),

        // Elastic buffers enabled; auto-reset on dynamic rate change.
        .TXBUF_EN                       ("TRUE"),
        .TXBUF_RESET_ON_RATE_CHANGE     ("TRUE"),
        .RXBUF_EN                       ("TRUE"),
        .RXBUF_ADDR_MODE                ("FAST"),
        .RXBUF_EIDLE_HI_CNT             (4'b1000),
        .RXBUF_EIDLE_LO_CNT             (4'b0000),
        .RXBUF_RESET_ON_CB_CHANGE       ("TRUE"),
        .RXBUF_RESET_ON_COMMAALIGN      ("FALSE"),
        .RXBUF_RESET_ON_EIDLE           ("FALSE"),
        .RXBUF_RESET_ON_RATE_CHANGE     ("TRUE"),
        .RXBUF_THRESH_OVFLW             (61),
        .RXBUF_THRESH_OVRD              ("FALSE"),
        .RXBUF_THRESH_UNDFLW            (4),
        .RX_BUFFER_CFG                  (6'b000000),
        .RX_DEFER_RESET_BUF_EN          ("TRUE"),
        .RX_DISPERR_SEQ_MATCH           ("TRUE"),

        // SSC-tolerant CDR & LPM/DFE equalizer settings (initial Gen 1;
        // dynamically updated via DRP to RXCDR_CFG_GEN2 when switching to 10G).
        .RXCDR_CFG                      (RXCDR_CFG_GEN1),
        .RXCDR_FR_RESET_ON_EIDLE        (1'b0),
        .RXCDR_HOLD_DURING_EIDLE        (1'b1),
        .RXCDR_LOCK_CFG                 (6'b010101),
        .RXCDR_PH_RESET_ON_EIDLE        (1'b0),
        .RX_DFE_LPM_CFG                 (16'h0904),
        .RX_DFE_LPM_HOLD_DURING_EIDLE   (1'b1),
        .RXLPM_HF_CFG                   (14'b00000011110000),
        .RXLPM_LF_CFG                   (14'b00000011110000),
        .RX_DFE_GAIN_CFG                (23'h020FEA),
        .RX_DFE_H2_CFG                  (12'b000000000000),
        .RX_DFE_H3_CFG                  (12'b000001000000),
        .RX_DFE_H4_CFG                  (11'b00011110000),
        .RX_DFE_H5_CFG                  (11'b00011100000),
        .RX_DFE_KL_CFG                  (13'b0000011111110),
        .RX_DFE_KL_CFG2                 (32'h301148AC),
        .RX_DFE_UT_CFG                  (17'b10001111000000000),
        .RX_DFE_VP_CFG                  (17'b00011111100000011),
        .RX_DFE_XYD_CFG                 (13'b0000000000000),
        .RX_OS_CFG                      (13'b0000010000000),
        .RX_BIAS_CFG                    (12'b000000000100),
        .RX_CM_SEL                      (2'b11),
        .RX_CM_TRIM                     (3'b010),
        .PMA_RSV                        (32'h00018480),
        .PMA_RSV2                       (16'h2050),
        .PMA_RSV3                       (2'b00),
        .PMA_RSV4                       (32'h00000000),
        .TERM_RCAL_CFG                  (5'b10000),
        .TERM_RCAL_OVRD                 (1'b0),

        // OOB / LFPS detector powered up (bit 8) and clocked from CLKRSVD[0] (bit 3).
        .PCS_PCIE_EN                    ("FALSE"),
        .PCS_RSVD_ATTR                  (48'h0000_0000_0108),
        .RXOOB_CFG                      (7'b0000110),
        .RX_SIG_VALID_DLY               (10),
        .SAS_MAX_COM                    (64),
        .SAS_MIN_COM                    (36),
        .SATA_BURST_SEQ_LEN             (4'b0101),
        .SATA_BURST_VAL                 (3'b100),
        .SATA_CPLL_CFG                  ("VCO_3000MHZ"),
        .SATA_EIDLE_VAL                 (3'b100),
        .SATA_MAX_BURST                 (8),
        .SATA_MAX_INIT                  (21),
        .SATA_MAX_WAKE                  (7),
        .SATA_MIN_BURST                 (4),
        .SATA_MIN_INIT                  (12),
        .SATA_MIN_WAKE                  (4),

        // TX electrical / swing / misc settings.
        .TX_DRIVE_MODE                  ("DIRECT"),
        .TX_DEEMPH0                     (5'b00000),
        .TX_DEEMPH1                     (5'b00000),
        .TX_EIDLE_ASSERT_DELAY          (3'b110),
        .TX_EIDLE_DEASSERT_DELAY        (3'b100),
        .TX_LOOPBACK_DRIVE_HIZ          ("FALSE"),
        .TX_MAINCURSOR_SEL              (1'b0),
        .TX_MARGIN_FULL_0               (7'b1001110),
        .TX_MARGIN_FULL_1               (7'b1001001),
        .TX_MARGIN_FULL_2               (7'b1000101),
        .TX_MARGIN_FULL_3               (7'b1000010),
        .TX_MARGIN_FULL_4               (7'b1000000),
        .TX_MARGIN_LOW_0                (7'b1000110),
        .TX_MARGIN_LOW_1                (7'b1000100),
        .TX_MARGIN_LOW_2                (7'b1000010),
        .TX_MARGIN_LOW_3                (7'b1000000),
        .TX_MARGIN_LOW_4                (7'b1000000),
        .TX_PREDRIVER_MODE              (1'b0),
        .TX_QPI_STATUS_EN               (1'b0),
        .TX_RXDETECT_CFG                (14'h1832),
        .TX_RXDETECT_REF                (3'b100),
        .TXGEARBOX_EN                   ("FALSE"),
        .RXGEARBOX_EN                   ("FALSE"),
        .GEARBOX_MODE                   (3'b000),
        .TXDLY_CFG                      (16'h001F),
        .TXDLY_LCFG                     (9'h030),
        .TXDLY_TAP_CFG                  (16'h0000),
        .TXPHDLY_CFG                    (24'h084020),
        .TXPH_CFG                       (16'h0780),
        .TXPH_MONITOR_SEL               (5'b00000),
        .RXDLY_CFG                      (16'h001F),
        .RXDLY_LCFG                     (9'h030),
        .RXDLY_TAP_CFG                  (16'h0000),
        .RXPHDLY_CFG                    (24'h084020),
        .RXPH_CFG                       (24'h000000),
        .RXPH_MONITOR_SEL               (5'b00000),
        .RX_DDI_SEL                     (6'b000000),
        .RX_DEBUG_CFG                   (12'b000000000000),
        .RXPRBS_ERR_LOOPBACK            (1'b0),
        .PD_TRANS_TIME_FROM_P2          (12'h03C),
        .PD_TRANS_TIME_NONE_P2          (8'h3C),
        .PD_TRANS_TIME_TO_P2            (8'h64),
        .TRANS_TIME_RATE                (8'h0E),
        .DMONITOR_CFG                   (24'h000A00),
        .ES_CONTROL                     (6'b000000),
        .ES_ERRDET_EN                   ("FALSE"),
        .ES_EYE_SCAN_EN                 ("TRUE"),
        .ES_HORZ_OFFSET                 (12'h000),
        .ES_PMA_CFG                     (10'b0000000000),
        .ES_PRESCALE                    (5'b00000),
        .ES_QUALIFIER                   (80'h00000000000000000000),
        .ES_QUAL_MASK                   (80'h00000000000000000000),
        .ES_SDATA_MASK                  (80'h00000000000000000000),
        .ES_VERT_OFFSET                 (9'b000000000),
        .TST_RSV                        (32'h00000000),
        .UCODEER_CLR                    (1'b0)
    ) u_gtx (
        // QPLL selected for both TX and RX; CPLL powered down.
        .CPLLLOCKDETCLK                 (sys_clk),
        .CPLLLOCKEN                     (1'b0),
        .CPLLPD                         (1'b1),
        .CPLLREFCLKSEL                  (3'b001),
        .CPLLRESET                      (1'b0),
        .GTGREFCLK                      (1'b0),
        .GTNORTHREFCLK0                 (1'b0),
        .GTNORTHREFCLK1                 (1'b0),
        .GTREFCLK0                      (1'b0),
        .GTREFCLK1                      (1'b0),
        .GTSOUTHREFCLK0                 (1'b0),
        .GTSOUTHREFCLK1                 (1'b0),
        .QPLLCLK                        (qpll_clk),
        .QPLLREFCLK                     (qpll_refclk),
        .TXSYSCLKSEL                    (2'b11),
        .RXSYSCLKSEL                    (2'b11),

        // DRP port (shared between rate-switch RXCDR_CFG loader & debug).
        .DRPADDR                        (gt_drp_addr),
        .DRPCLK                         (sys_clk),
        .DRPDI                          (gt_drp_di),
        .DRPEN                          (gt_drp_en),
        .DRPWE                          (gt_drp_we),

        // OOB clock on CLKRSVD[0].
        .CLKRSVD                        ({3'b000, oob_clk}),

        // Reset & general control.
        .CFGRESET                       (1'b0),
        .GTRESETSEL                     (1'b0),
        .GTRSVD                         (16'd0),
        .GTRXRESET                      (rx_gtrxreset),
        .GTTXRESET                      (tx_gttxreset),
        .LOOPBACK                       (3'b000),
        .PCSRSVDIN                      (16'd0),
        .PCSRSVDIN2                     (5'd0),
        .PMARSVDIN                      (5'd0),
        .PMARSVDIN2                     (5'd0),
        .RESETOVRD                      (1'b0),
        .SETERRSTATUS                   (1'b0),
        .TSTIN                          (20'hFFFFF),

        // Eye scan.
        .EYESCANMODE                    (1'b0),
        .EYESCANRESET                   (1'b0),
        .EYESCANTRIGGER                 (1'b0),

        // RX path: 80-bit raw (8b/10b bypassed), dynamic /2 (5G) vs /1 (10G).
        .GTXRXN                         (rx_n),
        .GTXRXP                         (rx_p),
        .RX8B10BEN                      (1'b0),
        .RXBUFRESET                     (rx_buf_reset),
        .RXCDRFREQRESET                 (1'b0),
        .RXCDRHOLD                      (dbg_rxcdr_hold),
        .RXCDROVRDEN                    (1'b0),
        .RXCDRRESET                     (1'b0),
        .RXCDRRESETRSV                  (1'b0),
        .RXCHBONDEN                     (1'b0),
        .RXCHBONDI                      (5'd0),
        .RXCHBONDLEVEL                  (3'd0),
        .RXCHBONDMASTER                 (1'b0),
        .RXCHBONDSLAVE                  (1'b0),
        .RXCOMMADETEN                   (~rx_rate_s2_q),
        .RXDDIEN                        (1'b0),
        .RXDFEAGCHOLD                   (1'b0),
        .RXDFEAGCOVRDEN                 (1'b0),
        .RXDFECM1EN                     (1'b0),
        .RXDFELFHOLD                    (1'b0),
        .RXDFELFOVRDEN                  (1'b0),
        .RXDFELPMRESET                  (1'b0),
        .RXDFETAP2HOLD                  (1'b0),
        .RXDFETAP2OVRDEN                (1'b0),
        .RXDFETAP3HOLD                  (1'b0),
        .RXDFETAP3OVRDEN                (1'b0),
        .RXDFETAP4HOLD                  (1'b0),
        .RXDFETAP4OVRDEN                (1'b0),
        .RXDFETAP5HOLD                  (1'b0),
        .RXDFETAP5OVRDEN                (1'b0),
        .RXDFEUTHOLD                    (1'b0),
        .RXDFEUTOVRDEN                  (1'b0),
        .RXDFEVPHOLD                    (1'b0),
        .RXDFEVPOVRDEN                  (1'b0),
        .RXDFEVSEN                      (1'b0),
        .RXDFEXYDEN                     (1'b1),
        .RXDFEXYDHOLD                   (1'b0),
        .RXDFEXYDOVRDEN                 (1'b0),
        .RXDLYBYPASS                    (1'b1),
        .RXDLYEN                        (1'b0),
        .RXDLYOVRDEN                    (1'b0),
        .RXDLYSRESET                    (1'b0),
        .RXELECIDLEMODE                 (2'b00),
        .RXGEARBOXSLIP                  (1'b0),
        .RXLPMEN                        (~((ENABLE_DFE_GEN2 | rx_dfe_s2_q) & rx_rate_s2_q)),
        .RXLPMHFHOLD                    (1'b0),
        .RXLPMHFOVRDEN                  (1'b0),
        .RXLPMLFHOLD                    (1'b0),
        .RXLPMLFKLOVRDEN                (1'b0),
        .RXMCOMMAALIGNEN                (rx_align_s2_q & ~rx_rate_s2_q),
        .RXMONITORSEL                   (2'b00),
        .RXOOBRESET                     (1'b0),
        .RXOSHOLD                       (1'b0),
        .RXOSOVRDEN                     (1'b0),
        .RXOUTCLKSEL                    (3'b010),
        .RXPCOMMAALIGNEN                (rx_align_s2_q & ~rx_rate_s2_q),
        .RXPCSRESET                     (1'b0),
        .RXPD                           ({2{rx_rxpd | dbg_disconnect}}),
        .RXPHALIGN                      (1'b0),
        .RXPHALIGNEN                    (1'b0),
        .RXPHDLYPD                      (1'b0),
        .RXPHDLYRESET                   (1'b0),
        .RXPHOVRDEN                     (1'b0),
        .RXPMARESET                     (1'b0),
        .RXPOLARITY                     (rx_pol_s2_q),
        .RXPRBSCNTRESET                 (1'b0),
        .RXPRBSSEL                      (3'b000),
        .RXQPIEN                        (1'b0),
        .RXRATE                         (3'b000),
        .RXSLIDE                        (1'b0),
        .RXUSERRDY                      (rx_userrdy && rx_clocks_ok),
        .RXUSRCLK                       (rx_pcs_clk),
        .RXUSRCLK2                      (rx_clk_int),

        // TX path: 80-bit raw (8b/10b bypassed), dynamic /2 (5G) vs /1 (10G).
        .TX8B10BBYPASS                  (8'b0000_0000),
        .TX8B10BEN                      (1'b0),
        .TXBUFDIFFCTRL                  (3'b100),
        .TXCHARDISPMODE                 (gt_txmode),
        .TXCHARDISPVAL                  (gt_txval),
        .TXCHARISK                      (8'b0000_0000),
        .TXCOMINIT                      (1'b0),
        .TXCOMSAS                       (1'b0),
        .TXCOMWAKE                      (1'b0),
        .TXDATA                         (gt_txdata),
        .TXDEEMPH                       (1'b0),
        .TXDETECTRX                     (1'b0),
        .TXDIFFCTRL                     (4'b1100),
        .TXDIFFPD                       (1'b0),
        .TXDLYBYPASS                    (1'b1),
        .TXDLYEN                        (1'b0),
        .TXDLYHOLD                      (1'b0),
        .TXDLYOVRDEN                    (1'b0),
        .TXDLYSRESET                    (1'b0),
        .TXDLYUPDOWN                    (1'b0),
        .TXELECIDLE                     (tx_ei_s2_q),
        .TXHEADER                       (3'b000),
        .TXINHIBIT                      (1'b0),
        .TXMAINCURSOR                   (7'd0),
        .TXMARGIN                       (3'b000),
        .TXOUTCLKSEL                    (3'b010),
        .TXPCSRESET                     (1'b0),
        .TXPD                           ({2{dbg_disconnect}}),
        .TXPDELECIDLEMODE               (1'b1),
        .TXPHALIGN                      (1'b0),
        .TXPHALIGNEN                    (1'b0),
        .TXPHDLYPD                      (1'b0),
        .TXPHDLYRESET                   (1'b0),
        .TXPHDLYTSTCLK                  (1'b0),
        .TXPHINIT                       (1'b0),
        .TXPHOVRDEN                     (1'b0),
        .TXPISOPD                       (1'b0),
        .TXPMARESET                     (1'b0),
        .TXPOLARITY                     (tx_polarity),
        // USB 3.2 Gen 2 (10 Gbps) standard ~-3 dB TX de-emphasis (CP0/preset)
        // improves host receiver eye opening over passive SFP-to-USB3 cables.
        .TXPOSTCURSOR                   (tx_rate_s2_q ? 5'd10 : 5'd0),
        .TXPOSTCURSORINV                (1'b0),
        .TXPRBSFORCEERR                 (1'b0),
        .TXPRBSSEL                      (3'b000),
        .TXPRECURSOR                    (tx_rate_s2_q ? 5'd3 : 5'd0),
        .TXPRECURSORINV                 (1'b0),
        .TXQPIBIASEN                    (1'b0),
        .TXQPISTRONGPDOWN               (1'b0),
        .TXQPIWEAKPUP                   (1'b0),
        .TXRATE                         (tx_rate_s2_q ? 3'b001 : 3'b010),
        .TXSEQUENCE                     (7'd0),
        .TXSTARTSEQ                     (1'b0),
        .TXSWING                        (1'b0),
        .TXUSERRDY                      (tx_userrdy && tx_clocks_ok),
        .TXUSRCLK                       (tx_pcs_clk),
        .TXUSRCLK2                      (tx_clk_int),

        // Outputs.
        .CPLLLOCK                       (),
        .DRPDO                          (drp_do),
        .DRPRDY                         (drp_rdy),
        .GTXTXN                         (tx_n),
        .GTXTXP                         (tx_p),
        .RXCHARISK                      (gt_rxcharisk),
        .RXDATA                         (gt_rxdata),
        .RXDISPERR                      (gt_rxdisperr),
        .RXBYTEREALIGN                  (rx_realign_raw),
        .RXBUFSTATUS                    (rx_bufstatus_raw),
        .RXCDRLOCK                      (rx_cdrlock_raw),
        .RXELECIDLE                     (rx_elecidle_raw),
        .RXOUTCLK                       (rxoutclk_raw),
        .RXRESETDONE                    (rx_reset_done),
        .TXOUTCLK                       (txoutclk_raw),
        .TXRESETDONE                    (tx_reset_done)
    );

endmodule

// Each PMA clock is 125/250 MHz. A fixed x5 ratio keeps the VCO at
// 625/1250 MHz and produces edge-aligned USRCLK and USRCLK2 outputs.
// Restart on a divider change and qualify LOCKED in the always-on domain.
module usb3_gtx80_clocks (
    input wire sys_clk, reset, rate, outclk,
    output wire pcs_clk, fabric_clk, ready
);
    wire ref_clk, fb, feedback, fast, slow, locked;
    logic previous_rate = 0;
    logic [4:0] settle = '1;
    logic mmcm_reset = 1'b1;
    (* ASYNC_REG = "TRUE" *) logic [2:0] lock_sync = 0;
    always_ff @(posedge sys_clk) begin
        previous_rate <= rate;
        if (reset || previous_rate != rate) settle <= '1;
        else if (settle != 0) settle <= settle - 1'b1;
        mmcm_reset <= reset || previous_rate != rate || settle != 0;
        if (reset || previous_rate != rate || mmcm_reset) lock_sync <= '0;
        else lock_sync <= {lock_sync[1:0], locked};
    end
    assign ready = &lock_sync;
    BUFG u_source (.I(outclk), .O(ref_clk));
    MMCME2_BASE #(
        .CLKIN1_PERIOD(4.0), .DIVCLK_DIVIDE(1), .CLKFBOUT_MULT_F(5.0),
        .CLKOUT0_DIVIDE_F(5.0), .CLKOUT1_DIVIDE(10), .BANDWIDTH("HIGH")
    ) u_mmcm (
        .CLKIN1(ref_clk), .PWRDWN(1'b0), .RST(mmcm_reset),
        .CLKFBIN(feedback), .CLKFBOUT(fb), .LOCKED(locked),
        .CLKOUT0(fast), .CLKOUT1(slow), .CLKFBOUTB(), .CLKOUT0B(),
        .CLKOUT1B(), .CLKOUT2(), .CLKOUT2B(), .CLKOUT3(), .CLKOUT3B(),
        .CLKOUT4(), .CLKOUT5(), .CLKOUT6()
    );
    BUFG u_feedback (.I(fb), .O(feedback));
    BUFG u_pcs (.I(fast), .O(pcs_clk));
    BUFG u_fabric (.I(slow), .O(fabric_clk));
endmodule

`default_nettype wire
