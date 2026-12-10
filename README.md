# Pipelined ARM 32-bit Processor

A five-stage pipelined processor written in SystemVerilog. It runs a subset of the 32-bit ARM instruction set: data processing, load/store and branch instructions. It has full data forwarding, stalls on load-use hazards, and flushes the pipeline on branches. It was simulated and verified in ModelSim.

This was our project for NANENG 303 (Computer Architecture & Design) at Zewail City, Spring 2026. Team: Ammar Abdelaal, Ahmed Mohammad Naeem, Mohammad Ahmed Ghalwash, Mohammad Elsayed and Omar Ashraf. The testbench walkthrough with all the waveforms is in [`docs/Testbench_Slides.pdf`](docs/Testbench_Slides.pdf).

## Architecture

![Pipelined datapath with control and hazard units](docs/figures/pipeline_datapath.png)

The datapath follows the classic Fetch, Decode, Execute, Memory and Writeback split, with a pipeline register between each pair of stages. Each stage is its own module, and `Top_of_the_world` (in `rtl/Top_of_Everest.sv`) connects them to the control unit and the hazard unit.

| Stage | Module | What it does |
|---|---|---|
| Fetch | `fetch_stage` | PC register, 64-word instruction memory, PC + 4 adder. Two next-PC muxes choose between PC + 4, `ResultW` (a write to R15 coming back from Writeback) and `ALUResultE` (a taken branch resolved in Execute). Also holds the IF/ID register with stall and flush. |
| Decode | `decode_stage` | 16 x 32 register file (written on the clock edge, read combinationally; reading R15 returns PC + 8). Immediate extension for 8-bit data-processing, 12-bit load/store and 24-bit branch offsets. Holds the ID/EX register. |
| Execute | `EXCUTE` | Three-input forwarding muxes on both ALU operands, the register/immediate mux, and the ALU (ADD, SUB, AND, ORR, BIC, EOR) with N, Z, C, V flags. Holds the EX/MEM register. |
| Memory | `Memory_Read_Write` | 4 KB word-addressed data memory (1024 x 32) and the MEM/WB register. |
| Writeback | in the top level | `ResultW` = `ReadDataW` when `MemToRegW`, otherwise `ALUOutW`. |

**Control unit** (`full_control`). The main decoder uses `op` and `funct` to set the register-source, immediate-source, ALU-source, memory and writeback controls. The ALU decoder maps the data-processing `cmd` field and the S bit to `ALUControl` and the flag-write enables. The control signals are pipelined through the E, M and W stages alongside the data. In Execute, a flag register is updated from the ALU flags when the S bit is set, and a condition check (`CondEx`) gates `RegWrite`, `MemWrite` and `PCSrc` before they continue to Memory. A branch is taken in Execute (`BranchTakenE`) and redirects fetch straight away.

**Hazard unit** (`Hazard_Unit`)

- **Forwarding:** `ForwardAE` and `ForwardBE` select `ALUOutM` (10) or `ResultW` (01) whenever a source register in Execute matches a destination that is still in flight. The MEM stage has priority.
- **Load-use stall:** if the instruction in Execute is a load and its destination is a source of the instruction in Decode, `StallF` and `StallD` freeze fetch and decode and `FlushE` inserts a bubble.
- **Control hazards:** a pending PC write (`PCSrcD/E/M`) stalls fetch, and `FlushD`/`FlushE` clear the wrong-path instructions after a taken branch.

### Supported instructions

| Type | Instructions | Operand forms |
|---|---|---|
| Data processing | ADD, SUB, AND, ORR, BIC, EOR, each with or without S | register (no shift), 8-bit immediate (no rotate) |
| Memory | LDR, STR | base register + 12-bit immediate offset |
| Branch | B | 24-bit signed word offset |

All instructions go through the condition check in Execute. `AL` always executes, while other condition codes use a simplified flag-match check rather than the full ARM condition table.

## Verification

**Full processor.** The testbench `tb/Grand_exam.sv` loads a 24-instruction program into the instruction memory through hierarchical references and runs it. The program initialises registers, then exercises a read-after-write hazard, every ALU operation in both register and immediate form, and a store followed by a load from the same address, and it ends with a branch. Results were checked in the ModelSim register file and data memory views. The slides walk through them up to the load/store test.

Forwarding test: `ADD R4, R3, R2` uses R3 and R2 one and two cycles after they were produced. The waveform shows `ForwardAE = 10` (taking R3 from the Memory stage) and `ForwardBE = 01` (taking R2 from Writeback). R4 receives 32 + 5 = 37 (`100101`) with no stall.

![RAW hazard handled by forwarding](docs/figures/waveform_raw_forwarding.png)

Store and load test: `STR R3, [R2, #3]` writes 32 to byte address 8 (word 2) during the Memory stage. `LDR R12, [R2, #3]` then reads it back, and R12 = 32 (`100000`).

![Store then load from the same address](docs/figures/waveform_store_load.png)

**Hazard unit.** `rtl/Hazard_Unit.sv` also contains a self-checking testbench (`tesrbench_hazard_unit`). It applies 50,000 vectors from `sim/vectors.tv`, compares all eight output bits on every vector, and reports `SUCCESS: All vectors passed perfectly!`.

## Repository

| Folder | Contents |
|---|---|
| `rtl/` | Processor RTL. `Top_of_Everest.sv` is the top level and includes the stage files. |
| `tb/` | `Grand_exam.sv`, the full-processor testbench and test program |
| `sim/` | ModelSim scripts (`run.do`, `run_hazard.do`), the waveform setup `wave.do` and the hazard test vectors |
| `docs/` | Testbench slides and the figures used here |

To run it in ModelSim, open the `sim` folder and run `do run.do` for the processor or `do run_hazard.do` for the hazard unit test.

## References

- S. L. Harris and D. M. Harris, *Digital Design and Computer Architecture: ARM Edition*, Morgan Kaufmann, 2015.
