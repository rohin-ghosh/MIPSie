## modular-mips-core

Minimal, interview-friendly MIPS-style core written in Verilog.

This repo contains:
- **Single-cycle core**: `cpu_singlecycle` (easy to understand, good for basic datapath discussion).
- **5-stage pipeline core**: `cpu_pipeline` (IF/ID/EX/MEM/WB) with simple hazard handling.
- **Simulation infra**: iverilog + GTKWave flow, small hand-written program, basic assertions.

See sections below for:
- **Supported instructions**
- **Memory model**
- **Hazard handling in the pipeline**
- **How to run simulations and inspect waveforms**
- **Known limitations / TODOs**

---

## Supported instructions (MIPS32 encodings)

All instructions use standard MIPS32 encodings.

- **R-type**
  - **add**: `add rd, rs, rt` – `rd = rs + rt`
  - **sub**: `sub rd, rs, rt` – `rd = rs - rt`
  - **and**: `and rd, rs, rt` – `rd = rs & rt`
  - **or**:  `or  rd, rs, rt` – `rd = rs | rt`
  - **slt**: `slt rd, rs, rt` – `rd = (rs < rt) ? 1 : 0` (signed compare)

- **I-type**
  - **addi**: `addi rt, rs, imm16` – `rt = rs + signext(imm16)`
  - **lw**:   `lw   rt, offset(rs)` – load word
  - **sw**:   `sw   rt, offset(rs)` – store word
  - **beq**:  `beq  rs, rt, offset` – if `rs == rt` then branch

- **NOP**
  - Treated as either:
    - Instruction word `0x00000000`, or
    - `sll $0,$0,0` (the canonical MIPS NOP).

**Registers**
- 32 registers: `$0`–`$31`
- `$0` is **hard-wired to 0** in the regfile.

---

## Memory model

- **Addressing**
  - Memory is **byte-addressed**.
  - Each instruction is 32 bits, stored at word-aligned addresses.
  - **PC increments by 4** each instruction.
  - Branch target: \\( \text{PC+4} + (\text{signext(imm16)} << 2) \\).

- **Instruction memory (`imem`)**
  - Simple read-only memory.
  - Addressed by **byte address**. Internally, word index = `addr[31:2]`.
  - Initialized from a hex/mem file using `$readmemh`.
  - Testbenches use `programs/prog_basic.mem`.

- **Data memory (`dmem`)**
  - Simple synchronous write / asynchronous read memory for `lw` / `sw`.
  - Also addressed by **byte address**, word index = `addr[31:2]`.
  - Can optionally be initialized from `programs/data_init.mem` (if present).

---

## Hazard handling (pipelined core)

The **single-cycle core** has no hazards (everything happens in one long cycle).

The **5-stage pipeline** (`cpu_pipeline`) implements:

- **Forwarding / bypassing**
  - For ALU-ALU dependencies.
  - Forward from:
    - EX/MEM stage back to EX inputs.
    - MEM/WB stage back to EX inputs.
  - Controlled by `forwarding_unit`.

- **Load-use hazard stall**
  - If the instruction in EX is a `lw` and its destination register is used as a source by the instruction in ID:
    - **Stall PC** and **IF/ID** pipeline register for 1 cycle.
    - Insert a **bubble** (NOP) into ID/EX (controlled by `hazard_unit`).

- **Control hazard (beq)**
  - Branches are resolved in the **EX** stage.
  - On **taken branch**:
    - Flush IF/ID register.
    - Turn the instruction in ID/EX into a bubble (NOP).
  - Simple behavior: fetch is redirected to the branch target; no branch prediction.

**What works well**
- Straight-line code with ALU ops and loads/stores.
- Back-to-back ALU ops with dependencies (thanks to forwarding).
- Single-cycle load-use stalls.
- Simple `beq` loops.

**What is *not* handled**
- No support for:
  - Jumps, jump-register, or other branch types.
  - Exceptions, misaligned accesses, or other faults.
  - Caches, MMU, or virtual memory.

---

## Repo layout

- **`rtl/`**
  - `alu.v` – ALU for R-type ops, zero flag.
  - `regfile.v` – 2-read/1-write register file, `$0` hard-wired to 0.
  - `control.v` – Main control unit for opcode.
  - `alu_control.v` – Funct field decoder for ALU control.
  - `imem.v` – Instruction memory (ROM-style).
  - `dmem.v` – Data memory.
  - `cpu_singlecycle.v` – Single-cycle CPU.
  - **`rtl/pipeline/`**
    - `if_id.v`, `id_ex.v`, `ex_mem.v`, `mem_wb.v` – pipeline registers.
    - `hazard_unit.v` – stall + flush control.
    - `forwarding_unit.v` – ALU forwarding paths.
    - `cpu_pipeline.v` – Top-level pipelined CPU.

- **`sim/`**
  - `tb_singlecycle.v` – Single-cycle CPU testbench.
  - `tb_pipeline.v` – Pipelined CPU testbench.

- **`programs/`**
  - `prog_basic.mem` – Small program (add/addi, lw/sw, beq loop).
  - `data_init.mem` – Optional data memory initialization.

- **`scripts/`**
  - `encode.py` – Tiny helper for turning a pseudo-assembly like text into hex words.

- **Top level**
  - `Makefile` – Simulation and waveform targets.
  - `README.md` – This file.

---

## How to run simulations

Prereqs:
- **iverilog** and **vvp** installed.
- Optionally **GTKWave** for waveform viewing.

From the repo root:

- **Single-cycle CPU simulation**
  - Build + run + dump VCD:
    - `make sim_single`
  - Open waveform (if `gtkwave` is installed):
    - `make wave_single`
  - Outputs: `sim/out_single.vcd`

- **Pipelined CPU simulation**
  - Build + run + dump VCD:
    - `make sim_pipe`
  - Open waveform:
    - `make wave_pipe`
  - Outputs: `sim/out_pipe.vcd`

Both testbenches:
- Load `programs/prog_basic.mem` into instruction memory.
- Run for a fixed number of cycles.
- Check a few end-of-test assertions (registers and/or memory).
- Print a small amount of trace info (PC, instruction, and some regs).

---

## Known limitations / TODOs

- Only a **small MIPS subset** is implemented.
- No real assembler; `encode.py` is intentionally tiny and not robust.
- Only **word-aligned** loads/stores are expected; misaligned behavior is undefined.
- No support for:
  - Delayed branches.
  - System calls, exceptions, interrupts.
  - Multiply/divide, shifts (other than using the NOP encoding), or other ALU ops.
- Performance is not the goal; clarity and interview-readability are.


