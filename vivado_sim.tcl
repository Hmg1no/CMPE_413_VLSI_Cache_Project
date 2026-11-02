# Simulate chip_test_stdout.vhd with Vivado's xsim and open the waveforms.
# Run from the Vivado Tcl console:  source vivado_sim.tcl
# or from a shell with Vivado set up:  vivado -mode batch -source vivado_sim.tcl

# Work in this script's folder so it can be sourced from anywhere
cd [file dirname [file normalize [info script]]]

# Same design files as the Makefile, lowest level first
set prims {inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd
           xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd}
set array {cache_cell.vhd cache_byte.vhd cache_tag.vhd decoder_2_4.vhd
           cache_block.vhd cache_array.vhd}
set chip  {mux2_8bit.vhd reg.vhd add_reg.vhd data_reg.vhd mem_addr_latch.vhd
           cpu_data_latch.vhd hit_miss.vhd counter_4.vhd cache_FSM.vhd chip.vhd}
# Its entity is also named chip_test, so chip_test.vhd is left out
set tb    chip_test_stdout.vhd

# The testbench's 35 input patterns take 350 ns, then its process starts over
set run_time 360ns

# Waveform setup xsim runs when it opens, laid out like the project waveforms
set f [open xsim_waves.tcl w]
puts $f "add_wave_divider {Clock and Reset}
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
catch {add_wave -radix hex \[get_objects -filter {TYPE == internal_signal} /chip_test/c1/*\]}
run $run_time"
close $f

exec xvhdl {*}$prims {*}$array {*}$chip $tb >@stdout 2>@stderr
exec xelab chip_test -debug typical -s chip_sim >@stdout 2>@stderr
exec xsim chip_sim -gui -tclbatch xsim_waves.tcl >@stdout 2>@stderr
