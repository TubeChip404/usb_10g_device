# Run with the routed design open. Check the physical endpoints, not just XDC names.
report_clocks -file [file join $out_dir impl_clocks.rpt]
set gt [get_cells -hier -filter {REF_NAME == GTXE2_CHANNEL}]
if {[llength $gt] != 1} {error "Expected one GTX channel"}
foreach dir {TX RX} {
    set width [get_property ${dir}_DATA_WIDTH $gt]
    if {$width != 80} {error "$dir width is $width, not 80"}
    foreach {suffix expect} {USRCLK 4.0 USRCLK2 8.0} {
        set c [get_clocks -of_objects [get_pins ${gt}/${dir}${suffix}]]
        if {[llength $c] != 1 || abs([get_property PERIOD $c] - $expect) > 0.001} {
            error "Wrong GT clock at $dir$suffix: $c"
        }
        puts "GT80 $dir$suffix clock=$c period=[get_property PERIOD $c] ns"
    }
}
set audit [open [file join $out_dir fabric_clock_audit.txt] w]
set bad 0
foreach c [get_clocks] {
    set period [get_property PERIOD $c]
    set cells [all_registers -clock $c -cells]
    set user_cells [filter $cells {REF_NAME !~ GTXE2* && REF_NAME !~ MMCME2* && REF_NAME !~ PLLE2*}]
    set n [llength $user_cells]
    puts $audit "$c period=$period ns fabric_sequential_cells=$n"
    if {$period < 7.999 && $n > 0} {
        puts $audit "Unexpected fast endpoints: [lrange $user_cells 0 9]"
        incr bad $n
    }
}
close $audit
if {$bad} {error "Found $bad fabric sequential cells above 125 MHz"}
foreach type {max min} {
    set path [get_timing_paths -delay_type $type -max_paths 1]
    set slack [get_property SLACK $path]
    puts "GT80 $type slack=$slack ns"
    if {$slack < 0} {error "Negative $type slack, not publishing this bitstream"}
}
