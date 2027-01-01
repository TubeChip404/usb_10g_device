################################################################################
# USB 3.2 Gen 2x1 (10 Gbps) device - board constraints for ALINX AX7325
# Target FPGA: xc7k325tffg900-2 (AX7325 用户手册 V1.1)
# Transceiver: SFP1 on GTX Quad 117 channel 0 (TX K2/K1, RX K6/K5)
# Clocking:    200 MHz differential system clock (AE10/AF10, Bank 33, 1.5 V)
#              for 125 MHz sys_clk & 15.625 MHz oob_clk;
#              125 MHz dedicated low-jitter GTX reference clock on Bank 118
#              MGTREFCLK0 (C8/C7 -> IBUFDS_GTE2 -> GTNORTHREFCLK0 -> Quad 117 QPLL).
################################################################################

# clk200: 200 MHz differential system clock (Bank 33, VCCO = 1.5 V, HP bank).
set_property PACKAGE_PIN AE10 [get_ports {clk200_p}]
set_property IOSTANDARD DIFF_SSTL15 [get_ports {clk200_p}]
set_property PACKAGE_PIN AF10 [get_ports {clk200_n}]
set_property IOSTANDARD DIFF_SSTL15 [get_ports {clk200_n}]

# ref125: 125 MHz dedicated GTX reference clock (Bank 118 MGTREFCLK0P/N ->
#         routed south into Quad 117 QPLL via GTNORTHREFCLK0).
set_property PACKAGE_PIN C8 [get_ports {ref125_p}]
set_property PACKAGE_PIN C7 [get_ports {ref125_n}]

# SuperSpeedPlus serial pair: SFP1 -> GTX Quad 117, channel 0 (GTXE2_CHANNEL_X0Y8).
set_property PACKAGE_PIN K2 [get_ports {sfp_tx_p}]
set_property PACKAGE_PIN K1 [get_ports {sfp_tx_n}]
set_property PACKAGE_PIN K6 [get_ports {sfp_rx_p}]
set_property PACKAGE_PIN K5 [get_ports {sfp_rx_n}]

# SFP1_TX_DIS (Bank 14, VCCO = 3.3 V, active-high disable -> driven 0).
set_property PACKAGE_PIN T28 [get_ports {sfp_tx_disable}]
set_property IOSTANDARD LVCMOS33 [get_ports {sfp_tx_disable}]

# User LEDs on Bank 17 (VCCO = 1.5 V, active high):
#   LED1 (A22): U0 link up
#   LED2 (C19): USB Configured
#   LED3 (B19): Gen 2 (10 Gbps) active
set_property PACKAGE_PIN A22 [get_ports {user_led0}]
set_property IOSTANDARD LVCMOS15 [get_ports {user_led0}]
set_property PACKAGE_PIN C19 [get_ports {user_led1}]
set_property IOSTANDARD LVCMOS15 [get_ports {user_led1}]
set_property PACKAGE_PIN B19 [get_ports {user_led2}]
set_property IOSTANDARD LVCMOS15 [get_ports {user_led2}]

# Board configuration bank (3.3 V QSPI flash).
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# 200 MHz input oscillator.
create_clock -name clk200_p -period 5.0 [get_ports clk200_p]

# 125 MHz dedicated GTX reference clock (C8/C7).
create_clock -name ref125_p -period 8.0 [get_ports ref125_p]

# PLL LOCKED drives only the asynchronous reset synchronizer.
set_false_path -quiet -from [get_pins -quiet u_usb_10g_device/u_clockgen/u_pll/LOCKED]
