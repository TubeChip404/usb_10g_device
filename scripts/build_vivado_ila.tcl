################################################################################
# Debug Vivado project-mode build with ILA + VIO for ALINX AX7325 (10 Gbps).
# Target: xc7k325tffg900-2
################################################################################
set script_dir [file dirname [file normalize [info script]]]
set root       [file normalize [file join $script_dir ".."]]
set out_dir    [file join $root "sim" "vivado_ila_xc7k"]
set proj_dir   [file join $out_dir "project"]
set part       "xc7k325tffg900-2"
set top_module "usb_10g_device_xc7k"
set proj_name  "usb_10g_device_xc7k_ila"

set_param general.maxThreads 8
file mkdir $out_dir
file mkdir $proj_dir
cd $out_dir

create_project -force $proj_name $proj_dir -part $part
set_property target_language Verilog [current_project]

set ip_dir [file join $proj_dir "ip"]
file mkdir $ip_dir

create_ip -name ila -vendor xilinx.com -library ip -version 6.2 \
    -module_name ila_sys -dir $ip_dir
set_property -dict [list \
    CONFIG.C_NUM_OF_PROBES {3} \
    CONFIG.C_PROBE0_WIDTH {5} \
    CONFIG.C_PROBE1_WIDTH {64} \
    CONFIG.C_PROBE2_WIDTH {64} \
    CONFIG.C_DATA_DEPTH {8192} \
    CONFIG.C_EN_STRG_QUAL {false} \
    CONFIG.C_ADV_TRIGGER {false} \
    CONFIG.C_TRIGIN_EN {false} \
    CONFIG.C_TRIGOUT_EN {false} \
    CONFIG.C_INPUT_PIPE_STAGES {0} \
] [get_ips ila_sys]
generate_target all [get_ips ila_sys]

create_ip -name ila -vendor xilinx.com -library ip -version 6.2 \
    -module_name ila_rx -dir $ip_dir
set_property -dict [list \
    CONFIG.C_NUM_OF_PROBES {3} \
    CONFIG.C_PROBE0_WIDTH {20} \
    CONFIG.C_PROBE1_WIDTH {17} \
    CONFIG.C_PROBE2_WIDTH {36} \
    CONFIG.C_DATA_DEPTH {8192} \
    CONFIG.C_EN_STRG_QUAL {false} \
    CONFIG.C_ADV_TRIGGER {false} \
    CONFIG.C_TRIGIN_EN {false} \
    CONFIG.C_TRIGOUT_EN {false} \
    CONFIG.C_INPUT_PIPE_STAGES {1} \
] [get_ips ila_rx]
generate_target all [get_ips ila_rx]

create_ip -name vio -vendor xilinx.com -library ip -version 3.0 \
    -module_name vio_ctrl -dir $ip_dir
set_property -dict [list \
    CONFIG.C_NUM_PROBE_IN {1} \
    CONFIG.C_NUM_PROBE_OUT {1} \
    CONFIG.C_PROBE_IN0_WIDTH {32} \
    CONFIG.C_PROBE_OUT0_WIDTH {32} \
    CONFIG.C_PROBE_OUT0_INIT_VAL {0x00000000} \
] [get_ips vio_ctrl]
generate_target all [get_ips vio_ctrl]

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
    [file join $root "rtl" "common" "usb3_ila_debug.sv"] \
    [file join $root "rtl" "common" "usb_10g_device.sv"] \
    [file join $root "rtl" "phy" "xc7k" "usb_10g_device_xc7k.sv"] \
]
add_files -norecurse $rtl_files
add_files -fileset constrs_1 -norecurse [file join $root "constraints" "xc7k" "top_ax7325.xdc"]
add_files -fileset constrs_1 -norecurse [file join $root "constraints" "xc7k" "usb_10g_device_int.xdc"]

set_property top $top_module [current_fileset]
update_compile_order -fileset sources_1
set_property strategy Performance_ExplorePostRoutePhysOpt [get_runs impl_1]

launch_runs synth_1 -jobs 8
wait_on_run synth_1
launch_runs impl_1 -to_step write_bitstream -jobs 8
wait_on_run impl_1

open_run impl_1
report_utilization -hierarchical -file [file join $out_dir "impl_utilization.rpt"]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $out_dir "impl_timing_summary.rpt"]
report_drc -file [file join $out_dir "impl_drc.rpt"]
source [file join $script_dir check_gt80.tcl]
write_debug_probes -force [file join $out_dir "${proj_name}.ltx"]
close_design

file copy -force [file join $proj_dir "${proj_name}.runs" "impl_1" "${top_module}.bit"] [file join $out_dir "${proj_name}.bit"]
puts "VIVADO_ILA_BUILD_ALL_DONE"
