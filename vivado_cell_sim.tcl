# Simulate cache_cell_tb.vhd with Vivado's xsim and open the waveforms.
# Run from the Vivado Tcl console:  source vivado_cell_sim.tcl
# or from a shell with Vivado set up:  vivado -mode batch -source vivado_cell_sim.tcl

# Work in this script's folder so it can be sourced from anywhere
cd [file dirname [file normalize [info script]]]

# Same design files as the Makefile cell target, lowest level first
set prims {inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd
           xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd}
set array {cache_cell.vhd}
set tb    cache_cell_tb.vhd

# The testbench's 3 input patterns take 30 ns, then its process starts over
set run_time 30ns

# Waveform setup xsim runs when it opens
set f [open xsim_cell_waves.tcl w]
puts $f "add_wave_divider {Clock}
add_wave -radix unsigned /cache_cell_tb/clk_count
add_wave /cache_cell_tb/clock
add_wave_divider {Cell Inputs}
add_wave /cache_cell_tb/en
add_wave /cache_cell_tb/rd_wrn
add_wave /cache_cell_tb/wr_data
add_wave_divider {Cell Output}
add_wave /cache_cell_tb/rd_data
add_wave_divider {Cell Internals}
catch {add_wave \[get_objects -filter {TYPE == internal_signal} /cache_cell_tb/c1/*\]}
run $run_time"
close $f

exec xvhdl {*}$prims {*}$array $tb >@stdout 2>@stderr
exec xelab cache_cell_tb -debug typical -s cache_cell_sim >@stdout 2>@stderr
exec xsim cache_cell_sim -gui -tclbatch xsim_cell_waves.tcl >@stdout 2>@stderr
