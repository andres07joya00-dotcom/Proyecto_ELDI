# Run from a Vivado shell:
# vivado -mode batch -source scripts/build.tcl -tclargs basys3|nexys4ddr
if {$argc != 1} {
    error "Usage: vivado -mode batch -source scripts/build.tcl -tclargs basys3|nexys4ddr"
}
set board [lindex $argv 0]
switch -- $board {
    basys3 { set part xc7a35tcpg236-1 }
    nexys4ddr { set part xc7a100tcsg324-1 }
    default { error "Unknown board: $board" }
}
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root build fpga $board]
file mkdir $out
create_project -in_memory -part $part
read_verilog [lsort [glob [file join $root rtl *.v]]]
read_xdc [file join $root constraints ${board}.xdc]
synth_design -top main -part $part
opt_design
place_design
phys_opt_design
route_design
report_utilization -file [file join $out utilization.rpt]
report_drc -file [file join $out drc.rpt]
report_timing_summary -file [file join $out timing.rpt]
write_checkpoint -force [file join $out main_routed.dcp]
set paths [get_timing_paths -quiet -max_paths 1]
if {[llength $paths] == 0} {
    error "No setup timing path found; inspect timing.rpt before generating a bitstream."
}
if {[get_property SLACK [lindex $paths 0]] < 0} {
    error "Setup timing violation; inspect timing.rpt."
}
write_bitstream -force [file join $out main.bit]
puts "Bitstream and reports: $out"
