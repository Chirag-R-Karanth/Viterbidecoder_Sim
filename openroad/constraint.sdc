create_clock -name core_clk -period 10.0 [get_ports clk]
set_input_delay -clock core_clk 1.0 [get_ports {rst start pair_valid rx_pair*}]
set_output_delay -clock core_clk 1.0 [all_outputs]
