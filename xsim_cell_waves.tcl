add_wave_divider {Clock}
add_wave -radix unsigned /cache_cell_tb/clk_count
add_wave /cache_cell_tb/clock
add_wave_divider {Cell Inputs}
add_wave /cache_cell_tb/en
add_wave /cache_cell_tb/rd_wrn
add_wave /cache_cell_tb/wr_data
add_wave_divider {Cell Output}
add_wave /cache_cell_tb/rd_data
add_wave_divider {Cell Internals}
catch {add_wave [get_objects -filter {TYPE == internal_signal} /cache_cell_tb/c1/*]}
run 30ns
