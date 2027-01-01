//==============================================================================
// Module Name  : usb_10g_device_xc7k
// Description  : Board top-level wrapper for ALINX AX7325 (XC7K325T-2FFG900I)
//                implementing USB 3.2 Gen 2x1 (10 Gbps, with Gen 1x1 5 Gbps
//                fallback) over SFP1 (GTX Quad 117 Ch0: TX K2/K1, RX K6/K5).
//                - Uses GTXE2_COMMON QPLL @ 10.0 GHz + dynamic DRP SSC-adapted
//                  RXCDR_CFG (RXCDR_CFG_GEN1 / RXCDR_CFG_GEN2).
//                - Default USE_FABRIC_REFCLK=0 + USE_NORTH_REFCLK=1 uses the
//                  onboard dedicated 125 MHz low-jitter differential oscillator
//                  on Bank 118 MGTREFCLK0 (C8/C7 -> IBUFDS_GTE2 ->
//                  GTNORTHREFCLK0 into Quad 117 QPLL).
//                - LED1 (A22): U0 link up
//                - LED2 (C19): USB Configured
//                - LED3 (B19): Gen 2 (10 Gbps) active
// Clock Domain : clk200_p/n (200 MHz) -> clk125 (125 MHz), clk_oob (15.625 MHz),
//                80-bit GTX tx_clk/rx_clk (62.5 MHz @ 5G, 125 MHz @ 10G).
// Reset Type   : internal active-high core reset from PLL lock.
// Author       : AI-Assisted FPGA Flow
//==============================================================================
`default_nettype none
`timescale 1ns / 1ps

module usb_10g_device_xc7k #(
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
    output wire sfp_tx_disable,
    output wire user_led0,
    output wire user_led1,
    output wire user_led2
);
    assign sfp_tx_disable = 1'b0;

    usb_10g_device #(
        .STREAM_BENCH        (STREAM_BENCH),
        .WIDE_BULK           (WIDE_BULK),
        .EARLY_BULK_IN       (EARLY_BULK_IN),
        .BULK_T2_HOLD        (BULK_T2_HOLD),
        .DIRECTED_LOOPBACK   (DIRECTED_LOOPBACK),
        .LOOPBACK_CAPABLE    (LOOPBACK_CAPABLE),
        .WITH_LPM            (WITH_LPM),
        .MAX_BURST           (MAX_BURST),
        .BULK_IN_IDLE_CYCLES (BULK_IN_IDLE_CYCLES),
        .ENABLE_CDC          (ENABLE_CDC),
        .GEN2_CAPABLE        (GEN2_CAPABLE),
        .RX_POLARITY_INVERT  (RX_POLARITY_INVERT),
        .USE_FABRIC_REFCLK   (USE_FABRIC_REFCLK),
        .USE_NORTH_REFCLK    (USE_NORTH_REFCLK),
        .RXCDR_CFG_GEN1      (RXCDR_CFG_GEN1),
        .RXCDR_CFG_GEN2      (RXCDR_CFG_GEN2),
        .ENABLE_DFE_GEN2     (ENABLE_DFE_GEN2)
    ) u_usb_10g_device (
        .clk200_p  (clk200_p),
        .clk200_n  (clk200_n),
        .ref125_p  (ref125_p),
        .ref125_n  (ref125_n),
        .sfp_tx_p  (sfp_tx_p),
        .sfp_tx_n  (sfp_tx_n),
        .sfp_rx_p  (sfp_rx_p),
        .sfp_rx_n  (sfp_rx_n),
        .user_led0 (user_led0),
        .user_led1 (user_led1),
        .user_led2 (user_led2)
    );

endmodule

`default_nettype wire
