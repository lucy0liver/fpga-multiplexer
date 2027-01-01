# SW0 supplies input a
set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports {a}]

# SW1 supplies input b
set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports {b}]

# SW2 selects which input reaches the output
set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports {sel}]

# LD0 displays output y
set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports {y}]

# Board configuration voltage
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]