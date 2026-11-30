# Portable Vivado batch simulation for the HDL Coder generated FIR filter.
# Usage (from the repository root):  vivado -mode batch -source scripts/run_sim.tcl
set root [file normalize [file join [file dirname [info script]] ..]]
create_project vivado_sim [file join $root build vivado_sim] -part xa7a100tcsg324-1I -force
add_files -fileset sim_1 -norecurse [list \
    [file join $root hdl Filter_pkg.sv] \
    [file join $root hdl nfp_add_double.sv] \
    [file join $root hdl nfp_mul_double.sv] \
    [file join $root hdl Filter.sv] \
    [file join $root sim Filter_tb.sv]]
set_property top Filter_tb [get_filesets sim_1]
launch_simulation
run all
close_sim
close_project