# Single-Cycle RV32IM RISC-V Processor Core (Verilog | Artix-7)

A synthesizable, single-cycle **32-bit RISC-V (RV32IM)** processor core implemented in Verilog HDL and verified through functional simulation, RTL linting, synthesis hierarchy analysis, and post-implementation Static Timing Analysis (STA) on a **Xilinx Artix-7 (`xc7a35tcpg236-1`)** FPGA using Vivado.

---

## 1. Project Overview

This project implements the base RV32I integer instruction set along with the **M-extension** (integer multiplication, division, and remainder) in a modular single-cycle microarchitecture. Beyond functional correctness, this v1.0 baseline focuses on an industry-aligned FPGA implementation flow—moving from clean RTL and linting to synthesis primitive inspection and textual STA bottleneck profiling.

* **ISA:** RISC-V RV32IM (32-bit base integer + multiply/divide extension)
* **Architecture:** Unpipelined Single-Cycle Core
* **HDL & Tooling:** Verilog HDL | Xilinx Vivado
* **Target Device:** Xilinx Artix-7 (`xc7a35tcpg236-1`)
* **Baseline Closure:** Timing met at `105.000 ns` clock period (`+1.872 ns` WNS, $F_{\max} \approx 9.70\text{ MHz}$)

### Vivado Project Summary
<img width="1627" height="992" alt="Project Summary" src="https://github.com/user-attachments/assets/225d6729-edc6-41e2-9807-ebf670031024" />

---

## 2. Microarchitecture & Datapath Flow

Every instruction executes within a single clock cycle across modular RTL stages:

```text
[ Instruction Fetch ] ──► [ Decode & Register File (ofstage) ] ──► [ Execute / ALU (alustage) ]
         ▲                                                                      │
         │                                                                      ▼
   [ Next PC / Branch ] ◄────────────── [ Writeback Mux ] ◄────────── [ Data Memory ]
```

<img width="1630" height="985" alt="Elaborated design" src="https://github.com/user-attachments/assets/9c07eb95-d557-4864-b3ea-880812bc066f" />


### Key Modules
* **`topmodule_riscv_singlestage.v`** — Top-level interconnect binding fetch, decode/register file, execute, memory, and writeback paths.
* **`[ifstage.v]`** — Program Counter (PC) update logic, branch/jump target calculation, and instruction memory interface.
* **`stage_of` (`ofstage` / `regfile`)** — Instruction decoding, immediate generation, and 32×32-bit dual-read / single-write register file (`x0` hardwired to zero; inferred as Artix-7 distributed LUTRAM `RAMD32`).
* **`alustage`** — RV32IM arithmetic, logical, shift, comparison, multiplication (`MUL`/`MULH*`), and division/remainder (`DIV`/`DIVU`/`REM`/`REMU`) unit.
* **`[memstage.v / wbstage.v]`** — Load/store data memory interface and writeback multiplexer.

### Supported Instruction Groups
| Extension | Instruction Types | Operations |
| :--- | :--- | :--- |
| **RV32I** | R-Type & I-Type ALU | `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`, `SLTU`, `SLL`, `SRL`, `SRA` (+ immediates) |
| **RV32I** | Load / Store | `LW`, `LH`, `LB`, `LHU`, `LBU`, `SW`, `SH`, `SB` |
| **RV32I** | Branch & Jump | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `JAL`, `JALR` |
| **RV32I** | Upper Immediate | `LUI`, `AUIPC` |
| **RV32M** | Multiply & Divide | `MUL`, `MULH`, `MULHSU`, `MULHU`, `DIV`, `DIVU`, `REM`, `REMU` |

---

## 3. End-to-End Hardware Engineering Workflow

Rather than stopping at behavioral simulation, this core was pushed through a complete RTL-to-bitstream-ready FPGA verification and timing flow:

### Step 1: Modular RTL Design & Functional Simulation
* Partitioned datapath and control logic into clean, hierarchical Verilog modules.
* Verified instruction execution, control signals, branch/jump behavior, and register-file writeback via behavioral testbenches in Vivado Simulator.

