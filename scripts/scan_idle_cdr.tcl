# Experimental: attach to the matching ILA image. DRP writes can break the link.
# Each trial changes at most one CDR word. Preserve AC[15:8].
# No override: on a retrain the RX init FSM restores the compiled settings.
set root [file dirname [file dirname [file normalize [info script]]]]
set dir [file join $root sim vivado_ila_xc7k]
set duration [lindex $argv 0]
if {![string is integer -strict $duration] || $duration < 1 || [llength $argv]<2} {error "expected seconds and trial names"}
set trials [lrange $argv 1 end]
set options [dict create baseline {0 0} b1040 {169 4160} b1010 {169 4112} a0020 {168 32} a0008 {168 8} e0b {172 11} d8800 {171 34816} d8c00 {171 35840} b2020 {169 8224}]
foreach name $trials {if {![dict exists $options $name]} {error "Unknown trial $name"}}
open_hw_manager
connect_hw_server
source [file join $root scripts ax7325_target.tcl]
set target [ax7325_target]
current_hw_target $target
open_hw_target
set dev [get_hw_devices xc7k325t*]
if {[llength $dev]!=1} {error "Expected one XC7K325T"}
current_hw_device $dev
set_property PROBES.FILE $dir/usb_10g_device_xc7k_ila.ltx $dev
set_property FULL_PROBES.FILE $dir/usb_10g_device_xc7k_ila.ltx $dev
refresh_hw_device $dev
set vio [get_hw_vios -of_objects $dev]
set ctl [get_hw_probes -of_objects $vio -filter {NAME =~ *dbg_ctrl*}]
set stat [get_hw_probes -of_objects $vio -filter {NAME =~ *monitor_stat*}]
if {[llength $stat]!=1 || [llength $ctl]!=1} {error "Missing diagnostic VIO"}
proc setctl {v} {
    global ctl
    set_property OUTPUT_VALUE [format %08X $v] $ctl
    commit_hw_vio $ctl
}
proc getstat {} {
    global vio stat
    refresh_hw_vio $vio
    return [expr {[scan [get_property INPUT_VALUE $stat] %x] & 0xffffffff}]
}
proc page {i} {setctl [expr {$i<<28}]; return [getstat]}
proc drp {addr {word -1}} {
    if {$word>=0 && $addr ni {168 169 171 172}} {error "write outside CDR words"}
    set base [expr {($addr<<7) | ($word<0 ? 0 : (64|($word<<16)))}]
    setctl $base
    set old [getstat]
    if {$word>=0 && ($old>>24)!=0xe6} {error "Not in Gen 2 U0; write refused"}
    setctl [expr {$base | 32}]; setctl $base
    set new [getstat]
    if {((($new>>16)-($old>>16))&255)!=1} {error "DRP did not complete at $addr"}
    return [expr {$new&65535}]
}
proc words {} {
    set w {}
    foreach a {168 169 170 171 172 136 41} {lappend w [format %04x [drp $a]]}
    setctl 0
    return $w
}
proc ready {} {
    for {set i 0} {$i<80} {incr i} {
        if {([page 0]>>24)==0xe6 && ([page 5]&32)} {setctl 0;return 1}
        after 100
    }
    setctl 0;return 0
}
proc restore {} {
    global original
    setctl 0
    if {![ready]} {error "auto-retrain did not restore U0"}
    foreach a {168 169 171 172} {
        set w [scan [lindex $original [expr {$a-168}]] %x]
        if {[drp $a]!=$w} {drp $a $w; after 500}
    }
    if {![ready] || [words] ne $original} {error "baseline readback mismatch"}
    setctl 0
}
if {[scan [get_property OUTPUT_VALUE $ctl] %x]!=0} {error "active VIO controls; abort"}
if {![ready]} {error "not configured in Gen2 U0"}
set original [words]
puts "CDR initial A8..AC DIV EQ: $original"
if {[lrange $original 0 3] ne {0010 1020 8bff 8000} || ([scan [lindex $original 4] %x]&255)!=3 || ([scan [lindex $original 5] %x]&7)!=0 || [lindex $original 6] ne "0954"} {error "unexpected baseline; no writes"}
set rc [catch {
    foreach name $trials {
        restore
        lassign [dict get $options $name] a w
        set expected $original
        if {$a==172} {set w [expr {([drp 172]&0xff00)|$w}]}
        if {$a} {lset expected [expr {$a-168}] [format %04x $w]; drp $a $w; setctl 0}
        after 1000
        if {![ready] || [words] ne $expected} {puts "CDR $name REJECT unstable or overwritten during settling";continue}
        page 15; setctl 0
        set t [clock milliseconds]; set why complete
        puts "CDR START $name [clock format [clock seconds] -format %T] $expected"
        while {[clock milliseconds]-$t < $duration*1000} {
            after 500
            set c [page 1]; set live [page 0]
            if {($c>>8)!=0 || ($live>>24)!=0xe6 || !([page 5]&32)} {set why reset_or_not_U0;break}
            if {($c&255)>=60} {set why excessive_recovery;break}
        }
        set secs [expr {([clock milliseconds]-$t)/1000.0}]
        set c [page 1]; set causes [page 2]; set f [page 5]; set phy [page 8]; setctl 0
        if {![ready] || [words] ne $expected} {set why changed_or_retrained}
        puts [format {CDR RESULT %s %.2fs %s cfg=%d u3=%d resets=%d rec=%d local=%d ts1=%d other=%d loss=%d flags=%08x buf=%d} $name $secs $why [expr {$c>>24}] [expr {($c>>16)&255}] [expr {($c>>8)&255}] [expr {$c&255}] [expr {$causes>>24}] [expr {($causes>>16)&255}] [expr {($causes>>8)&255}] [expr {$causes&255}] $f [expr {($phy>>28)&7}]]
    }
} msg]
if {[catch {restore} recovery]} {
    puts "CDR restore failed: $recovery; reloading matching diagnostic image"
    setctl 0
    set_property PROGRAM.FILE $dir/usb_10g_device_xc7k_ila.bit $dev
    program_hw_devices $dev
    error "reloaded diagnostic image after failed restore; verify manually"
}
puts "CDR RESTORED [words]"
close_hw_target
disconnect_hw_server
close_hw_manager
if {$rc} {error $msg}
