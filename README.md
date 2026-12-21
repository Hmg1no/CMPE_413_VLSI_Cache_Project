# CMPE 413 VLSI Cache Chip Project

This project is a structural VLSI implementation of a 16-byte cache controller and memory array (`chip`) that interfaces a 6-bit-addressed CPU with main memory using a write-through, no-write-allocate policy on negative clock edges. The cache is organized as a direct-mapped array of 4 blocks (`cache_block`), each holding 4 bytes (8 bits per byte), a 2-bit tag, and a 1-bit valid bit, indexed by a 6-bit CPU address (`[5:4]` tag, `[3:2]` block, `[1:0]` byte offset). Functional verification is performed in VHDL using Cadence Xcelium (via `Makefile`) and Vivado `xsim` (`vivado_sim.tcl`), while physical design is implemented in Cadence Virtuoso on the `gpdk045` 45 nm PDK with Pegasus DRC/LVS, Quantus parasitic extraction, and Spectre post-layout simulation (`chip_sim`).

---

## 1. Architecture

### Block Diagram & Datapath
The top-level `chip` integrates four structural subsystems documented in `cache_block_diagram.pdf` and `Hierarchical_Block_Diagram.png`:
- **CPU & Memory Registers:** `add_reg` (6-bit address register), `data_reg` (8-bit write-data register), `cpu_data_latch` + 8× `tx` transmission gates (tri-state `cpu_data[7:0]` driver), and `mem_addr_latch` (drives `mem_add[5:0]` when `mem_en` is asserted).
- **Datapath & Hit Logic:** `mux2_8` (`mux2_8bit.vhd`) selects between CPU byte/data and `counter_4` refill byte/memory data; `hit_miss` compares `addr_q[5:4]` against `tag_out` and `valid_out`.
- **Cache Array (`cache_array`):** Two `decoder_2_4` decoders (block select and byte select) drive four `cache_block` instances (`blk0`–`blk3`).
- **Timing & Control:** `counter_4` (4-bit counter) times the memory read-miss wait (`wait_6`) and 4-byte refill sequence for `cache_FSM`.

### FSM Description
`cache_FSM` (`cache_FSM.vhd`, `Cache_FSM.drawio.PNG`) is a structural, negative-edge-triggered, one-hot Mealy/Moore controller with 11 states governing all read and write transactions:
- **Idle / Decode:** `IDLE` waits for `start`; `RD` evaluates `hit` on a CPU read; `WR` evaluates `hit` on a CPU write.
- **Read Hit (`RD_HIT`):** Asserts `out_latch` and `out_en` to drive `cpu_data[7:0]` (2-cycle read hit).
- **Read Miss (`RD_MISS` → `RD_WAIT` → `RD_FILL` ↔ `RD_GAP` → `RD_DONE` → `RD_HIT`):** Asserts `mem_en` and `cnt_en`, waits for `wait_6`, refills all 4 bytes of the target block from `mem_data[7:0]` (`mux_sel = 1`, `wr_next = 1` gated with `clk`), and returns via `RD_HIT` (19-cycle read miss).
- **Write Path (Write-Through, No-Write-Allocate):** `WR_HIT` updates the matching cache byte (`mux_sel = 0`, `wr_next = 1`) and writes through to memory (3-cycle write hit); `WR_MISS` writes directly to memory without updating the cache (`wr_next = 0`, 3-cycle write miss).

### Hierarchy
The design is constructed bottom-up from verified leaf primitives across 28 cells in 5 levels (`Layout_Tracker.txt`, Submission 2):
- **Level 0 · Leaf cells (11):** `inv`, `tx`, `and_2`, `and_3`, `or_2`, `or_3`, `nor_2`, `xor_2`, `xnor_2`, `dlatch`, `dff`
- **Level 1 · Small blocks (7):** `mux_2_1`, `decoder_2_4`, `cache_cell`, `hit_miss`, `cpu_data_latch`, `mem_addr_latch`, `counter_4`
- **Level 2 · Registers & storage rows (6):** `mux2_8`, `reg`, `add_reg`, `data_reg`, `cache_byte`, `cache_tag`
- **Level 3 · Cache structure & control (3):** `cache_block`, `cache_array`, `cache_fsm`
- **Level 4 · Top level (1):** `chip`

