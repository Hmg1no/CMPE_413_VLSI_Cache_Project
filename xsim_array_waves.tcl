add_wave_divider {Clock and Reset}
add_wave -radix unsigned /cache_test/clk_count
add_wave /cache_test/clock
add_wave /cache_test/rst
add_wave_divider {Select}
add_wave -radix hex /cache_test/blk_sel
add_wave -radix hex /cache_test/byte_sel
add_wave_divider {Data}
add_wave /cache_test/data_rd_wrn
add_wave -radix hex /cache_test/wr_data
add_wave -radix hex /cache_test/r_data
add_wave_divider {Tag}
add_wave /cache_test/tag_rd_wrn
add_wave -radix hex /cache_test/tag_in
add_wave -radix hex /cache_test/tag_out
add_wave_divider {Valid}
add_wave /cache_test/valid_rd_wrn
add_wave /cache_test/valid_in
add_wave /cache_test/valid_out
add_wave_divider {Block Internals}
catch {add_wave [get_objects -filter {TYPE == internal_signal} /cache_test/c1/*]}
run 230ns
