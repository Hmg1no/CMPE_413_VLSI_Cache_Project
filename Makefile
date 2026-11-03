SCRIPT := ../launch_cadence_xrun.sh
VIVADO := /umbc/software/scripts/launch_xilinx_vivado.sh
TOP_CHIP := chip_test
TOP_CACHE := cache_test
TOP_FSM := tb_cache_FSM
TOP_CELL := cache_cell_tb
TOP_BLOCK := cache_block_tb

CMD_SIM := sim.run
# Gates and storage primitives
PRIMS := inv.vhd and_2.vhd and_3.vhd or_2.vhd or_3.vhd nor_2.vhd \
         xor_2.vhd xnor_2.vhd dff.vhd Dlatch.vhd tx.vhd mux_2_1.vhd

# Cache array
ARRAY := cache_cell.vhd cache_byte.vhd cache_tag.vhd decoder_2_4.vhd \
         cache_block.vhd cache_array.vhd

# Datapath, controller and top level
CHIP  := mux2_8bit.vhd reg.vhd add_reg.vhd data_reg.vhd mem_addr_latch.vhd \
         cpu_data_latch.vhd hit_miss.vhd counter_4.vhd cache_FSM.vhd chip.vhd

FILES := $(PRIMS) $(ARRAY) $(CHIP)

ACCESS := +rwc

chip:
	$(SCRIPT) -top $(TOP_CHIP) $(FILES) $(TOP_CHIP).vhd -input $(CMD_SIM) -access $(ACCESS)
cache:
	$(SCRIPT) -top $(TOP_CACHE) $(PRIMS) $(ARRAY) $(TOP_CACHE).vhd -input $(CMD_SIM) -access $(ACCESS)
fsm:
	$(SCRIPT) -top $(TOP_FSM) $(FILES) $(TOP_FSM).vhd -input $(CMD_SIM) -access $(ACCESS)
cell:
	$(SCRIPT) -top $(TOP_CELL) $(PRIMS) cache_cell.vhd $(TOP_CELL).vhd -input $(CMD_SIM) -access $(ACCESS)
block:
	$(SCRIPT) -top $(TOP_BLOCK) $(PRIMS) cache_cell.vhd cache_byte.vhd cache_tag.vhd cache_block.vhd $(TOP_BLOCK).vhd -input $(CMD_SIM) -access $(ACCESS)
cache_gui:
	$(VIVADO) -source vivado_sim.tcl -mode batch &
cell_gui:
	$(VIVADO) -source vivado_cell_sim.tcl -mode batch &
block_gui:
	$(VIVADO) -source vivado_block_sim.tcl -mode batch &
array_gui:
	$(VIVADO) -source vivado_array_sim.tcl -mode batch &
fsm_test:
	$(SCRIPT) -top $(TOP_FSM) $(PRIMS) cache_FSM.vhd $(TOP_FSM).vhd -input $(CMD_SIM) -access $(ACCESS)
fsm_gui:
	$(VIVADO) -source vivado_fsm_sim.tcl -mode batch &
clean:
	rm -rf xcelium.d xrun.key *.log waves.shm .simvision xrun.history *.jou *.pb *.exe *.o *.vcd