```text
chip
├── cache_array
│   ├── decoder_2_4 ── and_3, inv
│   └── cache_block
│       ├── cache_tag ── cache_cell
│       ├── cache_byte ── cache_cell
│       ├── cache_cell ── and_2, dlatch, inv, tx
│       └── and_2, or_2
├── cache_fsm ── and_2, and_3, dff, inv, or_2, or_3
├── counter_4 ── and_2, and_3, dff, inv, xor_2
├── hit_miss ── and_2, xnor_2
├── add_reg / data_reg ── inv, reg (reg ── and_2, dff, inv, mux_2_1)
├── mux2_8 ── mux_2_1 ── inv, tx
├── cpu_data_latch ── dlatch
├── mem_addr_latch ── inv, tx
├── decoder_2_4
└── and_2, inv, nor_2, mux_2_1, reg, tx
```

---

## 2. Repository Layout

VHDL simulation sources live under the top-level `cache/` directory, while all Virtuoso physical design libraries and verification outputs are organized beneath it:

```text
cache/                          # Top-level directory containing VHDL sources, testbenches, Makefile, vivado_sim.tcl, sim.run, and stimuli
├── cmpe_413_cache_project/     # Virtuoso gpdk045 library cell views (schematic, layout, physConfig, av_extracted)
├── drc/                        # Pegasus DRC run directories and reports per cell (e.g., drc/chip/chip.sum)
├── lvs/                        # Pegasus LVS run directories, SVDBs, and reports per cell (e.g., lvs/chip/svdb/chip.lvsfile)
└── Layout_Tracker.txt          # Physical layout, DRC, LVS status and ownership tracker (28/28 cells)
```

---

## 3. Simulate

Run VHDL simulations from `cache/` (containing `Makefile`, `sim.run`, `cache_in.txt`, and `chip_in.txt`). Each `Makefile` target invokes Cadence Xcelium:

| Target | Command | Top Entity | What It Checks |
| :--- | :--- | :--- | :--- |
| **Top-level chip** | `make chip` | `chip_test` (`chip_test.vhd`) | Full-chip integration driven by `./chip_in.txt` across reset, read hit (2 cycles), read miss (19 cycles), write hit (3 cycles), and write miss (3 cycles). |
| **Cache array** | `make cache` | `cache_test` (`cache_test.vhd`) | `cache_array` reset (`valid_out = 0`), byte/tag/valid writes and readbacks, and high-impedance (`Z`) outputs when `blk_sel` or byte is deselected, driven by `./cache_in.txt`. |
| **Cache FSM** | `make fsm` | `tb_cache_FSM` (`tb_cache_FSM.vhd`) | `cache_FSM` state transitions and control outputs (`busy`, `mem_en`, `mux_sel`, `wr_next`, `out_en`, `in_latch`, `out_latch`, `cnt_en`) for reset, read hit, write hit, write miss, and read miss refill (`wait_6`). |
| **Clean** | `make clean` | — | Deletes `xcelium.d`, `xrun.key`, `xrun.log`, `waves.shm`, `.simvision`, and `xrun.history`. |

- **Alternative (Vivado `xsim`):** Run `vivado -mode batch -source vivado_sim.tcl` to simulate `chip_test_stdout.vhd` for `360 ns` (35 input patterns) and open the waveform layout (`xsim_waves.tcl`).
- **Post-Layout Spectre Simulation:** Import `cmpe_413_cache_project` and run the `chip_sim` `maestro` view in ADE Explorer (Spectre) to compare schematic vs. `av_extracted` output delays.

---

## 4. Physical Design

- **Virtuoso Library:** `cmpe_413_cache_project`
- **Process Design Kit:** `gpdk045` (`gpdk045_v_6_0`, `gpdk045_pvs`, Quantus `qrc/typical`)
- **Verification Flow:** Cadence Pegasus DRC & LVS, followed by Pegasus-Quantus (`av_extracted` view) for post-layout Spectre simulation (`chip_sim`).
- **Top-Level Chip Area (`chip`):** **425.75 μm × 525.81 μm = 223,863.60 μm²** (Submission 2).

