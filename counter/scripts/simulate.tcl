set root [file normalize [file join [file dirname [info script]] ..]]
create_project -force counter_sim [file join $root build] -part xc7a35tcpg236-1
add_files [list [file join $root rtl counter4.v]]
add_files -fileset sim_1 [list [file join $root sim tb_counter4.v]]
set_property top counter4 [get_filesets sources_1]
set_property top tb_counter4 [get_filesets sim_1]
set_property xsim.simulate.runtime 1000ns [get_filesets sim_1]
launch_simulation
close_sim
close_project
