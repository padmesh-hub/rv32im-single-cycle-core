# Single-Cycle RV32IM RISC-V Processor Core (Verilog | Artix-7)

A synthesizable, single-cycle **32-bit RISC-V (RV32IM)** processor core implemented in Verilog HDL and verified through functional simulation, RTL linting, synthesis hierarchy analysis, and post-implementation Static Timing Analysis (STA) on a **Xilinx Artix-7 (`xc7a35tcpg236-1`)** FPGA using Vivado.

---

## 1. Project Overview

This project implements the base RV32I integer instruction set along with the **M-extension** (integer multiplication, division, and remainder) in a modular single-cycle microarchitecture. Beyond functional correctness, the focus of this v1.0 baseline is establishing an industry-aligned FPGA implementation flow—moving from clean RTL and linting to synthesis primitive inspection and textual STA bottleneck profiling.

* **ISA:** RISC-V RV32IM (32-bit base integer + multiply/divide extension)
* **Architecture:** Unpipelined Single-Cycle Harvard/Split-Memory Core
* **HDL & Tooling:** Verilog HDL | Xilinx Vivado
* **Target Device:** Xilinx Artix-7 (`xc7a35tcpg236-1`)
* **Baseline Closure:** Timing met at `105.000 ns` clock period (`+1.872 ns` WNS, $F_{\max} \approx 9.70\text{ MHz}$)

### Vivado Project Summary
![Vivado Project Summary](docs/project_summary.png)

---

## 2. Microarchitecture & Datapath Flow

Every instruction executes within a single clock cycle across modular RTL stages:

```text
[ Instruction Fetch ] ──► [ Decode & Register File (ofstage) ] ──► [ Execute / ALU (alustage) ]
         ▲                                                                      │
         │                                                                      ▼
   [ Next PC / Branch ] ◄────────────── [ Writeback Mux ] ◄────────── [ Data Memory ]