### Post-Layout Parasitic Delay (`chip_sim`, Schematic vs. `av_extracted`)
Post-layout extraction adds `0.0920 ns` to `3.0599 ns` across the primary chip outputs, with the bidirectional `cpu_data` bus showing the largest RC parasitic impact:

| Signal | Base Schematic Time (ns) | AV Extracted Time (ns) | Added Delay (ns) |
| :--- | :---: | :---: | :---: |
| `mem_add` | 15.53397 | 16.17047 | 0.6365 |
| `cpu_data` | 16.19483 | 19.25475 | 3.0599 |
| `mem_en` | 15.517857 | 16.02034 | 0.5025 |
| `busy` | 15.766618 | 15.858593 | 0.0920 |

### DRC / LVS Status (28 / 28 Cells Passing)
All 28 cells in `Layout_Tracker.txt` are drawn, DRC clean, and LVS clean. Top-level `chip` DRC passes 562 rule checks with 0 errors (`drc/chip/chip.sum`), and top-level `chip` LVS reports `MATCH` with ERC Results `Empty` and `Extraction Clean` (`chip.rep` / `chip.rep.cls`).

| Level | Cell | Layout | DRC | LVS | Owner / Completer | Notes |
| :---: | :--- | :---: | :---: | :---: | :--- | :--- |
| 0 | `inv` | Pass | Pass | Pass | Cary Gerhardt | Layout added in `6a52c32` |
| 0 | `tx` | Pass | Pass | Pass | Cary Gerhardt | Transmission gate |
| 0 | `and_2` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `and_3` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `or_2` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `or_3` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `nor_2` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `xor_2` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `xnor_2` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `dlatch` | Pass | Pass | Pass | Cary Gerhardt | |
| 0 | `dff` | Pass | Pass | Pass | Cary Gerhardt | |
| 1 | `mux_2_1` | Pass | Pass | Pass | Cary Gerhardt | |
| 1 | `decoder_2_4` | Pass | Pass | Pass | Cary Gerhardt | |
| 1 | `cache_cell` | Pass | Pass | Pass | Cary Gerhardt | Repeated the most; keep compact |
| 1 | `hit_miss` | Pass | Pass | Pass | Cary Gerhardt | |
| 1 | `cpu_data_latch` | Pass | Pass | Pass | Cary Gerhardt | |
| 1 | `mem_addr_latch` | Pass | Pass | Pass | Cary Gerhardt | |
| 1 | `counter_4` | Pass | Pass | Pass | Cary Gerhardt | |
| 2 | `mux2_8` | Pass | Pass | Pass | Hazael Magino | 8-bit 2:1 mux |
| 2 | `reg` | Pass | Pass | Pass | Cary Gerhardt | |
| 2 | `add_reg` | Pass | Pass | Pass | Hazael Magino | |
| 2 | `data_reg` | Pass | Pass | Pass | Hazael Magino | |
| 2 | `cache_byte` | Pass | Pass | Pass | Hazael Magino | |
| 2 | `cache_tag` | Pass | Pass | Pass | Hazael Magino | |
| 3 | `cache_block` | Pass | Pass | Pass | Hazael Magino | |
| 3 | `cache_array` | Pass | Pass | Pass | Hazael Magino | |
| 3 | `cache_fsm` | Pass | Pass | Pass | Hazael Magino | |
| 4 | `chip` | Pass | Pass | Pass | Hazael Magino | Pad frame / pin placement |

---

## 5. Team and Credits

All VHDL design files, primitive gates, testbenches (`chip_test.vhd`, `chip_test_stdout.vhd`, `cache_test.vhd`, `tb_cache_FSM.vhd`), stimulus files (`chip_in.txt`, `cache_in.txt`, `sim.run`), and physical layouts are student-created project files authored by the team:

