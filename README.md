# Asynchronous FIFO (CDC)

A parameterizable asynchronous FIFO written in Verilog that transfers data safely between two independent clock domains. It follows Clifford Cummings' architecture: binary pointer → Gray pointer → 2-FF synchronizer → full/empty logic.

<img width="587" height="422" alt="image" src="https://github.com/user-attachments/assets/86ed09d7-8cdf-4c36-afd0-e167e4d0faa3" />


## 1. Project Overview & Status

* **Design specification:** [`docx/Design_Spec/`](docx/Design_Spec/)
* **Verification plan:** [`docx/Verification_Plan/`](docx/Verification_Plan/)
* **Status:** complete. 26 verification items: 26 passed, 0 failed. 18/18 testcases pass in Questa; DUT code coverage is 100 %.

### Repository Structure

```text
Asyn_FIFO_CDC/
├── src/
│   ├── rtl/
│   │   ├── top.v              (async_fifo_top)
│   │   ├── fifo_mem.v
│   │   ├── wr_ptr_full.v
│   │   ├── rd_ptr_empty.v
│   │   ├── sync_r2w.v
│   │   └── sync_w2r.v
│   ├── tb/
│   │   └── testbench.v        (tb_async_fifo)
│   ├── sim/
│   │   ├── Makefile
│   │   ├── compile.f
│   │   ├── rtl.f
│   │   ├── tb.f
│   │   ├── pat.list
│   │   ├── run.csh
│   │   └── report.csh
│   └── testcases/
│       ├── rst_chk.v
│       ├── write_chk.v
│       ├── read_chk.v
│       ├── read_empty_test.v
│       ├── rdata_hold_test.v
│       ├── empty_latency_test.v
│       ├── full_latency_test.v
│       ├── boundary_test.v
│       ├── simul_full_test.v
│       ├── simul_empty_test.v
│       ├── concurrent_wr_fast_test.v
│       ├── concurrent_rd_fast_test.v
│       ├── rate_sweep_test.v
│       ├── burst_test.v
│       ├── reset_both_test.v
│       ├── data_pattern_test.v
│       ├── fifo_random_test.v
│       ├── param_random_test.v
│       └── fifo_model.v       (shared reference model, include-only)
├── docx/
│   ├── Design_Spec/
│   └── Verification_Plan/
├── report/
│   └── coverage/
│       ├── summary_report.txt
│       └── detail_report.txt
└── README.md
```

## 2. Design Hierarchy

```text
async_fifo_top (top.v)
├── sync_r2w        (read Gray pointer  -> wr_clk domain)
├── sync_w2r        (write Gray pointer -> rd_clk domain)
├── wr_ptr_full     (write pointer and full flag)
├── rd_ptr_empty    (read pointer and empty flag)
└── fifo_mem        (dual-port memory)
```

## 3. Functional Blocks

* **`fifo_mem.v`:** dual-port memory with synchronous write (`wr_clk`) and registered read (`rd_clk`).
* **`wr_ptr_full.v`:** binary and Gray write pointers; generates `wr_full`.
* **`rd_ptr_empty.v`:** binary and Gray read pointers; generates `rd_empty`.
* **`sync_r2w.v` / `sync_w2r.v`:** 2-FF synchronizers. Only Gray pointers cross clock domains.

A write is accepted when `wr_inc && !wr_full`; a read is accepted when `rd_inc && !rd_empty`.

| Flag | Domain | Next-value condition |
|---|---|---|
| `rd_empty` | `rd_clk` | `gray_rd_ptr_next == rq2_wrptr` |
| `wr_full` | `wr_clk` | `gray_wr_ptrnext == {~wq2_rdptr[N:N-1], wq2_rdptr[N-2:0]}` |

`N` = `ADDR_WIDTH`. Both flags are registered and pessimistic: they may deassert late, but never early.

## 4. Parameters and Signals

| Parameter | Default | Description |
|---|---|---|
| `DATA_WIDTH` | 8 | Word width |
| `ADDR_WIDTH` | 3 | Address width; depth = 2^`ADDR_WIDTH`. Valid configurations are listed in Table 6 of the design spec. |

<details>
<summary><b>Interface signals</b></summary>

| Signal | Dir. | Width | Description |
|---|---|---|---|
| `wr_clk` | Input | 1 | Write clock |
| `wr_rst_n` | Input | 1 | Write-domain reset, active low |
| `wr_inc` | Input | 1 | Write request |
| `wdata` | Input | `DATA_WIDTH` | Write data |
| `wr_full` | Output | 1 | FIFO full |
| `rd_clk` | Input | 1 | Read clock |
| `rd_rst_n` | Input | 1 | Read-domain reset, active low |
| `rd_inc` | Input | 1 | Read request |
| `rdata` | Output | `DATA_WIDTH` | Read data |
| `rd_empty` | Output | 1 | FIFO empty |

</details>

**Reset rule:** assert `wr_rst_n` and `rd_rst_n` together. Resetting only one domain is not supported. The RTL has no reset synchronizer, so reset release must be synchronized to each clock by the system.

## 5. Verification Strategy

