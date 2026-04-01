# 32-bit Pipelined RISC Processor — Verilog

A fully implemented and verified 5-stage pipelined RISC processor written in Verilog HDL, supporting a custom 32-bit ISA with hazard detection, forwarding, and stalling logic.

---

## Table of Contents

- [Overview](#overview)
- [Processor Specifications](#processor-specifications)
- [Instruction Set Architecture](#instruction-set-architecture)
- [Pipeline Stages](#pipeline-stages)
- [Hazard Handling](#hazard-handling)
- [Project Structure](#project-structure)
- [How to Run](#how-to-run)
- [Test Cases](#test-cases)

---

## Overview

This project implements a 32-bit pipelined RISC processor from scratch in Verilog. The design starts from a single-cycle architecture and evolves into a full 5-stage pipeline with:

- Complete datapath and control path
- Hazard detection (data, control, structural)
- Forwarding unit
- Stalling logic for load-use and multi-cycle instructions (LDW/SDW)
- Simulation-based verification via a testbench

---

## Processor Specifications

| Feature | Detail |
|---|---|
| Word size | 32 bits |
| Registers | 16 general-purpose registers (R0–R15) |
| R15 | Hardwired to the Program Counter (PC) |
| R14 | Return address register (used by CLL) |
| Memory | Separate instruction and data memory (word-addressable) |
| Instruction memory | 64K × 32-bit ROM, initialized from `InstFile.dat` |
| Data memory | 256 × 32-bit RAM |

---

## Instruction Set Architecture

All instructions share a single 32-bit format:

```
| Opcode[31:26] | Rd[25:22] | Rs[21:18] | Rt[17:14] | Imm[13:0] |
```

- **6-bit opcode**
- **4-bit Rd** — destination register
- **4-bit Rs** — first source register
- **4-bit Rt** — second source register
- **14-bit Imm** — zero-extended for logical ops (ORI), sign-extended otherwise

### Supported Instructions

| Instruction | Operation | Opcode |
|---|---|---|
| `OR Rd, Rs, Rt` | `Rd = Rs \| Rt` | 0 |
| `ADD Rd, Rs, Rt` | `Rd = Rs + Rt` | 1 |
| `SUB Rd, Rs, Rt` | `Rd = Rs - Rt` | 2 |
| `CMP Rd, Rs, Rt` | `Rd = 0/1/-1` (compare) | 3 |
| `ORI Rd, Rs, Imm` | `Rd = Rs \| Imm` | 4 |
| `ADDI Rd, Rs, Imm` | `Rd = Rs + Imm` | 5 |
| `LW Rd, Imm(Rs)` | `Rd = Mem[Rs + Imm]` | 6 |
| `SW Rd, Imm(Rs)` | `Mem[Rs + Imm] = Rd` | 7 |
| `LDW Rd, Imm(Rs)` | Load two consecutive words into Rd, Rd+1 | 8 |
| `SDW Rd, Imm(Rs)` | Store Rd and Rd+1 into two consecutive memory words | 9 |
| `BZ Rs, Label` | Branch if `Rs == 0` | 10 |
| `BGZ Rs, Label` | Branch if `Rs > 0` | 11 |
| `BLZ Rs, Label` | Branch if `Rs < 0` | 12 |
| `JR Rs` | Jump to address in Rs | 13 |
| `J Label` | Unconditional jump | 14 |
| `CLL Label` | Call: jump to label, save return address in R14 | 15 |

> **Note:** `LDW` and `SDW` require an even destination/source register number. An odd register causes an exception.  
> Branch/jump targets: `PC + sign_extend(Imm)`

---

## Pipeline Stages

```
IF  →  ID  →  EX  →  MEM  →  WB
```

| Stage | Description |
|---|---|
| **IF** — Instruction Fetch | Fetches instruction from ROM using PC; increments PC |
| **ID** — Instruction Decode | Reads registers, sign-extends immediate, generates control signals |
| **EX** — Execute | ALU performs arithmetic/logic; forwarding MUXes resolve data hazards |
| **MEM** — Memory Access | Reads/writes data memory for LW, SW, LDW, SDW |
| **WB** — Write Back | Writes result to register file (from ALU or memory) |

### Key Modules

| Module | Purpose |
|---|---|
| `PC` | Program counter with write-enable |
| `Inst_MEM` | 64K instruction ROM |
| `regfile` | 16-register file; reads on posedge, writes on negedge |
| `alu` | Supports OR, ADD, SUB, CMP, branch comparison |
| `signext` | 14-bit sign/zero extension |
| `dataMem` | 256-word data RAM |
| `instraBuffer` | IF/ID pipeline register |
| `AluBuffer` | ID/EX pipeline register |
| `MemoryBuffer` | EX/MEM pipeline register |
| `WBBuffer` | MEM/WB pipeline register |
| `forwarding_unit` | EX and MEM forwarding to ALU inputs |
| `stall_unit_datahazard` | Detects load-use hazards |
| `stall_unit_ldwsdw` | Detects LDW/SDW multi-cycle stalls |
| `mainControl` | Generates all control signals from opcode |
| `PcCtrl` | PC source selection and pipeline flush logic |

---

## Hazard Handling

### Data Hazards — Forwarding

The forwarding unit bypasses results from EX/MEM and MEM/WB stages back to the ALU inputs, eliminating most stalls caused by RAW (read-after-write) hazards.

```
ForwardA: EX_MEM_ALUOut → ALU input A  (if EX_MEM writes to Rs)
          MEM_WB_ALUOut → ALU input A  (if MEM_WB writes to Rs)

ForwardB: same logic for ALU input B (Rt)
```

### Load-Use Hazard — Stalling

When a load (`LW`) is immediately followed by an instruction that reads the loaded register, the pipeline inserts one bubble (NOP):

- PC is frozen
- IF/ID register is frozen
- A NOP is inserted into ID/EX

### LDW / SDW — Structural Stall

`LDW` and `SDW` span two clock cycles. When detected in decode, fetch is stalled for one cycle to allow the second word operation to complete.

### Control Hazards — Flushing

Branches and jumps are resolved in the ID stage. If a branch is taken, the IF/ID register is flushed (kill signal), preventing the fetched instruction from executing.

---

## Project Structure

```
.
├── pipline.v          # Complete Verilog source (processor + testbench)
├── InstFile.dat       # Instruction memory initialization file (hex)
└── README.md
```

> All modules are defined in a single file for portability. The testbench (`tb_pipelinedProcessor`) is included at the bottom of `pipline.v`.

---

## How to Run

### Prerequisites

Any Verilog simulator, for example:
- [ModelSim / Questa](https://www.intel.com/content/www/us/en/software/programmable/quartus-prime/model-sim.html)
- [Icarus Verilog](http://iverilog.icarus.com/) (free, open-source)
- [Vivado Simulator](https://www.xilinx.com/products/design-tools/vivado.html)

### Steps

1. **Clone the repo**
   ```bash
   git clone https://github.com/<your-username>/<repo-name>.git
   cd <repo-name>
   ```

2. **Create your instruction file**  
   Write your test program in hex format and save it as `InstFile.dat` in the same directory. Each line is one 32-bit instruction in hex.

   Example (`InstFile.dat`):
   ```
   0419C000   // ADD R0, R6, R7
   0019C000   // OR  R0, R6, R7
   18000002   // LW  R0, 2(R0)
   ```

3. **Compile and simulate (Icarus Verilog)**
   ```bash
   iverilog -o processor pipline.v
   vvp processor
   ```

4. **View waveforms (optional)**
   Add `$dumpfile` and `$dumpvars` to the testbench, then open the `.vcd` in GTKWave:
   ```bash
   gtkwave dump.vcd
   ```

---

## Test Cases

The following instructions were verified through simulation:

| # | Instruction | Machine Code | Result |
|---|---|---|---|
| 1 | `ADD R0, R6, R7` | `0419C000` | R0 = 26 (12+14) |
| 2 | `OR R0, R6, R7` | `019C000` | R0 = 14 |
| 3 | `SUB R0, R6, R7` | `819C000` | R0 = 0xFFFFFFFF (-2) |
| 4 | `CMP R0, R6, R7` | `C19C000` | R0 = -1 (R6 < R7) |
| 5 | `ORI R0, R6, 0x3FFF` | `1019FFFF` | R0 = 0x3FFF |
| 6 | `ADDI R0, R6, 1` | `1419C001` | R0 = 13 |
| 7 | `LW R0, 2(R0)` | `18000002` | R0 = Mem[2] = 7 |
| 8 | `BZ R0, 4` | `28040004` | Branch taken (R0==0), flush |
| 9 | `BGZ R6, 4` | `2C180004` | Branch taken (R6=12>0) |
| 10 | `BLZ R0, 4` | `30180004` | Branch logic verified |
| 11 | `JR R3` | `340C0000` | PC ← R3 = 4 |
| 12 | `J 3` | `38000003` | PC ← PC + 3 |
| 13 | `CLL 3` | `3C000003` | R14 ← PC+1, PC ← PC+3 |

Initial register state used in tests: `R6 = 12`, `R7 = 14`, `R3 = 4`. Memory initialized with `Mem[2] = 7`, `Mem[3] = 8`.
