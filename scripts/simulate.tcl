set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root build]
create_project -force mux_sim $out -part xc7a35tcpg236-1
add_files [list [file join $root rtl mux2.v]]
add_files -fileset sim_1 [list [file join $root sim tb_mux2.v]]
set_property top mux2 [get_filesets sources_1]
set_property top tb_mux2 [get_filesets sim_1]
set_property xsim.simulate.runtime 100ns [get_filesets sim_1]
launch_simulation
close_sim
close_project
