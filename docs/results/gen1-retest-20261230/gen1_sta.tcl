# Usage: vivado -mode batch -source gen1_sta.tcl -tclargs <final.dcp> <report-prefix>
# Only change the timing model of the open checkpoint. No save, no hardware access.
if {$argc != 2} {error "Expected final DCP and report prefix"}
lassign $argv checkpoint prefix
open_checkpoint $checkpoint
set gt u_usb_10g_device/u_phy/u_gt/u_gtx
foreach {clk pin} {tx_pma TXOUTCLK rx_pma RXOUTCLK} {
    if {[get_property PERIOD [get_clocks $clk]] != 4.0} {error "Unexpected input period on $clk"}
    create_clock -name $clk -period 8.000 [get_pins $gt/$pin]
}
set_clock_groups -asynchronous \
    -group [get_clocks -include_generated_clocks clk200_p] \
    -group [get_clocks ref125_p] \
    -group [get_clocks -include_generated_clocks tx_pma] \
    -group [get_clocks -include_generated_clocks rx_pma]
foreach {clk period} {tx_pma 8 rx_pma 8 fast 8 fast_1 8 slow 16 slow_1 16 clk125_unbuf_w 8} {
    if {[get_property PERIOD [get_clocks $clk]] != $period} {error "Check generated clock $clk"}
}
report_timing_summary -delay_type min_max -max_paths 3 -file ${prefix}_timing.rpt
report_methodology -file ${prefix}_methodology.rpt
report_cdc -details -file ${prefix}_cdc.rpt
check_timing -verbose -file ${prefix}_checks.rpt
report_route_status -file ${prefix}_route.rpt
puts "GEN1_ANALYSIS_COMPLETE"
close_design
