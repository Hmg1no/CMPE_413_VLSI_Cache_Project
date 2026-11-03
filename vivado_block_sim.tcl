# Simulate cache_block_tb.vhd with Vivado's xsim and open the waveforms.
# Run from the Vivado Tcl console:  source vivado_block_sim.tcl
# or from a shell with Vivado set up:  vivado -mode batch -source vivado_block_sim.tcl

# Work in this script's folder so it can be sourced from anywhere
cd [file dirname [file normalize [info script]]]

# Same design files as the Makefile block target, lowest level first
set prims {inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd
           xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd}
set array {cache_cell.vhd cache_byte.vhd cache_tag.vhd cache_block.vhd}
set tb    cache_block_tb.vhd

# The testbench's 22 input patterns take 220 ns, then it stops
set run_time 230ns

# Waveform setup xsim runs when it opens
set f [open xsim_block_waves.tcl w]
puts $f "add_wave_divider {Clock and Reset}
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
catch {add_wave \[get_objects -filter {TYPE == internal_signal} /cache_block_tb/c1/*\]}
run $run_time"
close $f

exec xvhdl {*}$prims {*}$array $tb >@stdout 2>@stderr
exec xelab cache_block_tb -debug typical -s cache_block_sim >@stdout 2>@stderr
exec xsim cache_block_sim -gui -tclbatch xsim_block_waves.tcl >@stdout 2>@stderr