| Team Member | VHDL & Architecture | Physical Design & Post-Layout Verification |
| :--- | :--- | :--- |
| **Cary Gerhardt** | Primitive logic gates, `cache_cell`, `cache_array`, `chip` wiring, `counter_4`, initial FSM design (`chip.vhd`, `cache_array.vhd`, `cache_block.vhd`, `cache_cell.vhd`, `cache_tag.vhd`, `add_reg.vhd`, `cache_test.vhd`) | Imported VHDL to schematic; layouts, DRC, and LVS for all 11 Level 0 leaf cells, all 7 Level 1 small blocks, and `reg` (19 cells); post-layout delay measurements |
| **Hazael Magino** | `cache_FSM` implementation and testbench (`cache_FSM.vhd`, `tb_cache_FSM.vhd`), `decoder_2_4` design, `mux2_8` multiplexer design | Layouts, DRC, and LVS for `mux2_8`, `add_reg`, `data_reg`, `cache_byte`, `cache_tag` (Level 2), `cache_block`, `cache_array`, `cache_fsm` (Level 3), and `chip` (Level 4) (9 cells); Cadence `chip_sim` Spectre simulation |

---

## 6. Lessons Learned

Completing the full RTL-to-GDSII flow surfaced three key engineering takeaways across FSM timing, multi-layer physical layout, and verification discipline:

- **FSM Timing, Setup/Hold & Module Granularity:** Separating read and write logic into sub-modules helped high-level organization, though tracking signal logic 30 to 40 lines deep became disorienting—and for physical layout, unifying related logic in a single layout proved more practical. Meeting setup/hold constraints across the 19-cycle `read_miss` sequence was the hardest timing challenge, solved by synchronizing the negative-edge-triggered states with `counter_4` via `cnt_en` and `wait_6` (clearing and enabling the counter, pulsing `wait_6` to mark the first and final refill bytes) and gating `wr_next` with `clk`.
- **Multi-Layer Layout Constraints & Floorplanning:** Satisfying spacing and area rules became significantly harder once routing exceeded five metal layers. This underscored the need to plan floorplanning, routing channels, and area-vs.-performance trade-offs before drawing layouts. Although explicit clock-skew minimization and absolute minimum propagation-delay tuning were outside the scope of this pass, the experience highlighted how critical early physical planning is to chip design.
- **Incremental Testing Over End-to-End Sprints:** Testing modules incrementally as they are written is essential for catching latching and combinational/sequential timing bugs early. Writing code in a rapid sprint without intermediate verification only shifts the effort into late-night brute-force debugging to satisfy strict timing targets like the 19-cycle `read_miss` sequence before a deadline.

---

## 7. File Inconsistencies Found

All project documentation items are now resolved. The following minor naming and documentation inconsistencies were observed across the source files:
- **Submissions 1 & 2 `Makefile` targets vs. actual `Makefile`:** Both write-ups list targets like `make fsm_test`, `make block`, `make cell`, `make cache_gui`, `make array_gui`, `make block_gui`, and `make cell_gui`, whereas the actual `Makefile` only defines `chip`, `cache`, `fsm`, and `clean`.
- **`Makefile` header vs. actual recipes:** The top comments describe GHDL/GTKWave (`make`, `make cache_test`, `make wave TB=chip_test`, `.vcd` output), while the actual recipes call Cadence Xcelium.
- **Submission 1 Entity–Architecture table:** Lists both `mux2_8` (item 6) and `mux_2_8` (item 17) as separate entries, alongside `mux2_8bit.vhd` in `Makefile` and `mux_2_8` in `drc/` and `lvs/`.
- **Unused `rd_wrn` port on `cache_block`:** `cache_block.vhd` declares both `data_rd_wrn` and `rd_wrn`, leaving `rd_wrn` unwired internally.
- **FSM signal naming (`Cache_FSM.drawio.PNG` vs. `cache_FSM.vhd`):** The diagram labels `RD_FILL` with `wr_byte`, whereas `cache_FSM.vhd` uses `wr_next`.
- **`Layout_Tracker.txt` column headers & naming:** Levels 0–2 label the contributor column `Completer` (and Level 0 has a blank `Width × Height` column) while Levels 3–4 label it `Owner`; cell names also differ slightly in casing/underscores from VHDL (`dlatch` vs. `Dlatch.vhd`, `cache_fsm` vs. `cache_FSM.vhd`).
- **Duplicate `chip_test` entity:** Both `chip_test.vhd` and `chip_test_stdout.vhd` declare `entity chip_test`.


- 📐 **[Layout Tracker](LAYOUT_TRACKER.md)**: layout, DRC and LVS status for every cell in the library
