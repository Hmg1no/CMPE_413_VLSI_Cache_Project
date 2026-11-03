# CMPE 413 cache project: build and simulate with GHDL, view waveforms with GTKWave
#
#   make                      run every testbench
#   make cache_test           run one testbench (cache_test, chip_test, tb_cache_FSM)
#   make wave TB=chip_test    run a testbench and open its waveform in GTKWave
#   make clean                delete the work library, executables and waveforms
#
# Each testbench writes <name>.vcd in this folder. Run make from this folder,
# since the testbenches open ./cache_in.txt and ./chip_in.txt.

SCRIPT := ./launch_cadence_xrun.sh

TOP_CHIP := chip_test
TOP_CACHE := cache_test
TOP_FSM := tb_cache_FSM

CMD_SIM := sim.run
# Gates and storage primitives
PRIMS := inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd \
         xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd

# Cache array
ARRAY := cache_cell.vhd cache_byte.vhd cache_tag.vhd decoder_2_4.vhd \
         cache_block.vhd cache_array.vhd

# Datapath, controller and top level
CHIP  := mux2_8bit.vhd reg.vhd add_reg.vhd data_reg.vhd mem_addr_latch.vhd \
         cpu_data_latch.vhd hit_miss.vhd cache_FSM.vhd chip.vhd

FILES := $(PRIMS) $(ARRAY) $(CHIP)

ACCESS := +rwc

chip:
	$(SCRIPT) -top $(TOP_CHIP) $(FILES) $(TOP_CHIP).vhd -input $(CMD_SIM) -access $(ACCESS)
cache:
	$(SCRIPT) -top $(TOP_CACHE) $(PRIMS) $(ARRAY) $(TOP_CACHE).vhd -input $(CMD_SIM) -access $(ACCESS)
fsm:
	$(SCRIPT) -top $(TOP_FSM) $(FILES) $(TOP_FSM).vhd -input $(CMD_SIM) -access $(ACCESS)
clean:
	rm -rf xcelium.d xrun.key xrun.log waves.shm .simvision xrun.history


