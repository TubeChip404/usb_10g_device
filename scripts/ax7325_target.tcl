# Use an explicit cable serial, never default to the first connected board.
proc ax7325_target {} {
    if {![info exists ::env(AX7325_JTAG_SERIAL)] || ![regexp {^[A-Za-z0-9_-]+$} $::env(AX7325_JTAG_SERIAL)]} {
        error "Set AX7325_JTAG_SERIAL to the cable serial shown in Hardware Manager"
    }
    set matches {}
    foreach t [get_hw_targets] {
        if {[file tail [get_property NAME $t]] eq $::env(AX7325_JTAG_SERIAL)} {lappend matches $t}
    }
    if {[llength $matches] != 1} {error "Expected exactly one matching AX7325 cable"}
    return [lindex $matches 0]
}
