# Synchronous FIFO RTL Design & UVM Verification Architecture

This project implements a parametrizable **Synchronous FIFO (First-In, First-Out)** memory controller in **Verilog/SystemVerilog** accompanied by a full **UVM (Universal Verification Methodology)** verification environment. The design manages single-clock domain buffer control, boundary pointer wraparound, and concurrent read/write operations.

---

## 1. Design Phase

### System Top Architecture (`sync_fifo`)

![Synchronous FIFO Block Diagram](sync_fifo_block_diagram.png)

---

### 1. Top-Level Interface & Configuration

* **Parameters**: Fully configurable data width (`FIFO_WIDTH`) and memory depth (`FIFO_DEPTH`).
* **Control & Data Signals**:
    * `clk`, `rst_n`: Active-LOW asynchronous reset and single clock driving memory operations.
    * `wr_en`, `rd_en`: Push and pop write/read enable assertions.
    * `data_in`, `data_out`: Input data payload and registered output data bus.
    * `full`, `empty`, `almost_full`, `almost_empty`: Real-time status flags indicating memory capacity states.

### 2. Synchronous FIFO Controller Logic

* **Pointer & Counter Management**: Maintains internal write (`wr_ptr`) and read (`rd_ptr`) address counters alongside a unified occupancy counter.
* **Flag Threshold Logic**:
    * `full`: Asserted when the occupancy counter reaches `FIFO_DEPTH`.
    * `empty`: Asserted when the occupancy counter drops to `0`.
    * `almost_full` / `almost_empty`: Threshold-based flags triggered at predefined boundary levels.
* **Concurrent Operations**: Handles simultaneous read and write enables (`wr_en && rd_en`) without memory corruption or counter race conditions.

---

## 2. RTL Bug Resolution

During verification, 5 critical hardware bugs were captured, root-caused, and resolved:

1. **Combinational Underflow**: Converted underflow flag logic from combinational to sequential to prevent glitching on empty reads.
2. **Threshold Off-by-One**: Corrected logic threshold offsets for `almost_full` and `almost_empty` triggers.
3. **Concurrent Read/Write Bug**: Resolved counter race conditions during simultaneous `wr_en` and `rd_en` assertions.
4. **Pointer Wraparound**: Fixed MSB address overflow calculation during full-to-empty boundary transitions.
5. **Reset Glitch**: Ensured control flags cleanly initialize and recover upon hard reset assertion/deassertion.

---

## 3. UVM Verification Phase

The verification environment utilizes UVM to systematically validate the design using constrained-random generation, SystemVerilog Assertions (SVA), reference modeling, and functional cross-coverage.

### Verification Environment Hierarchy (`fifo_tb_top`)

![UVM Verification Environment Architecture](fifo_uvm_architecture.png)

---

### A. UVM Environment Architecture & Component Description

The verification environment is structured around a central `fifo_env` instantiated under `fifo_test`, interacting with the DUT through virtual interfaces.

#### **1. Dynamic Objects (UVM Data/Sequence Level)**
* **`fifo_seq_item` (`uvm_sequence_item`)**: Defines packet fields (`data_in`, `wr_en`, `rd_en`, `data_out`, flags) with random constraints.
* **`fifo_sequence`**: Generates directed and constrained-random transactions (`write_only`, `read_only`, `read_write`, and `reset_seq`).

#### **2. Structural Components (`uvm_component`)**
* **`fifo_tb_top` (Top Module)**: Instantiates the DUT, physical interface, and starts the UVM phase execution.
* **`fifo_test`**: Configures test parameters and runs sequence execution.
* **`fifo_env`**: Top container module instantiating the agent, scoreboard, and coverage collector.
* **Active `fifo_agent`**:
    * `fifo_sequencer`: Controls transaction flow from sequences to the driver.
    * `fifo_driver`: Converts sequence items into pin-level signal toggles.
    * `fifo_monitor`: Samples interface signals and passes transaction objects to analysis ports
* **Checking & Coverage**:
    * `fifo_scoreboard`: Compares sampled output transactions against a dynamic golden reference FIFO model.
    * `fifo_coverage`: Collects functional covergroups and cross-coverage for control signals and flags.

#### **3. Interface & Configuration Database Mechanism**
* **Interface (`fifo_if`)**: SystemVerilog bundle providing physical signal connectivity between testbench components and DUT ports.
* **Configuration Database (`uvm_config_db`)**: `fifo_tb_top` stores the virtual interface handle in the configuration database, allowing UVM components (`driver`, `monitor`) to retrieve it dynamically via string keys.

---

### B. SystemVerilog Assertions (SVA)
15 concurrent SystemVerilog assertions (`fifo_sva`) monitor design execution and signal stability in real time:
* **Pointer Integrity**: Validates read/write address pointers and wraparound bounds.
* **Flag Accuracy**: Monitors real-time assertions of `full`, `empty`, `almost_full`, and `almost_empty` against actual buffer depth.
* **Underflow/Overflow Protection**: Ensures memory pointers freeze when operations are asserted on empty or full states.

---

### C. Coverage Metric Summary

The test environment was simulated in **QuestaSim**.

| Metric | Target | Result | Status |
| :--- | :---: | :---: | :---: |
| **Functional Coverage** | 100% | **100.0%** | PASS |
| **Assertion Coverage (SVA)** | 100% | **100.0%** | PASS |
| **Code Coverage (Stmt/Branch/Cond/Toggle)** | 100% | **100.0%** | PASS |
| **UVM Errors / Fatals** | 0 | **0 Errors / 0 Fatals** | PASS |