add_wave_divider {Clock and Reset}
add_wave -radix unsigned /cache_block_tb/clk_count
add_wave /cache_block_tb/clock
add_wave /cache_block_tb/rst
add_wave_divider {Select}
add_wave /cache_block_tb/blk_sel
add_wave -radix bin /cache_block_tb/byte_sel
add_wave_divider {Data}
add_wave /cache_block_tb/data_rd_wrn
add_wave -radix hex /cache_block_tb/wr_data
add_wave -radix hex /cache_block_tb/r_data
add_wave_divider {Tag}
add_wave /cache_block_tb/tag_rd_wrn
add_wave -radix bin /cache_block_tb/tag_in
add_wave -radix bin /cache_block_tb/tag_out
add_wave_divider {Valid}
add_wave /cache_block_tb/valid_rd_wrn
add_wave /cache_block_tb/valid_in
add_wave /cache_block_tb/valid_out
add_wave_divider {Block Internals}
catch {add_wave [get_objects -filter {TYPE == internal_signal} /cache_block_tb/c1/*]}
run 230ns
