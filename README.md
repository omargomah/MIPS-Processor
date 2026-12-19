<div align="center">

# ⚙️ MIPS 32-bit 5-Stage Pipelined Processor (VHDL)

**A 5-stage pipelined MIPS CPU written in structural VHDL, with data forwarding, load-use stall detection, and branch resolution in the Decode stage.**

![Language](https://img.shields.io/badge/Language-VHDL-blue)
![Simulator](https://img.shields.io/badge/Simulator-ModelSim%20SE--64%2010.7-orange)
![Architecture](https://img.shields.io/badge/ISA-MIPS32%20subset-green)
![Pipeline](https://img.shields.io/badge/Pipeline-5%20stages-purple)
![Status](https://img.shields.io/badge/Status-Working%20%7C%20Extending-yellow)

*Computer Organization course final project · Faculty of Engineering, Benha University*
*Supervised by **Dr. Radwa Tawfeek***

</div>

---

## 📑 Table of Contents

1. [Overview](#-overview)
2. [Key Features](#-key-features)
3. [Architecture](#-architecture)
4. [Pipeline Stages](#-pipeline-stages)
5. [Pipeline Register Layout](#-pipeline-register-layout)
6. [Hazard Handling](#-hazard-handling)
7. [Supported Instructions](#-supported-instructions)
8. [Control Unit & ALU Control](#-control-unit--alu-control)
9. [Memory & Register File](#-memory--register-file)
10. [Test Program & Expected Results](#-test-program--expected-results)
11. [Repository Structure](#-repository-structure)
12. [Getting Started (ModelSim)](#-getting-started-modelsim)
13. [Known Limitations](#-known-limitations)
14. [Roadmap](#-roadmap)
15. [Team](#-team)
16. [Acknowledgements](#-acknowledgements)

---

## 📌 Overview

This repository contains a **32-bit MIPS processor** implemented in **VHDL**, built in two versions:

| Version | File | Description |
|---|---|---|
| **Single-cycle** | `Mips_single_cycle.vhd` | Reference design: every instruction finishes in one clock cycle. |
| **5-stage pipeline** | `Mips_processor_Pibline.vhd` | The main design: IF → ID → EX → MEM → WB, with hazard handling. |

The pipelined design overlaps instruction execution so that, in the ideal case, one instruction completes every clock cycle. To keep results correct while instructions overlap, it includes a **Forwarding Unit**, a **Hazard Detection Unit** (load-use stalls), and an **Equality Comparator in the Decode stage** that resolves `beq` early.

The design was simulated and verified in **ModelSim SE-64 10.7**.

---

## ✨ Key Features

- **5-stage pipeline** — Instruction Fetch, Instruction Decode, Execute, Memory, Write Back.
- **Four pipeline registers** — `IF/ID` (64 bits), `ID/EX` (121 bits), `EX/MEM` (73 bits), `MEM/WB` (71 bits).
- **Full data forwarding** — EX/MEM → EX and MEM/WB → EX for both ALU operands, with EX/MEM taking priority.
- **Load-use hazard detection** — freezes the PC and `IF/ID` and injects a bubble (all control signals zeroed) into `ID/EX`.
- **Early branch resolution** — `beq` is compared in the ID stage with a dedicated 32-bit equality comparator, and the branch target is computed in ID (`PC+4 + (offset << 2)`), so branches use a static **predict-not-taken** policy.
- **Jump support** — `j` target is built in ID as `PC+4[31:28] & (target << 2)`.
- **Byte-addressable, big-endian memories** for instructions and data (256 bytes each).
- **Pre-initialized register file** so test programs produce predictable results.
- **Ready-made ModelSim wave script** that groups every important signal by stage.

---

## 🏗️ Architecture

### Pipelined datapath

![MIPS Pipeline Structure](Mips_Pipeline_Structure.jpeg)

### Single-cycle datapath (reference)

![MIPS Single-Cycle Structure](Mips_SingleCycle_Structure.png)

### Top-level entity

```vhdl
entity Mips_Processor_Pipline is
  port (
    CLK : in std_logic
  );
end Mips_Processor_Pipline;
```

The processor has a single input, the clock. The program is stored in the instruction memory's initial contents, and the register file starts with preset values, so the CPU runs on its own as soon as the clock toggles.

### Components used

| Component | File | Role |
|---|---|---|
| `PC` | `PC.vhd` | 32-bit program counter, updates on the rising edge. |
| `instruction_momery_new` | `instruction_memory_new.vhd` | 256-byte big-endian instruction ROM (holds the test program). |
| `Adder` | `Adder.vhd` | 32-bit adder (PC + 4 and branch target). |
| `Mux` | `Mux.vhd` | 32-bit 2-to-1 multiplexer. |
| `Mux_5` | `Mux_5.vhd` | 5-bit 2-to-1 mux (selects `rt` or `rd` as destination). |
| `Mux_4_1` | `MuX_4_1.vhd` | 32-bit 4-to-1 mux used for forwarding. |
| `Mux_Stall_Or_Continue` | `Mux_Stall_or_continue.vhd` | Zeroes the 10 control bits to insert a bubble. |
| `IF_ID_StateRegister` | `IF_ID_StateRegister.vhd` | IF/ID pipeline register with write-enable (for stalls). |
| `ID_EX_StateRegister` | `ID_EX_StateRegister.vhd` | ID/EX pipeline register. |
| `EX_MEM_StateRegister` | `EX_MEM_StateRegister.vhd` | EX/MEM pipeline register. |
| `MEM_WB_StateRegister` | `MEM_WB_StateRegister.vhd` | MEM/WB pipeline register. |
| `reg_file` | `reg_file_new.vhd` | 32 × 32-bit register file, 2 read ports, 1 write port. |
| `Control_Unit` | `Control_Unit.vhd` | Main decoder (opcode → control signals). |
| `ALU_Control_unit` | `ALU_Control.vhd` | Decodes `ALUOp` + `funct` into a 4-bit ALU operation. |
| `ALU` | `ALU_old.vhd` | 32-bit ALU: add, sub, and, or, slt, plus zero flag. |
| `Equality_Comparator` | `Compartor.vhd` | Compares two registers in ID for `beq`. |
| `Hazard_detection` | `Hazard_detection.vhd` | Detects load-use hazards and generates stall signals. |
| `Forwarding_unit` | `Forwarding_Unit.vhd` | Chooses the correct source for each ALU operand. |
| `SIGN_EXTEND` | `SIGN_EXTEND.vhd` | 16-bit → 32-bit sign extension. |
| `SHIFT` | `SHIFT.vhd` | Shift left by 2 (branch offset). |
| `Jump_Shift` | `Jump_Shift.vhd` | 26-bit → 28-bit shift left by 2 (jump target). |
| `data_mem` | `d_mem_new.vhd` | 256-byte big-endian data RAM. |

---

## 🔄 Pipeline Stages

### 1️⃣ IF — Instruction Fetch
- The PC drives the instruction memory, which returns a 32-bit instruction.
- An adder computes `PC + 4`.
- Two muxes choose the next PC:
  1. `PC + 4` or the **branch target** (selected by `Branch AND Comparator_Output`).
  2. That result or the **jump address** (selected by `Jump`).
- The PC clock is gated (`newClk = CLK AND pcwrite`) so the PC freezes during a stall.
- `PC + 4` and the instruction are stored in `IF/ID`.

### 2️⃣ ID — Instruction Decode
- The register file reads `rs` (bits 25–21) and `rt` (bits 20–16).
- The **Control Unit** decodes the opcode (bits 31–26).
- The **Equality Comparator** checks `ReadData1 == ReadData2` for `beq`.
- The 16-bit immediate is sign-extended, shifted left by 2, and added to `PC + 4` to form the branch target.
- The jump address is formed as `PC+4[31:28] & (instr[25:0] << 2)`.
- The **Hazard Detection Unit** checks for a load-use hazard; if found, the control bits are replaced with zeros (bubble).
- Control signals, register values, sign-extended immediate, and `rs`/`rt`/`rd` are stored in `ID/EX`.

### 3️⃣ EX — Execute
- The **Forwarding Unit** selects each ALU operand from the register file, the EX/MEM ALU result, or the MEM/WB write-back value.
- The `ALUSrc` mux picks either the forwarded `rt` value or the sign-extended immediate.
- The **ALU Control** decodes `ALUOp` and the `funct` field; the ALU computes the result.
- The `RegDst` mux picks `rt` or `rd` as the destination register.
- Results are stored in `EX/MEM`.

### 4️⃣ MEM — Memory Access
- `lw` reads the data memory; `sw` writes the forwarded `rt` value to it.
- The EX/MEM ALU result and destination register are also sent back to the Forwarding Unit.
- Results are stored in `MEM/WB`.

### 5️⃣ WB — Write Back
- The `MemtoReg` mux chooses between the memory data and the ALU result.
- The chosen value is written to the register file when `RegWrite` is set.
- The same value is fed back to the forwarding muxes in EX.

---

## 🧱 Pipeline Register Layout

Signals are concatenated in the same top-to-bottom order as the datapath diagram (also documented in `State_register_format.txt`).

### IF/ID — 64 bits
| Bits | Field |
|---|---|
| 63–32 | PC + 4 |
| 31–0 | Instruction |

### ID/EX — 121 bits
| Bits | Field |
|---|---|
| 120 | RegDst |
| 119 | Jump |
| 118 | Branch |
| 117 | MemRead |
| 116 | MemtoReg |
| 115–114 | ALUOp |
| 113 | MemWrite |
| 112 | ALUSrc |
| 111 | RegWrite |
| 110–79 | Operand 1 (Read Data 1 / `rs` value) |
| 78–47 | Operand 2 (Read Data 2 / `rt` value) |
| 46–15 | Sign-extended offset |
| 14–10 | `rs` |
| 9–5 | `rt` |
| 4–0 | `rd` |

### EX/MEM — 73 bits
| Bits | Field |
|---|---|
| 72 | RegWrite |
| 71 | MemtoReg |
| 70 | MemRead |
| 69 | MemWrite |
| 68–37 | ALU result |
| 36–5 | Write data for `sw` |
| 4–0 | Destination register (`rt` or `rd`) |

### MEM/WB — 71 bits
| Bits | Field |
|---|---|
| 70 | RegWrite |
| 69 | MemtoReg |
| 68–37 | Memory output |
| 36–5 | ALU result |
| 4–0 | Destination register (`rt` or `rd`) |

---

## 🛡️ Hazard Handling

### Data hazards — Forwarding Unit
The Forwarding Unit compares the source registers of the instruction in EX (`rs`, `rt` from `ID/EX`) with the destination registers of the two instructions ahead of it.

| Select | Source | Condition |
|---|---|---|
| `00` | Register file (no forwarding) | Default |
| `10` | EX/MEM ALU result | `EX/MEM.RegWrite = 1` and `EX/MEM.Rd ≠ 0` and `EX/MEM.Rd = ID/EX.Rs` (or `Rt`) |
| `01` | MEM/WB write-back value | `MEM/WB.RegWrite = 1` and `MEM/WB.Rd ≠ 0` and `MEM/WB.Rd = ID/EX.Rs` (or `Rt`), **only if** the EX/MEM case did not match |

EX/MEM is checked first, so the most recent value always wins. Writes to `$zero` are never forwarded.

### Load-use hazard — Hazard Detection Unit
A value loaded by `lw` is not ready until the end of MEM, so forwarding alone cannot help the very next instruction. The unit detects:

```
if ID/EX.MemRead = 1 and (ID/EX.Rt = IF/ID.Rs or ID/EX.Rt = IF/ID.Rt) then stall
```

When a stall is needed it:
1. Sets `pcwrite = 0` → the PC clock is gated and the PC holds its value.
2. Sets `IF/ID_Write = 0` → `IF/ID` holds the same instruction.
3. Sets `id_ex_mux_sel = 1` → all 10 control bits entering `ID/EX` become `0`, inserting a bubble (NOP).

After one stall cycle, the loaded value is forwarded from MEM/WB.

### Control hazards — Branches and jumps
- `beq` is resolved in **ID** using the Equality Comparator, so the branch decision and target are known after only one cycle.
- The processor uses a static **predict-not-taken** policy: it keeps fetching `PC + 4` until the branch is resolved.
- `j` is also handled in ID, where the jump target is computed and selected by the next-PC mux.

---

## 📜 Supported Instructions

### Instruction formats
```
R-type:  | opcode (6) | rs (5) | rt (5) | rd (5) | shamt (5) | funct (6) |
I-type:  | opcode (6) | rs (5) | rt (5) |        immediate (16)         |
J-type:  | opcode (6) |                 address (26)                    |
```

### Implemented instructions

| Instruction | Type | Opcode | Funct | Operation |
|---|---|---|---|---|
| `add rd, rs, rt` | R | `000000` | `100000` | `rd = rs + rt` |
| `sub rd, rs, rt` | R | `000000` | `100010` | `rd = rs - rt` |
| `and rd, rs, rt` | R | `000000` | `100100` | `rd = rs & rt` |
| `or rd, rs, rt` | R | `000000` | `100101` | `rd = rs \| rt` |
| `slt rd, rs, rt` | R | `000000` | `101010` | `rd = (rs < rt) ? 1 : 0` |
| `lw rt, offset(rs)` | I | `100011` | — | `rt = MEM[rs + offset]` |
| `sw rt, offset(rs)` | I | `101011` | — | `MEM[rs + offset] = rt` |
| `beq rs, rt, offset` | I | `000100` | — | `if (rs == rt) PC = PC + 4 + (offset << 2)` |
| `j target` | J | `000010` | — | `PC = PC+4[31:28] & (target << 2)` |

---

## 🎛️ Control Unit & ALU Control

### Main Control Unit (`Control_Unit.vhd`)

| Instr | RegDst | ALUSrc | MemtoReg | RegWrite | MemRead | MemWrite | Branch | Jump | ALUOp |
|---|---|---|---|---|---|---|---|---|---|
| R-type | 1 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | `10` |
| `lw` | 0 | 1 | 1 | 1 | 1 | 0 | 0 | 0 | `00` |
| `sw` | X | 1 | X | 0 | 0 | 1 | 0 | 0 | `00` |
| `beq` | X | 0 | X | 0 | 0 | 0 | 1 | 0 | `01` |
| `j` | X | X | X | 0 | 0 | 0 | 0 | 1 | `XX` |

### ALU Control (`ALU_Control.vhd`)

| ALUOp | Funct | ALU Control | Operation |
|---|---|---|---|
| `00` | — | `0010` | add (`lw` / `sw` address) |
| `01` | — | `0110` | subtract (`beq`) |
| `10` | `100000` | `0010` | add |
| `10` | `100010` | `0110` | sub |
| `10` | `100100` | `0000` | and |
| `10` | `100101` | `0001` | or |
| `10` | `101010` | `0111` | slt |

The ALU also outputs a `zero_flag` that is `1` when the result is zero.

---

## 💾 Memory & Register File

### Instruction memory (`instruction_memory_new.vhd`)
- 256 bytes, **byte-addressable**, **big-endian** (byte 0 holds bits 31–24).
- Asynchronous read: a 32-bit word is assembled from 4 consecutive bytes at the PC address.
- The test program is written directly into the memory's initial values.

### Data memory (`d_mem_new.vhd`)
- 256 bytes, byte-addressable, big-endian; uses the low 8 bits of the address.
- Reads when `MemRead = 1`; writes on the rising clock edge when `MemWrite = 1`.
- Starts with all bytes set to `0x00`.

### Register file (`reg_file_new.vhd`)
- 32 registers × 32 bits, 2 asynchronous read ports, 1 write port that writes on the rising edge.
- Registers start with preset values (also listed in `Registers_Initial_Value.txt`):

| Register | Index | Initial value | | Register | Index | Initial value |
|---|---|---|---|---|---|---|
| `$zero` | 0 | `0x00000000` | | `$s0` | 16 | `0x00002000` |
| `$at` | 1 | `0x0000000F` | | `$s1` | 17 | `0x00002001` |
| `$v0` | 2 | `0x00000002` | | `$s2` | 18 | `0x00002002` |
| `$v1` | 3 | `0x00000003` | | `$s3` | 19 | `0x00002003` |
| `$a0` | 4 | `0x0000000A` | | `$s4` | 20 | `0x00002004` |
| `$a1` | 5 | `0x0000000B` | | `$s5` | 21 | `0x00002005` |
| `$a2` | 6 | `0x0000000C` | | `$s6` | 22 | `0x00002006` |
| `$a3` | 7 | `0x0000000D` | | `$s7` | 23 | `0x00002007` |
| `$t0` | 8 | `0x00000100` | | `$t8` | 24 | `0x00000018` |
| `$t1` | 9 | `0x00000101` | | `$t9` | 25 | `0x00000019` |
| `$t2` | 10 | `0x00000102` | | `$k0` | 26 | `0x0000001A` |
| `$t3` | 11 | `0x00000103` | | `$k1` | 27 | `0x0000001B` |
| `$t4` | 12 | `0x00000104` | | `$gp` | 28 | `0x10008000` |
| `$t5` | 13 | `0x00000105` | | `$sp` | 29 | `0x7FFFEE00` |
| `$t6` | 14 | `0x00000106` | | `$fp` | 30 | `0x0000001E` |
| `$t7` | 15 | `0x00000107` | | `$ra` | 31 | `0x00400004` |

---

## 🧪 Test Program & Expected Results

The program below is preloaded into instruction memory (see `Instruction_That_Excute.txt`). It is designed to exercise forwarding from both EX/MEM and MEM/WB, and a not-taken branch.

| Addr | Instruction | Machine code | Computation (hex) | Expected result | Hazard exercised |
|---|---|---|---|---|---|
| 0 | `and $t2, $t1, $t0` | `0x01285024` | `0x101 & 0x100` | `$t2 = 0x100` | — |
| 4 | `or $t5, $t2, $t3` | `0x014B6825` | `0x100 \| 0x103` | `$t5 = 0x103` | `$t2` forwarded from EX/MEM |
| 8 | `add $t2, $t5, $t0` | `0x01A85020` | `0x103 + 0x100` | `$t2 = 0x203` | `$t5` forwarded from EX/MEM |
| 12 | `sub $t2, $t1, $t0` | `0x01285022` | `0x101 - 0x100` | `$t2 = 0x001` | — |
| 16 | `beq $s0, $s1, -3` | `0x1211FFFD` | `0x2000 == 0x2001`? | **Not taken** (target would be `8`) | Branch resolved in ID |
| 20 | `and $t0, $t1, $t0` | `0x01284024` | `0x101 & 0x100` | `$t0 = 0x100` | — |
| 24 | `add $t2, $t1, $t0` | `0x01285020` | `0x101 + 0x100` | `$t2 = 0x201` | `$t0` forwarded from EX/MEM |
| 28 | `sub $t2, $t1, $t0` | `0x01285022` | `0x101 - 0x100` | `$t2 = 0x001` | `$t0` forwarded from MEM/WB |
| 32 | `slt $t0, $t1, $t1` | `0x0129402A` | `0x101 < 0x101`? | `$t0 = 0x000` | — |
| 36 | `nop` | `0x00000000` | — | — | — |

**What to check in the wave window**
- `Sel_MUX_RS` / `Sel_MUX_RT` show `10` (EX/MEM forward) and `01` (MEM/WB forward) on the cycles listed above.
- `Branch_flag` stays `0` for the `beq` at address 16, so the PC continues to 20.
- `MuxMemToRegOut` shows each expected result as it is written back.

### Writing your own program
1. Encode each instruction to 32-bit binary.
2. Split it into 4 bytes and place them in `instruction_memory_new.vhd` in big-endian order (most significant byte first).
3. Recompile and rerun the simulation.

---

## 📁 Repository Structure

```
MIPS-Processor/
├── Mips_processor_Pibline.vhd          # ⭐ Top-level 5-stage pipelined processor
├── Mips_single_cycle.vhd               # Single-cycle reference processor
│
├── # Pipeline registers
├── IF_ID_StateRegister.vhd
├── ID_EX_StateRegister.vhd
├── EX_MEM_StateRegister.vhd
├── MEM_WB_StateRegister.vhd
│
├── # Hazard handling
├── Hazard_detection.vhd                # Load-use stall detection
├── Forwarding_Unit.vhd                 # EX/MEM & MEM/WB forwarding
├── Mux_Stall_or_continue.vhd           # Bubble insertion
├── Compartor.vhd                       # Equality comparator for beq (in ID)
│
├── # Control
├── Control_Unit.vhd
├── ALU_Control.vhd
│
├── # Datapath components
├── ALU_old.vhd                         # ALU
├── Adder.vhd
├── PC.vhd
├── SIGN_EXTEND.vhd
├── SHIFT.vhd
├── Jump_Shift.vhd
├── Mux.vhd                             # 32-bit 2:1
├── Mux_5.vhd                           # 5-bit 2:1
├── Mux_2_1_for_3bit.vhd                # 3-bit 2:1
├── MuX_4_1.vhd                         # 32-bit 4:1 (forwarding)
├── Decode_statge.vhd                   # Decode stage module
│
├── # Memories
├── instruction_memory_new.vhd          # Instruction memory (test program)
├── d_mem_new.vhd                       # Data memory
├── reg_file_new.vhd                    # Register file (pre-initialized)
│
├── # Documentation & helpers
├── Instruction_That_Excute.txt         # Test program + expected results
├── Registers_Initial_Value.txt         # Initial register values
├── State_register_format.txt           # Bit layout of every pipeline register
├── Code_To_Adjust_Signal_In_Simulation.txt  # ModelSim wave-window script
├── Mips_Pipeline_Structure.jpeg        # Pipelined datapath diagram
├── Mips_SingleCycle_Structure.png      # Single-cycle datapath diagram
│
├── # ModelSim project
├── Mips_Project.mpf
├── Mips_Project.cr.mti
└── work/                               # ModelSim compiled library
```

---

## 🚀 Getting Started (ModelSim)

### Requirements
- **ModelSim SE-64 10.7** (other ModelSim / Questa versions should also work)
- Git (optional, for cloning)

### 1. Clone the repository
```bash
git clone https://github.com/omargomah/MIPS-Processor.git
cd MIPS-Processor
```

### 2. Open or create the project
- **Option A:** Open `Mips_Project.mpf` in ModelSim (**File → Open → Project**).
- **Option B:** Create a new project and add all `.vhd` files from the repository root.

### 3. Compile
Use **Compile → Compile All**. If ModelSim reports a missing component, compile again — it will resolve the order automatically after the first pass. Or from the transcript:
```tcl
vlib work
vcom *.vhd
```

### 4. Start the simulation
```tcl
vsim work.mips_processor_pipline
```

### 5. Load the wave layout
```tcl
do Code_To_Adjust_Signal_In_Simulation.txt
```
This opens the wave window and adds signals in labelled groups: global control, hazard & stall, then one section per stage (Fetch, Decode, Execute, Memory, Write Back) plus every pipeline register.

### 6. Drive the clock and run
```tcl
force -freeze /mips_processor_pipline/CLK 0 0, 1 {50 ns} -r 100ns
run 1500 ns
```
The processor fetches from address `0` and runs the preloaded program. Compare the write-back values with the [expected results](#-test-program--expected-results).

---

## ⚠️ Known Limitations

These are behaviours of the current code that are worth knowing when writing new test programs:

- **No flush on taken branch or jump.** The instruction fetched right after a taken `beq` or `j` is not cancelled, so it still executes (similar to a branch delay slot).
- **No forwarding into ID for `beq`.** The comparator reads the register file directly, so a `beq` that depends on a result from one of the previous instructions may compare stale values. Insert independent instructions or NOPs between them.
- **Register file writes on the clock edge, reads asynchronously.** An instruction in ID reads the old value of a register being written in WB that same cycle (there is no write-first behaviour).
- **`slt` compares unsigned values** because the ALU uses `IEEE.STD_LOGIC_UNSIGNED`.
- **Shift instructions (`sll`, `srl`) and `addi` are not decoded** by the current Control Unit and ALU.
- **Small memories:** 256 bytes for instructions and 256 bytes for data.

---

## 🗺️ Roadmap

- [x] Single-cycle MIPS processor
- [x] 5-stage pipeline with 4 pipeline registers
- [x] Forwarding Unit (EX/MEM and MEM/WB)
- [x] Load-use Hazard Detection with stall and bubble
- [x] Early branch resolution in ID (predict-not-taken)
- [x] `j` instruction
- [ ] `jal` (Jump and Link) and `jr` (Jump Register) — in progress
- [ ] `addi`, `sll`, `srl`
- [ ] IF/ID flush on taken branches and jumps
- [ ] Forwarding / stalling for branch operands in ID
- [ ] Wider verification of branch behaviour with complex branching programs
- [ ] Self-checking VHDL testbench

---

## 👥 Team

| Member | GitHub |
|---|---|
| Omar Gomaa | [@omargomah](https://github.com/omargomah) |
| Abdoo Badran | [@abdoo-badran](https://github.com/abdoo-badran) |
| Abdullah Saied | [@AbdullahSaied52](https://github.com/AbdullahSaied52) |
| Essam | [@essam1234567890](https://github.com/essam1234567890) |
| Omar Khaled | [@omarr-khaled](https://github.com/omarr-khaled) |

---

## 🙏 Acknowledgements

- **Dr. Radwa Tawfeek** — course supervisor, Computer Organization.
- **Faculty of Engineering, Benha University.**
- Datapath design follows the classic MIPS pipeline described in *Computer Organization and Design* by Patterson & Hennessy.

---

<div align="center">

⭐ If this project helped you understand pipelining, consider giving it a star!

</div>
