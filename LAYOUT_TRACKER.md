# Layout Tracker

Status of the physical layout for every cell in the `cmpe_413_cache_project` Virtuoso library.

**Progress:** 28 / 28 layouts drawn · 28 / 28 DRC clean · 28 / 28 LVS clean

### Legend

| Mark | Meaning |
|:---:|---|
| ⬜ | Not started |
| 🟨 | In progress |
| ✅ | Done / passing |
| ❌ | Failing (see Notes) |
| — | Not applicable |

---

## Level 0 · Leaf cells (transistor level)

| Cell | Layout | DRC | LVS | Completer | Width × Height | Notes |
|---|:---:|:---:|:---:|---|---|---|
| `inv` | ✅ | ✅ | ✅ | Cary Gerhardt | | Layout added in 6a52c32 |
| `tx` | ✅ | ✅ | ✅ | Cary Gerhardt | | Transmission gate |
| `and_2` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `and_3` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `or_2` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `or_3` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `nor_2` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `xor_2` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `xnor_2` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `dlatch` | ✅ | ✅ | ✅ | Cary Gerhardt | | |
| `dff` | ✅ | ✅ | ✅ | Cary Gerhardt | | |

## Level 1 · Small blocks

| Cell | Built from | Layout | DRC | LVS | Completer | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `mux_2_1` | inv, tx | ✅ | ✅ | ✅ | Cary Gerhardt | |
| `decoder_2_4` | and_3, inv | ✅ | ✅ | ✅ | Cary Gerhardt | |
| `cache_cell` | and_2, dlatch, inv, tx | ✅ | ✅ | ✅ | Cary Gerhardt | Repeated the most; keep it compact |
| `hit_miss` | and_2, xnor_2 | ✅ | ✅ | ✅ | Cary Gerhardt | |
| `cpu_data_latch` | dlatch | ✅ | ✅ | ✅ | Cary Gerhardt | |
| `mem_addr_latch` | inv, tx | ✅ | ✅ | ✅ | Cary Gerhardt | |
| `counter_4` | and_2, and_3, dff, inv, xor_2 | ✅ | ✅ | ✅ | Cary Gerhardt | |

## Level 2 · Registers and storage rows

| Cell | Built from | Layout | DRC | LVS | Completer | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `mux2_8` | mux_2_1 | ✅ | ✅ | ✅ | Hazael Magino | 8-bit 2:1 mux |
| `reg` | and_2, dff, inv, mux_2_1 | ✅ | ✅ | ✅ | Cary Gerhardt | |
| `add_reg` | inv, reg | ✅ | ✅ | ✅ |  Hazael Magino  | |
| `data_reg` | inv, reg | ✅ | ✅ | ✅ |  Hazael Magino  | |
| `cache_byte` | cache_cell | ✅ | ✅ | ✅ | Hazael Magino | |
| `cache_tag` | cache_cell | ✅ | ✅ | ✅ | Hazael Magino | |

## Level 3 · Cache structure and control

| Cell | Built from | Layout | DRC | LVS | Owner | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `cache_block` | and_2, cache_byte, cache_cell, cache_tag, or_2 | ✅ | ✅ | ✅ | Hazael Magino ||
| `cache_array` | cache_block, decoder_2_4 | ✅ | ✅ | ✅ | Hazael Magino | |
| `cache_fsm` | and_2, and_3, dff, inv, or_2, or_3 | ✅ | ✅ | ✅ | Hazael Magino ||

## Level 4 · Top level

| Cell | Built from | Layout | DRC | LVS | Owner | Notes |
|---|---|:---:|:---:|:---:|---|---|
| `chip` | add_reg, and_2, cache_array, cache_fsm, counter_4, cpu_data_latch, data_reg, decoder_2_4, hit_miss, inv, mem_addr_latch, mux2_8, mux_2_1, nor_2, reg, tx | ✅ | ✅ | ✅ | Hazael Magino | Pad frame / pin placement |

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
