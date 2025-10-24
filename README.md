# Simple single-cycle RISC-V CPU (Computer Orginization Course Project)

## What is here
- `top.v` — top-level wrapper that instantiates the CPU, instruction memory and data memory.
- `riscv_single.v` — the single-cycle RISC-V CPU (controller + datapath).
- `controller.v` — control logic that delegates to `maindec.v` and `aludec.v`.
- `maindec.v` — main opcode decoder (generate control vector).
- `aludec.v` — ALU decoder (maps funct3/funct7 to ALU operations).
- `datapath.v` — datapath: PC register, register file, ALU, immediates and muxes.
- `regfile.v` — 32x32 register file (x0 hardwired zero).
- `alu.v` — small ALU (add, sub, and, or, slt).
- `adder.v` — simple 32-bit adder used for PC arithmetic.
- `extend.v` — immediate extraction/extension (I/S/B/J types supported).
- `imem.v` — instruction memory (preloaded from `instr.txt`).
- `dmem.v` — data memory (preloaded from `data.mem`).
- `mux2.v`, `mux3.v` — small parameterized multiplexers.
- `flopr.v`, `flopenr.v` — small flip-flop modules (reset and enable variants).
- `testbench.v` — a testbench that instantiates `top` and dumps `waveform.vcd`.
- `main.asm` — example RISC-V assembly program (simple loop/counter example).
- `instr.txt` — (not changed) instruction hex words used by `imem.v`.
- `data.mem` — (not changed) initial contents for `dmem.v`.
- `run_output.txt` — captured textual output/log from a run (renamed from original file).

## Quick simulation (Linux)
This was built for a simulator such as Icarus Verilog. To simulate and inspect waveforms:

1. Ensure `instr.txt` and `data.mem` are present in the same directory.
2. Compile & run:

```bash
iverilog -g2005 -o sim *.v testbench.v
vvp sim
```

3. Open waveform:

```bash
gtkwave waveform.vcd
```

Notes:
- The instruction memory (`imem.v`) expects `instr.txt` in hex words (one 32-bit word per line, little-endian word order matching the original project). If you edit `main.asm` you must assemble it and produce `instr.txt` in the expected format (a separate RISC-V assembler / objdump or a small conversion script is required).
- `dmem.v` uses `$readmemh("data.mem", RAM, 0)` — keep `data.mem` in hex (32-bit words) if you want initial data.

## How the CPU works (high level)
- `top.v` connects `riscv_single` (CPU) to `imem` and `dmem`.
- `riscv_single.v` wires `controller` and `datapath` together.
- `controller` calls `maindec` to decode the opcode into control signals and `aludec` to map funct3/funct7 to a 3-bit ALU control.
- `datapath` holds the PC (32-bit flopr), does PC+4/branch target computation with two `adder` instances, reads the register file, sign-extends immediates with `extend`, selects ALU operands via `mux2`, executes the ALU and chooses the write-back source via `mux3`.

## Interfaces (important signals)
- Top-level CPU ports: clock/reset, PC (output), Instr (input), MemWrite, ALUResult, WriteData, ReadData.
- Memory interfaces: `imem(a) -> rd` (read-only), `dmem(clk,we,a,wd) -> rd` (read/write).

## Known assumptions & potential issues
- This is a teaching example — control & datapath are simple and not pipelined.
- `imem.v` allocates 20 words (RAM[0:19]) — ensure `instr.txt` matches that size or adjust the array size.
- The ALU control width is 3 bits and handles a small subset of RISC-V ops (add, sub, and, or, slt). Immediate encodings include I,S,B,J types used by the example.
- `maindec.v` uses `x` and `xx` don't-care patterns in the control vector; simulators accept 'x' bits, but synthesis may not. This code is primarily for simulation/teaching.

## Suggested next steps / improvements
- Add a small assembler or conversion script to translate `main.asm` into `instr.txt` (machine code hex) so the project can be edited entirely from assembly.
- Add more ALU operations and instruction support (e.g., logical shifts, loads/stores with byte/halfword addressing).
- Replace `$readmemh` calls with parameters or testbench-driven memory initialization for greater flexibility.
- Add unit tests for modules (e.g., for `alu`, `extend`) using a Verilog testbench or SystemVerilog assertions.

## Contact / provenance
This project is an educational single-cycle RISC-V CPU from a university assignment. Filenames were cleaned by removing the student id and renaming the assembly/log files to `main.asm` and `run_output.txt` for clarity.
