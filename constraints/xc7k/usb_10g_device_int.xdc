################################################################################
# Internal clock-domain constraints for USB 3.2 Gen 2x1 (10 Gbps) on AX7325.
# Apply after top_ax7325.xdc in the project constraints set.
################################################################################

# Worst case Gen 2 PMA clocks. Vivado derives both outputs from each MMCM:
# x5/5 to USRCLK (GT only) and x5/10 to USRCLK2 (all user logic).
# Both clocks halve in Gen 1. Do NOT declare an unrelated 8 ns primary clock
# on the fabric BUFG: the phase and frequency relationship matters to GTX.
create_clock -name tx_pma -period 4.000 [get_pins u_usb_10g_device/u_phy/u_gt/u_gtx/TXOUTCLK]
create_clock -name rx_pma -period 4.000 [get_pins u_usb_10g_device/u_phy/u_gt/u_gtx/RXOUTCLK]

# Keep related MMCM outputs timed. RX follows the recovered host clock.
set_clock_groups -asynchronous \
    -group [get_clocks -include_generated_clocks clk200_p] \
    -group [get_clocks ref125_p] \
    -group [get_clocks -include_generated_clocks tx_pma] \
    -group [get_clocks -include_generated_clocks rx_pma]
