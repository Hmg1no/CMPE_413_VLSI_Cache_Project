# Layout Tracker

Status of the physical layout for every cell in the `cmpe_413_cache_project` Virtuoso library.
Cells are grouped bottom-up, so finish a level before starting the cells that depend on it.

**Progress:** 1 / 28 layouts drawn · 0 / 28 DRC clean · 0 / 28 LVS clean

### Legend

| Mark | Meaning |
|:---:|---|
| ⬜ | Not started |
| 🟨 | In progress |
| ✅ | Done / passing |
| ❌ | Failing (see Notes) |
| — | Not applicable |

### How to update

1. When you start a cell, put your name in **Owner** and set **Layout** to 🟨.
2. When the layout view is committed to `cmpe_413_cache_project/<cell>/layout/`, set **Layout** to ✅.
3. Run DRC and LVS, set those columns, and note any waived errors in **Notes**.
4. Update the **Progress** line at the top and commit this file with the layout.

---

## Level 0 · Leaf cells (transistor level)

| Cell | Layout | DRC | LVS | Owner | Width × Height | Notes |
|---|:---:|:---:|:---:|---|---|---|
| `inv` | ✅ | ✅ | ✅ | | | Layout added in 6a52c32 |
| `tx` | ✅ | ✅ | ✅ | | | Transmission gate |
| `and_2` | ✅ | ✅ | ✅ | | | |
| `and_3` | ✅ | ✅ | ✅ | | | |
| `or_2` | ✅ | ✅ | ✅ | | | |
| `or_3` | ✅ | ✅ | ✅ | | | |
| `nor_2` | ✅ | ✅ | ✅ | | | |
| `xor_2` | ✅ | ✅ | ✅ | | | |
| `xnor_2` | ✅ | ✅ | ✅ | | | |
| `dlatch` | ✅ | ✅ | ✅ | | | |
| `dff` | ✅ | ✅ | ✅ | | | |

## Level 1 · Small blocks

| Cell | Built from | Layout | DRC | LVS | Owner | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `mux_2_1` | inv, tx | ✅ | ✅ | ✅ | | |
| `decoder_2_4` | and_3, inv | ✅ | ✅ | ✅ | | |
| `cache_cell` | and_2, dlatch, inv, tx | ✅ | ✅ | ✅ | | Repeated the most; keep it compact |
| `hit_miss` | and_2, xnor_2 | ✅ | ✅ | ✅ | | |
| `cpu_data_latch` | dlatch | ✅ | ✅ | ✅ | | |
| `mem_addr_latch` | inv, tx | ✅ | ✅ | ✅ | | |
| `counter_4` | and_2, and_3, dff, inv, xor_2 | ✅ | ✅ | ✅ | | |

## Level 2 · Registers and storage rows

| Cell | Built from | Layout | DRC | LVS | Owner | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `mux2_8` | mux_2_1 | ✅ | ✅ | ✅ | | 8-bit 2:1 mux |
| `reg` | and_2, dff, inv, mux_2_1 | ✅ | ✅ | ✅ | | |
| `add_reg` | inv, reg | ✅ | ✅ | ✅ | | |
| `data_reg` | inv, reg | ✅ | ✅ | ✅ | | |
| `cache_byte` | cache_cell | ✅ | ✅ | ✅ | | |
| `cache_tag` | cache_cell | ✅ | ✅ | ✅ | | |

## Level 3 · Cache structure and control

| Cell | Built from | Layout | DRC | LVS | Owner | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `cache_block` | and_2, cache_byte, cache_cell, cache_tag, or_2 | ✅ | ✅ | ✅ | |Yeah...in auto route we don't trust|
| `cache_array` | cache_block, decoder_2_4 | ✅ | ✅ | ✅ | | |
| `cache_fsm` | and_2, and_3, dff, inv, or_2, or_3 | ✅ | ✅ | ✅ | |1+1/2 days..thats a record.|

## Level 4 · Top level

| Cell | Built from | Layout | DRC | LVS | Owner | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `chip` | add_reg, and_2, cache_array, cache_fsm, counter_4, cpu_data_latch, data_reg, decoder_2_4, hit_miss, inv, mem_addr_latch, mux2_8, mux_2_1, nor_2, reg, tx | ✅ | ✅ | ✅ | | Pad frame / pin placement |

---

## Hierarchy

```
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
├── add_reg / data_reg ── inv, reg
│   └── reg ── and_2, dff, inv, mux_2_1
├── mux2_8 ── mux_2_1 ── inv, tx
├── cpu_data_latch ── dlatch
├── mem_addr_latch ── inv, tx
├── decoder_2_4
└── and_2, inv, nor_2, mux_2_1, reg, tx
```
