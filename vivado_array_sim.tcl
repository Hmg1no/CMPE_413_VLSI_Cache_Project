# Simulate cache_test.vhd with Vivado's xsim and open the waveforms.
# Run from the Vivado Tcl console:  source vivado_array_sim.tcl
# or from a shell with Vivado set up:  vivado -mode batch -source vivado_array_sim.tcl

# Work in this script's folder so it can be sourced from anywhere
cd [file dirname [file normalize [info script]]]

# Same design files as the Makefile block target, lowest level first
set prims {inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd
           xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd}
set array {cache_cell.vhd cache_byte.vhd cache_tag.vhd cache_block.vhd cache_test.vhd}
set tb    cache_test.vhd

# The testbench's 22 input patterns take 220 ns, then it stops
set run_time 230ns

# Waveform setup xsim runs when it opens
set f [open xsim_array_waves.tcl w]
puts $f "add_wave_divider {Clock and Reset}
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
catch {add_wave \[get_objects -filter {TYPE == internal_signal} /cache_test/c1/*\]}
run $run_time"
close $f

exec xvhdl {*}$prims {*}$array $tb >@stdout 2>@stderr
exec xelab cache_test -debug typical -s cache_test_sim >@stdout 2>@stderr
exec xsim cache_test_sim -gui -tclbatch xsim_array_waves.tcl >@stdout 2>@stderr
