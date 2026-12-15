# 8-Bit CPU in Verilog HDL

A custom 8-bit microprocessor designed in Verilog, with a 32-bit instruction word, a 12-bit memory address space, a hardware multiplier and memory-mapped I/O. Instructions execute in a fixed 5-cycle, non-pipelined sequence driven by a finite state machine.

> Course project for **Computer Organization and Architecture**.
> Authors: `<Your Name>`, `<Teammate Name>` (`<Roll No.>`) | `<University / Course Code>`

<!-- TODO: add a block diagram or a waveform screenshot here, e.g. docs/images/cpu_block_diagram.png -->
![CPU block diagram](docs/images/cpu_block_diagram.png)

## Highlights

| | |
|---|---|
| **Data path** | 8-bit |
| **Instruction width** | 32-bit |
| **Memory address space** | 12-bit (4096 locations) |
| **Execution model** | 5-cycle, non-pipelined (T0 to T4) |
| **ALU** | Arithmetic, logic, shifts, rotations, 8×8 multiplier with 16-bit result |
| **Flags** | Zero (`Zflag`), Carry/Overflow (`Cflag`) |
| **Memory** | SRAM data memory, stack operations |
| **I/O** | Memory-mapped, 4 input ports and 4 output ports |
| **Language** | Verilog HDL |

## Architecture overview

The CPU is split into a datapath (registers, ALU, memory interface) and a control unit built around a finite state machine that steps through five timing states per instruction.

### Execution cycle

| State | Stage | What happens |
|---|---|---|
| T0 | Fetch | The instruction at the program counter is read from instruction memory |
| T1 | Decode / Register read | The opcode is decoded and source operands are read from the registers |
| T2 | Execute | The ALU performs the operation, or the branch condition is evaluated |
| T3 | Memory / I/O | Data memory, stack or I/O port access |
| T4 | Write-back / Branch | The result is written to the register file, or the program counter is updated |

Every instruction takes all five cycles, so the design is simple to reason about and easy to verify.

### Datapath and control

- **ALU:** standard arithmetic and logic operations, bitwise shifts and rotations, and an 8×8 hardware multiplier that produces a 16-bit result.
- **Flags:** `Zflag` is set when a result is zero. `Cflag` records carry or overflow. Both feed conditional branches.
- **Memory:** dedicated control signals for SRAM data memory and for stack push/pop operations.
- **I/O:** four input ports and four output ports are accessed through the control logic.
- **Register file:** `<number of registers>` x 8 bits <!-- TODO: fill from the presentation -->

## Instruction Set Architecture (ISA)

The CPU uses an **8-bit opcode** inside a **32-bit instruction word**.

| Opcode range | Handled by | Instruction types |
|---|---|---|
| `0x00` to `0x2F` | ALU | Arithmetic, logic, shifts, rotations, multiply |
| `0x30` and above | Main control logic | Memory access, stack, I/O, branching |

### Instruction format

<!-- TODO: replace with the real field layout from the presentation -->

```
 31        24 23       16 15        8 7         0
+------------+-----------+-----------+-----------+
|   opcode   |    ...    |    ...    |    ...    |
+------------+-----------+-----------+-----------+
```

### Instruction table

<!-- TODO: fill in every instruction from the presentation -->

| Opcode | Mnemonic | Description | Flags affected |
|---|---|---|---|
| `0x00` | `<ADD>` | `<description>` | `<Z, C>` |
| `...` | `...` | `...` | `...` |

## Repository structure

<!-- Suggested layout. Rename the folders to match what you actually have. -->

```
.
├── README.md
├── LICENSE
├── src/            # Verilog design files (CPU top, ALU, control FSM, register file, memories)
├── tb/             # Testbenches
├── programs/       # Assembly programs and the assembled machine code / memory files
├── docs/
│   ├── images/     # Block diagram, waveforms
│   └── presentation.pptx
└── sim/            # Simulation scripts and output (optional)
```

## Getting started

### Requirements

- A Verilog simulator, for example [Icarus Verilog](https://steveicarus.github.io/iverilog/) with GTKWave, ModelSim, or Vivado Simulator
- An assembler for the custom ISA <!-- TODO: name and link the online assembler you used -->

### Run a simulation (Icarus Verilog example)

<!-- TODO: adjust file names to match your repo -->

```bash
git clone https://github.com/<your-username>/<repo-name>.git
cd <repo-name>

iverilog -o cpu_sim src/*.v tb/cpu_tb.v
vvp cpu_sim
gtkwave dump.vcd
```

### Run your own program

1. Write the program in assembly following the instruction table above.
2. Assemble it with the assembler and save the machine code as a hex file.
3. Load the file into instruction memory (for example with `$readmemh` in the testbench).
4. Run the simulation and inspect the waveforms.

## Verification

<!-- TODO: add what you tested, for example: -->

| Test | Description | Result |
|---|---|---|
| ALU operations | `<add, sub, logic, shifts, rotations>` | `<pass>` |
| Multiplier | 8×8 to 16-bit results | `<pass>` |
| Branching | Conditional branches using `Zflag` and `Cflag` | `<pass>` |
| Stack | Push and pop | `<pass>` |
| I/O | Reading 4 input ports, writing 4 output ports | `<pass>` |

Add 1 or 2 waveform screenshots of a sample program running, with the PC, instruction, registers and flags visible.

## Documentation

Slides for this project: [`docs/presentation.pptx`](docs/presentation.pptx)

## Limitations and future work

- Non-pipelined, so every instruction takes 5 cycles. A pipelined version could raise throughput.
- 12-bit address space limits memory to 4096 locations.
- `<other limitations>`
- Ideas: pipelining, interrupts, an in-house assembler, FPGA implementation.

## License

MIT, see [LICENSE](LICENSE). <!-- TODO: add a LICENSE file -->