### Step 2: RTL Linting & Synthesis Readiness
Before running implementation, the RTL was audited using static linting checks to eliminate simulation-vs-synthesis mismatches:
* Eliminated unintended inferred latches by assigning default values across all combinational `always @(*)` and `case` branches.
* Enforced clean coding discipline: non-blocking assignments (`<=`) strictly in sequential blocks, blocking assignments (`=`) in combinational blocks.
* Resolved bit-width mismatches, undriven/multi-driven nets, and combinational feedback loops.

### Step 3: Synthesis & Primitive Mapping Analysis
* Analyzed how Vivado Synthesis compiles behavioral Verilog into physical Artix-7 resources:
  * Register file (`regs[0:31]`) → Distributed LUTRAM (`RAMD32` slices duplicated for dual simultaneous read ports).
  * Control & muxing → `LUT2`–`LUT6` and `MUXF7`/`MUXF8`.
  * Wide arithmetic & combinational division → Hardwired `CARRY4` chains.
* Used a dedicated **synthesis-only debug run** with `-flatten_hierarchy none` (restoring `-flatten_hierarchy rebuilt` afterward) so module boundaries remained intact when isolating timing bottlenecks.

### Step 4: Implementation & Static Timing Analysis (STA)
* Shifted away from visually tracing 300+ gate-level cells in cluttered schematics toward **textual STA report profiling**:
  * Verified clock health (`Clock Path Skew = -0.049 ns`, `Clock Uncertainty = 0.035 ns`).
  * Audited `Logic Levels` primitive distributions, `Logic vs. Route` delay ratios, and high-fanout nets (`fo=149`).
  * Traced `Startpoint → Netlist Resources module prefixes → Endpoint` in chronological `Path (ns)` order to map post-route delays directly back to RTL modules.

---

## 4. Post-Implementation Results (Artix-7 `xc7a35tcpg236-1`)

### Static Timing Analysis (STA) Summary
| Metric | Post-Route Value | Notes |
| :--- | :--- | :--- |
| **Target Clock Period** | `105.000 ns` | Single-cycle baseline constraint |
| **Worst Negative Slack (WNS)** | `+1.872 ns` | Setup timing met |
| **Worst Hold Slack (WHS)** | `[+0.XXX ns]` | Hold timing met |
| **Implied $F_{\max}$** | `~9.70 MHz` | $T_{\min} = 103.128\text{ ns}$ |
| **Critical Path Delay (`Path 1`)** | `102.883 ns` | Logic: `61.767 ns` (~60%) / Route: `41.116 ns` (~40%) |
| **Logic Depth & Fanout** | `321` levels / `42` routes | Max net fanout on path: `149` |
| **Critical Loop** | `ofstage/readwriteport` → `alustage` → `ofstage/readwriteport` | LUTRAM read to ALU to LUTRAM write-back |

<img width="1253" height="276" alt="Timing Summary" src="https://github.com/user-attachments/assets/90479116-6c66-46f2-9aa1-e30c0022f0e8" />


### FPGA Resource Utilization
| Resource | Used | Available (`xc7a35t`) | Utilization (%) |
| :--- | :---: | :---: | :---: |
| **Slice LUTs** | `[XXXX]` | `20,800` | `[XX.X%]` |
| **LUT as Memory (LUTRAM)** | `[XX]` | `9,600` | `[X.X%]` |
| **Slice Registers (FF)** | `[XXX]` | `41,600` | `[X.X%]` |
| **DSP48E1** | `[X]` | `90` | `[X.X%]` |
| **Block RAM (BRAM)** | `[X]` | `50` | `[X.X%]` |
| **Total On-Chip Power** | `[0.XXX W]` | — | From routed power report |

---

## 5. Challenges Faced & Approaches Undertaken