* **Methodology:** directed, directed-random and random tests in pure Verilog (no SystemVerilog, no UVM), using tasks, an error counter and a reference model (circular buffer) shared through `testcases/fifo_model.v`. The testbench `tb/testbench.v` is not changed by the tests.
* **Mutation check:** every RTL bug injected on purpose (ungated write, wrong full compare, 1-FF synchronizer, flags from current pointers, and others) is caught by at least one test.
* **Simulator:** Questa 2025.2.
* **Default clocks:** `wr_clk` 10 ns, `rd_clk` 14 ns.

| Group | Items | Passed | Failed | Not yet |
|---|---|---|---|---|
| Reset | 2 | 2 | 0 | 0 |
| Write path | 4 | 4 | 0 | 0 |
| Read path | 5 | 5 | 0 | 0 |
| Flags and latency | 5 | 5 | 0 | 0 |
| Concurrent traffic | 4 | 4 | 0 | 0 |
| CDC and pointers | 3 | 3 | 0 | 0 |
| Data integrity | 1 | 1 | 0 | 0 |
| Parameter configurations | 1 | 1 | 0 | 0 |
| Random and stress | 1 | 1 | 0 | 0 |
| **Total** | **26** | **26** | **0** | **0** |

**Coverage goals:** 100 % code coverage (statement, branch, expression, toggle) on the DUT, or every hole explained. Functional coverage is counted in the reference model (occupancy histogram, flag rise and fall counts); no covergroups are used.

### 5.1 Simulation Results

Questa 2025.2, regression of 18 testcases (`report.csh`):

| Testcase | Verifies | Result |
|---|---|---|
| rst_chk | Async reset of each domain | PASSED |
| write_chk | Single write, fill, overflow, pointer wrap | PASSED |
| read_chk | Single read, drain, pointer wrap | PASSED |
| read_empty_test | Read when empty, rdata hold after reset | PASSED |
| rdata_hold_test | rdata holds without an accepted read | PASSED |
| empty_latency_test | `rd_empty` deassert latency (3 rd_clk edges) | PASSED |
| full_latency_test | `wr_full` deassert latency (3 wr_clk edges) | PASSED |
| boundary_test | L-1 / L and 1 / 0 words | PASSED |
| simul_full_test | Simultaneous write and read when full | PASSED |
| simul_empty_test | Simultaneous write and read when empty | PASSED |
| concurrent_wr_fast_test | Concurrent traffic, writer faster | PASSED |
| concurrent_rd_fast_test | Concurrent traffic, reader faster | PASSED |
| rate_sweep_test | 9 write/read rate combinations | PASSED |
| burst_test | Back-to-back burst, pointer wrap | PASSED |
| reset_both_test | Reset of both domains during operation | PASSED |
| data_pattern_test | Data patterns over all cells | PASSED |
| fifo_random_test | 120000 random words, 8 phases, `+seed` | PASSED |
| param_random_test | 8 parameter configurations in one run | PASSED |

### 5.2 Coverage

DUT code coverage after merging all 18 testcases (`make gen_cov`, report in `report/coverage/`):

| Type | Result | Notes |
|---|---|---|
| Statement | 100 % | All DUT modules, default and 8 parameter configurations |
| Branch | 100 % | |
| Expression | 100 % | |
| Toggle | 100 % | |

**Uncovered items in `detail_report.txt`.** Every miss in the report belongs to the instance `/tb_async_fifo` (files `testbench.v`, `fifo_model.v` and the testcase `run_test.v`). There is no miss in any RTL module. These misses are expected and are not holes in the verification:

| Uncovered item | Why it is not hit |
|---|---|
| Failure branches of the checks (`actual !== expected`, `c_rdata !== m_exp`, `error_count != 0` → `TEST RESULT: FAILED`) | They run only when a check fails. With a correct RTL they never execute. |
| Flag and occupancy checks (`c_full`, `c_empty`, `occ >= 0`, `rcnt >= wcnt`, one-bit Gray check) | Same reason: each one is the error side of a check. |
| Error counters (`dir_err`, `emptyerr`, `fullerr`, `gray_err`, `mism`, `over`, `under`) never toggle | They stay 0 when no error occurs. |
| High bits of 32-bit integers (`k[4-31]`, `occ[4-31]`, `wcnt[12-31]`, `pr[7-31]`, ...) | The values stay small, so the upper bits never change. |
| Counters that only count up (`wcnt[11]`, `rcnt[11]`, `m_en`) toggle in one direction only | They are never decremented or cleared during a run. |
| Merge warning `vcover-6820` on `tb_async_fifo` | `run_test.v` differs in every test, so vcover skips the code-coverage merge for the testbench. The RTL modules are identical in all tests and merge normally. |

For this reason the 63.63 % total in the summary is not used as a result. The result is the DUT coverage in the table above.

## 6. How to Run

Requirements: Questa on Linux (or WSL).

```bash
cd src/sim
make all TESTNAME=write_chk    # run one testcase
./run.csh                      # run all testcases in pat.list
csh report.csh                 # pass/fail summary
./run.csh cov                  # run with coverage
make gen_cov                   # merge and write coverage reports
```

## 7. Author

| Information | Details |
|---|---|
| **Full name** | Trần Hồ Khánh Tân |
| **University** | FPT University |
| **Major** | Semiconductor IC Design |
| **Cohort** | 2024 – 2028 |
| **Type** | Individual Project |
