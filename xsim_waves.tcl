add_wave_divider {Clock and Reset}
add_wave -radix unsigned /chip_test/clk_count
add_wave /chip_test/clock
add_wave /chip_test/reset
add_wave_divider {CPU Interface}
add_wave -radix hex /chip_test/cpu_add
add_wave -radix hex /chip_test/cpu_data
add_wave /chip_test/cpu_rd_wrn
add_wave /chip_test/start
add_wave /chip_test/busy
add_wave_divider {Memory Interface}
add_wave -radix hex /chip_test/mem_add
add_wave -radix hex /chip_test/mem_data
add_wave /chip_test/mem_en
add_wave_divider {Chip Internals}
catch {add_wave -radix hex [get_objects -filter {TYPE == internal_signal} /chip_test/c1/*]}
run 360ns
