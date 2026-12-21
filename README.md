# Asynchronous FIFO (CDC)

A parameterizable asynchronous FIFO written in Verilog that transfers data safely between two independent clock domains. It follows Clifford Cummings' architecture: binary pointer → Gray pointer → 2-FF synchronizer → full/empty logic.

<img width="587" height="422" alt="image" src="https://github.com/user-attachments/assets/86ed09d7-8cdf-4c36-afd0-e167e4d0faa3" />


## 1. Project Overview & Status

* **Design specification:** [`docx/Design_Spec/`](docx/Design_Spec/)
* **Verification plan:** [`docx/Verification_Plan/`](docx/Verification_Plan/)
* **Status:** in progress. 30 verification items: 9 passed, 0 failed, 21 not yet run.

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
│       └── read_chk.v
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
| `ADDR_WIDTH` | 3 | Address width; depth = 2^`ADDR_WIDTH` (use 2 or more) |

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

* **Methodology:** directed and random tests in pure Verilog, using tasks and an error counter.
* **Simulator:** Questa 2025.2.
* **Default clocks:** `wr_clk` 10 ns, `rd_clk` 14 ns.

| Group | Items | Passed | Failed | Not yet |
|---|---|---|---|---|
| Reset | 2 | 1 | 0 | 1 |
| Write path | 4 | 4 | 0 | 0 |
| Read path | 5 | 3 | 0 | 2 |
| Flags and latency | 5 | 0 | 0 | 5 |
| Concurrent traffic | 4 | 0 | 0 | 4 |
| CDC and pointers | 3 | 1 | 0 | 2 |
| Data integrity | 1 | 0 | 0 | 1 |
| Parameter configurations | 4 | 0 | 0 | 4 |
| Random and stress | 2 | 0 | 0 | 2 |
| **Total** | **30** | **9** | **0** | **21** |

**Coverage goals:** 100% code coverage (line, statement, branch, condition, toggle) or every hole explained. Functional coverage is planned with counters in a reference model.

### 5.1 Simulation Results

#### rst_chk.v (reset)

<img width="600" alt="rst_chk log" src="https://github.com/user-attachments/assets/35a5885d-cce2-449c-8950-3dc90e135c2a" />

<img width="900" alt="rst_chk waveform" src="https://github.com/user-attachments/assets/f5efacab-d5b6-405a-bac9-62de6738f001" />

#### write_chk.v (write path)

<img width="500" alt="write_chk log" src="https://github.com/user-attachments/assets/f1632a84-e29e-4941-a73c-d20cf4d075f9" />

<img width="900" alt="write_chk waveform" src="https://github.com/user-attachments/assets/5ae391a8-a566-4059-acdf-554c1c9e3282" />

#### read_chk.v (read path)

<img width="500" alt="read_chk log" src="https://github.com/user-attachments/assets/53866525-2a73-4109-9656-2b760b276441" />

<img width="900" alt="read_chk waveform" src="https://github.com/user-attachments/assets/0653bf9f-7e81-4796-bb48-c290b278429e" />
### 5.2 Coverage

Coverage results will be added after the regression is complete.

| Type | Result | Notes |
|---|---|---|
| Statement | TBD | |
| Branch | TBD | |
| Condition | TBD | |
| Toggle | TBD | |

## 6. How to Run

Requirements: Questa on Linux (or WSL).

```bash
cd src/sim
make all TESTNAME=write_chk    # run one testcase
./run.csh                      # run all testcases
./report.csh                   # pass/fail summary
```

## 7. Author

| Information | Details |
|---|---|
| **Full name** | Trần Hồ Khánh Tân |
| **University** | FPT University |
| **Major** | Semiconductor IC Design |
| **Cohort** | 2024 – 2028 |
| **Type** | Individual Project |