### i. ~103 ns Single-Cycle Critical Path (321 Logic Levels)
* **Problem:** Post-implementation STA failed aggressively at 100 MHz (`10 ns`), with the top setup paths all clustering around `102.1 ns – 102.9 ns` across the 32-bit register-file writeback bus.
* **Root Cause:** Textual STA profiling revealed a massive arithmetic cascade inside `alustage` (e.g., `285 CARRY4` blocks paired with `31 LUT3` muxes on `Path 10`). Synthesizing RV32M division and remainder (`/` and `%`) combinationally forces 32 cascaded subtract-and-compare stages into a single clock cycle, bottlenecking even fast instructions like `ADD` or `XOR`.
* **Solution:** Quantified the exact logic-vs-route breakdown (`60.2%` logic / `39.8%` route), verified clean baseline timing closure at `105 ns` (`+1.872 ns` WNS) for v1.0 functional signoff, and targeted multi-cycle iterative `DIV`/`REM` separation as the primary v2.0 architectural upgrade.

### ii. Flattened Hierarchy Obscuring RTL-to-Gate Traceability
* **Problem:** In default post-implementation reports, cells inside `alustage` were merged and renamed after the destination register file (`alustage/regs_reg_r1_...`), making it difficult to tell which internal ALU operation caused the delay.
* **Root Cause:** Vivado's default `-flatten_hierarchy rebuilt` directive dissolves sub-module walls to optimize across boundaries.
* **Solution:** Adopted a two-pass workflow—running a fast synthesis-only debug pass with `-flatten_hierarchy none` (and temporary `(* dont_touch = "true" *)` probe wires where needed) to make the timing report print exact sub-block names, then restoring `rebuilt` for final optimized implementation.

### iii. Navigating Massive Gate-Level Schematics During Timing Debug
* **Problem:** Attempting to inspect a 321-level path visually in Vivado's Implemented Design schematic resulted in unreadable gate clutter and UI lag.
* **Root Cause:** Gate-level schematics are suited for localized placement/clock checks, not deep unpipelined datapaths.
* **Solution:** Switched to textual STA profiling (`Netlist Resources` module prefixes, chronological `Path (ns)` jumps, and primitive-count signatures) and exported full reports directly into `reports/`.

### iv. Integrating a Single Register File Across `ofstage`, `branchunit`, and `ma` Unit Under Single-Cycle Timing Constraints
- **Problem:** Connecting one unified 32×32-bit register file inside `ofstage` to simultaneously drive the ALU datapath, `branchunit` (branch comparisons and jump targets), and `ma` unit (store data and load writeback) introduced high operand fanout, writeback contention, and tight single-cycle timing pressure.
- **Root Cause:** In a single-cycle core, operands must be read combinationally and broadcast in parallel to multiple functional units within the same clock period, while results from those units must converge back onto a single write port without creating combinational feedback loops, extra read-port overhead, or deep writeback mux delays.
- **Approach Undertaken:** Implemented the register file in `ofstage` with strict **asynchronous dual-read / synchronous single-write** semantics (`x0` hardwired to zero) so Vivado maps it cleanly to distributed LUTRAM (`RAMD32`) rather than bulky flip-flop mux trees. Shared the two read buses cleanly across `alustage`, `branchunit`, and `ma` unit instead of adding extra read ports, and merged writeback sources (ALU result, `ma` unit load data, and `PC+4`) through a shallow writeback multiplexer latched strictly on the rising clock edge—preventing combinational loops while keeping single-cycle routing and setup timing controlled.

---

## 6. Roadmap (v2.0 Architectural Upgrades)

* [ ] Replace combinational `DIV`/`REM` with a **multi-cycle iterative restoring/non-restoring divider FSM** (stalling only on divide instructions) to cut logic depth drastically.
* [ ] Upgrade from single-cycle to a **5-stage pipelined RV32IM core** (`IF → ID → EX → MEM → WB`) with data forwarding and load-use hazard detection, targeting **50–100+ MHz** on Artix-7.
* [ ] Expand verification with self-checking instruction tests and SystemVerilog assertions (SVA).
