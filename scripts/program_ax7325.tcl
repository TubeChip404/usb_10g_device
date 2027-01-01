# Load only the selected image into volatile FPGA configuration RAM (not flash).
set root [file dirname [file dirname [file normalize [info script]]]]
if {$argc == 0} {
    set bit [file join $root sim vivado_xc7k usb_10g_device_xc7k.bit]
} elseif {$argc == 1 && [lindex $argv 0] eq "stream"} {
    set bit [file join $root sim stream_xc7k usb_10g_device_xc7k_stream.bit]
} elseif {$argc == 1 && [lindex $argv 0] eq "stream128"} {
    set bit [file join $root sim stream_xc7k usb_10g_device_xc7k_stream128.bit]
} else {
    error "Expected no arguments (loopback), stream (new build) or stream128 (legacy image)"
}
if {![file isfile $bit]} {error "Missing bitstream: $bit"}
open_hw_manager
connect_hw_server
source [file join $root scripts ax7325_target.tcl]
set target [ax7325_target]
current_hw_target $target
open_hw_target
set dev [get_hw_devices -of_objects $target -filter {PART == xc7k325t}]
if {[llength $dev] != 1} {error "Expected one XC7K325T"}
puts "TARGET [get_property NAME $target] DEVICE $dev PART [get_property PART $dev] IMAGE $bit"
current_hw_device $dev
set_property PROGRAM.FILE $bit $dev
program_hw_devices $dev
close_hw_target
disconnect_hw_server
close_hw_manager
puts "PROGRAMMED $bit"
