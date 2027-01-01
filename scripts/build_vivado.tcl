################################################################################
# Full Vivado project-mode build for USB 3.2 Gen 2x1 (10 Gbps) on ALINX AX7325.
# Target: xc7k325tffg900-2 (SFP1 GTX Quad 117 Ch0)
################################################################################
set script_dir [file dirname [file normalize [info script]]]
set root       [file normalize [file join $script_dir ".."]]
if {$argc > 1 || ($argc == 1 && [lindex $argv 0] ne "stream")} {error "Optional argument: stream"}
set stream_bench [expr {$argc == 1}]
set out_dir [file join $root sim [expr {$stream_bench ? "stream_xc7k" : "vivado_xc7k"}]]
set proj_dir   [file join $out_dir "project"]
set part       "xc7k325tffg900-2"
set top_module "usb_10g_device_xc7k"
set proj_name  "usb_10g_device_xc7k"

set_param general.maxThreads 8
file mkdir $out_dir
file mkdir $proj_dir
cd $out_dir

create_project -force $proj_name $proj_dir -part $part
set_property target_language Verilog [current_project]

set rtl_files [list \
    [file join $root "rtl" "common" "usb3_pkg.sv"] \
    [file join $root "rtl" "common" "usb3_8b10b_pkg.sv"] \
    [file join $root "rtl" "common" "usb3_crc_pkg.sv"] \
    [file join $root "rtl" "common" "usb3_8b10b.sv"] \
    [file join $root "rtl" "common" "usb3_scrambler.sv"] \
    [file join $root "rtl" "common" "usb3_async_fifo.sv"] \
    [file join $root "rtl" "common" "usb3_training.sv"] \
    [file join $root "rtl" "common" "usb3_lfps.sv"] \
    [file join $root "rtl" "common" "usb3_ltssm.sv"] \
    [file join $root "rtl" "common" "usb3_idle_handshake.sv"] \
    [file join $root "rtl" "common" "usb3_word_aligner.sv"] \
    [file join $root "rtl" "common" "usb3_skp.sv"] \
    [file join $root "rtl" "common" "usb3_rx_idle_filter.sv"] \
    [file join $root "rtl" "gen2" "usb3_ssp_lfps.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_scrambler.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_dc_balance.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_tx_gearbox.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_block_aligner.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_datapath.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_framing.sv"] \
    [file join $root "rtl" "gen2" "usb3_gen2_pipe.sv"] \
    [file join $root "rtl" "phy" "xc7k" "usb3_gtx10g_init.sv"] \
    [file join $root "rtl" "phy" "xc7k" "usb3_gtx10g_serdes.sv"] \
    [file join $root "rtl" "common" "usb3_phy.sv"] \
    [file join $root "rtl" "common" "usb3_clockgen.v"] \
    [file join $root "rtl" "common" "usb3_reset_sync.v"] \
    [file join $root "rtl" "common" "usb3_bulk_loopback.v"] \
    [file join $root "rtl" "common" "usb3_bulk_stream.sv"] \
    [file join $root "rtl" "common" "usb3_dpp_fifo.sv"] \
    [file join $root "rtl" "common" "usb3_link.sv"] \
    [file join $root "rtl" "common" "usb3_ep0_rom.sv"] \
    [file join $root "rtl" "common" "usb3_ep0_handler.sv"] \
    [file join $root "rtl" "common" "usb3_device_core.sv"] \
    [file join $root "rtl" "common" "usb3_ila_stub.sv"] \
    [file join $root "rtl" "common" "usb_10g_device.sv"] \
    [file join $root "rtl" "phy" "xc7k" "usb_10g_device_xc7k.sv"] \
]
add_files -norecurse $rtl_files

add_files -fileset constrs_1 -norecurse [file join $root "constraints" "xc7k" "top_ax7325.xdc"]
add_files -fileset constrs_1 -norecurse [file join $root "constraints" "xc7k" "usb_10g_device_int.xdc"]

set_property top $top_module [current_fileset]
if {$stream_bench} {set_property generic {STREAM_BENCH=1} [current_fileset]}
update_compile_order -fileset sources_1

# Optimize the 125 MHz fabric and the paths to/from the 80-bit GT interface.
set_property strategy Performance_ExplorePostRoutePhysOpt [get_runs impl_1]

launch_runs synth_1 -jobs 8
wait_on_run synth_1
set synth_status [get_property STATUS [get_runs synth_1]]
puts "SYNTH_STATUS: $synth_status"
if {![string match "*Complete*" $synth_status]} {
    error "Synthesis did not complete: $synth_status"
}

open_run synth_1
report_utilization -hierarchical -file [file join $out_dir "synth_utilization.rpt"]
report_timing_summary -file [file join $out_dir "synth_timing_summary.rpt"]
report_clocks -file [file join $out_dir "synth_clocks.rpt"]
close_design

launch_runs impl_1 -to_step write_bitstream -jobs 8
wait_on_run impl_1
set impl_status [get_property STATUS [get_runs impl_1]]
puts "IMPL_STATUS: $impl_status"
if {![string match "*Complete*" $impl_status]} {
    error "Implementation did not complete: $impl_status"
}

open_run impl_1
report_utilization -hierarchical -file [file join $out_dir "impl_utilization.rpt"]
report_timing_summary -delay_type min_max -max_paths 10 \
    -file [file join $out_dir "impl_timing_summary.rpt"]
report_clock_utilization -file [file join $out_dir "impl_clock_utilization.rpt"]
report_drc -file [file join $out_dir "impl_drc.rpt"]
report_route_status -file [file join $out_dir "impl_route_status.rpt"]
report_io -file [file join $out_dir "impl_io.rpt"]
source [file join $script_dir check_gt80.tcl]
set image [expr {$stream_bench ? "${top_module}_stream.bit" : "${top_module}.bit"}]
file copy -force [file join [get_property DIRECTORY [get_runs impl_1]] "${top_module}.bit"] [file join $out_dir $image]
close_design

puts "VIVADO_BUILD_ALL_DONE"
