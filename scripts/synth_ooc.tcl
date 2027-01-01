################################################################################
# Out-of-context synthesis check for USB 3.2 Gen 2x1 (10 Gbps) on AX7325.
# Target: xc7k325tffg900-2
################################################################################
set script_dir [file dirname [file normalize [info script]]]
set root       [file normalize [file join $script_dir ".."]]
set part       "xc7k325tffg900-2"
set top_module "usb_10g_device_xc7k"
set_param general.maxThreads 8
set out_dir    [file join $root "sim" "ooc"]

file mkdir $out_dir
cd $out_dir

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

read_verilog -sv $rtl_files
synth_design -top $top_module -part $part -mode out_of_context
report_utilization -file [file join $out_dir "${top_module}_util.rpt"]
report_timing_summary -file [file join $out_dir "${top_module}_timing.rpt"]
puts "OOC_SYNTH_ALL_DONE"
