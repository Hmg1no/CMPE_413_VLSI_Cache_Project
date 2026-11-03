add_wave_divider {Clock and Reset}
add_wave -radix unsigned /tb_cache_FSM/clk_count
add_wave /tb_cache_FSM/clock
add_wave /tb_cache_FSM/reset
add_wave_divider {FSM Inputs}
add_wave /tb_cache_FSM/start
add_wave /tb_cache_FSM/rd_wr
add_wave /tb_cache_FSM/hit
add_wave /tb_cache_FSM/wait_6
add_wave_divider {FSM Control Outputs}
add_wave /tb_cache_FSM/busy
add_wave /tb_cache_FSM/in_latch
add_wave /tb_cache_FSM/out_latch
add_wave /tb_cache_FSM/out_en
add_wave /tb_cache_FSM/mem_en
add_wave /tb_cache_FSM/mux_sel
add_wave /tb_cache_FSM/wr_next
add_wave /tb_cache_FSM/cnt_en
add_wave_divider {FSM Internal States}
catch {add_wave [get_objects -filter {TYPE == internal_signal} /tb_cache_FSM/cf1/*]}
run 700ns
