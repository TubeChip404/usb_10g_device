# Vivado batch: -source scripts/watch_idle.tcl -tclargs 300 program
# "attach" leaves the FPGA running. "program" reloads it; "bulk" reloads
# it and invokes the WinUSB benchmark, interpreting the first argument as MB.
# "stream" is like "bulk", but triggers on overlapping payload rather than Recovery.
# "attach_bulk" runs the same host test after idle without resetting the board
# or clearing the cumulative counters. Match the loaded image and its probes.
set root [file dirname [file dirname [file normalize [info script]]]]
set dir [file join $root sim vivado_ila_xc7k]
set seconds [lindex $argv 0]
set action [lindex $argv 1]
set image [lindex $argv 2]
if {$image eq ""} {set image usb_10g_device_xc7k_ila}
if {$image ni {idle_debug usb_10g_device_xc7k_ila}} {error "unexpected debug image"}
if {![string is integer -strict $seconds] || $seconds < 1 || $action ni {attach program bulk stream attach_bulk}} {error "expected positive duration_s or MB and attach|program|bulk|stream|attach_bulk"}
set prefix [file join $dir [clock format [clock seconds] -format idle_%Y%m%d_%H%M%S]]
proc stamp {} {clock format [clock seconds] -format %T}
open_hw_manager
connect_hw_server
source [file join $root scripts ax7325_target.tcl]
set target [ax7325_target]
current_hw_target $target
open_hw_target
set dev [get_hw_devices xc7k325t*]
if {[llength $dev] != 1} {error "Expected one XC7K325T"}
current_hw_device $dev
set_property PROBES.FILE $dir/$image.ltx $dev
set_property FULL_PROBES.FILE $dir/$image.ltx $dev
if {$action ni {attach attach_bulk}} {
    set_property PROGRAM.FILE $dir/$image.bit $dev
    program_hw_devices $dev
}
refresh_hw_device $dev
set vio [get_hw_vios -of_objects $dev]
set ctl [get_hw_probes -of_objects $vio -filter {NAME =~ *dbg_ctrl*}]
set stat [get_hw_probes -of_objects $vio -filter {NAME =~ *monitor_stat* || NAME =~ *dbg_stat*}]
if {[llength $stat] != 1} {set stat [get_hw_probes -of_objects $vio -filter {DIRECTION == IN}]}
if {[llength $ctl] != 1 || [llength $stat] != 1} {error "unexpected VIO probes: [get_hw_probes -of_objects $vio]"}
proc page {p} {
    global ctl stat vio
    set_property OUTPUT_VALUE [format %X0000000 $p] $ctl
    commit_hw_vio $ctl
    refresh_hw_vio $vio
    return [expr {[scan [get_property INPUT_VALUE $stat] %x] & 0xffffffff}]
}
proc hist {lo hi} {
    set v [expr {([page $hi]<<32)|[page $lo]}]
    set states {}
    for {set i 11} {$i>=0} {incr i -1} {lappend states [expr {($v>>(5*$i))&31}]}
    return [join $states ,]
}
proc snapshot {} {
    set live [page 0]; set counts [page 1]; set causes [page 2]; set flags [page 5]
    set frozen [hist 3 4]; set latest [hist 6 7]; set phy [page 8]; page 0
    puts [format {WATCH %s live=%08x cfg/u3/reset/rec=%08x local/ts1/other/loss=%08x flags=%08x frozen=%s latest=%s phy=%08x} [stamp] $live $counts $causes $flags $frozen $latest $phy]
    flush stdout
    return $counts
}
set ila [get_hw_ilas -filter {CELL_NAME =~ *ila_sys*}]
set st [get_hw_probes -of_objects $ila -filter {NAME =~ *ltssm_state* || NAME =~ *dbg_stat_1}]
if {[llength $st] != 1} {error "LTSSM probe not identified: [get_hw_probes -of_objects $ila]"}
proc arm {compare} {
    global ila st
    set_property CONTROL.TRIGGER_POSITION 6144 $ila
    set_property TRIGGER_COMPARE_VALUE $compare $st
    run_hw_ila $ila
}
if {[scan [get_property OUTPUT_VALUE $ctl] %x] != 0} {error "VIO control active, refusing to overwrite"}
snapshot
if {$action in {bulk stream attach_bulk}} {
    set deadline [expr {[clock milliseconds] + 15000}]
    while {([page 0] >> 24) != 0xe6 || !([page 5] & 32)} {
        if {[clock milliseconds] >= $deadline} {page 0; error "not configured in Gen2 U0"}
        after 100
    }
    if {$action ne "attach_bulk"} {page 15}
    page 0
    set_property CONTROL.TRIGGER_POSITION 4096 $ila
    if {$action eq "stream"} {
        # Bits 63:62 indicate simultaneous full-width TX and RX. Match a
        # pseudo-random payload fragment to avoid the initial smoke transfers.
        set probe [get_hw_probes -of_objects $ila -filter {NAME =~ */dbg_top}]
        if {[llength $probe]!=1 || [get_property WIDTH $probe]!=49} {error "Expected dbg_top\[63:15\]"}
        set_property TRIGGER_COMPARE_VALUE "eq49'b111100001101000101[string repeat X 31]" $probe
    } else {
        set_property TRIGGER_COMPARE_VALUE eq5'h07 $st
    }
    run_hw_ila $ila
    # Avoid the private Python runtime shipped with Vivado on Windows.
    set py [lindex $argv 3]
    if {$py eq ""} {set py python}
    set failed [catch {exec $py -I [file join $root scripts host_winusb_bench.py] --size 1048576 --queue 8 --mb $seconds 2>@1} result]
    puts $result
    snapshot
    # The hw_server status may be stale after blocking on a long transfer.
    # Wait briefly for the current trigger, not a previous IDLE capture.
    if {$failed} {catch {wait_on_hw_ila -timeout 2 $ila}}
    if {[string match *FULL* [get_property STATUS.CORE_STATUS $ila]]} {
        set data [upload_hw_ila_data $ila]
        write_hw_ila_data -csv_file -force ${prefix}_${action}.csv $data
        puts "SAVED ${prefix}_${action}.csv"
    }
    close_hw_target
    disconnect_hw_server
    close_hw_manager
    if {$failed} {error "Bulk verification failed, see capture and counters"}
    return
}
arm eq5'h07
set start [clock milliseconds]
set end [expr {$start+1000*$seconds}]
set next $start
set saved 0
while {[clock milliseconds] < $end} {
    if {$saved < 2 && [string match *FULL* [get_property STATUS.CORE_STATUS $ila]]} {
        set data [upload_hw_ila_data $ila]
        write_hw_ila_data -csv_file -force ${prefix}_${saved}.csv $data
        puts "SAVED ${prefix}_${saved}.csv"
        incr saved
        snapshot
        if {$saved == 1} {arm eq5'h0A}
    }
    if {[clock milliseconds] >= $next} {snapshot; set next [expr {[clock milliseconds]+10000}]}
    after 400
}
snapshot
puts "WATCH_END [stamp] saved=$saved"
close_hw_target
disconnect_hw_server
close_hw_manager
