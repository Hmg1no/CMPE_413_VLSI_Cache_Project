# Simulate tb_cache_FSM.vhd with Vivado's xsim and open the waveforms.
# Run from the Vivado Tcl console:  source vivado_fsm_sim.tcl


# Work in this script's folder so it can be sourced from anywhere
cd [file dirname [file normalize [info script]]]

# Design files: primitive gates, FSM controller, and testbench
set prims {inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd}
set fsm   {cache_FSM.vhd tb_cache_FSM.vhd}
set tb    tb_cache_FSM.vhd

# The testbench runs ~28 clock cycles (10 ns period = 280 ns total)
set run_time 700ns

# Waveform setup xsim runs when it opens
set f [open xsim_fsm_waves.tcl w]
puts $f "add_wave_divider {Clock and Reset}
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
catch {add_wave \[get_objects -filter {TYPE == internal_signal} /tb_cache_FSM/cf1/*\]}
run $run_time"
close $f

exec xvhdl {*}$prims {*}$fsm >@stdout 2>@stderr
exec xelab tb_cache_FSM -debug all -s fsm_sim >@stdout 2>@stderr
exec xsim fsm_sim -gui -tclbatch xsim_fsm_waves.tcl >@stdout 2>@stderr
