# 8-Bit RISC Processor in Verilog HDL

![HDL](https://img.shields.io/badge/HDL-Verilog-blue) ![Datapath](https://img.shields.io/badge/datapath-8--bit-green) ![Instruction](https://img.shields.io/badge/instruction-32--bit-orange) ![Execution](https://img.shields.io/badge/execution-5--cycle%20non--pipelined-lightgrey)

A five-cycle, non-pipelined, 8-bit RISC processor written in Verilog. It has a fixed 32-bit instruction word, 43 instructions, 16 general-purpose registers, a 12-bit instruction and data address space, a hardware stack, an 8×8 multiplier and 4 input / 4 output ports. Every instruction is checked in simulation, and the waveforms are included below.

**Course:** CSE-302 Computer Organization and Architecture, Ahmedabad University
**Section / Group:** Section-01, Group-08
**Mentor:** Prof. Mazad Zaveri
**Team:** Abdulwahab Shaikh, Priyam Modi, Abbas Kharodawala

## Highlights

| | |
|---|---|
| **Data path** | 8-bit ALU, two 8-bit operands |
| **Registers** | 16 × 8-bit (`R0` to `R15`) |
| **Instruction width** | 32-bit, fixed format, 8-bit opcode |
| **Instruction memory** | 4096 × 32-bit, 12-bit PC, loaded from `program.bin` |
| **Data memory** | 4096 × 8-bit SRAM, 12-bit address |
| **Stack** | 256 × 8-bit, 8-bit stack pointer with full/empty guards |
| **Execution model** | 5 cycles per instruction (T0 to T4), non-pipelined |
| **Instruction set** | 43 instructions: arithmetic, logic, shifts, rotates, memory, stack, branch, I/O, multiply |
| **Flags** | Zero (`Zflag`), Carry (`Cflag`) |
| **I/O** | 4 input ports (addresses 0 to 3), 4 output ports (addresses 8 to B) |

## Architecture

### Execution cycle

A one-hot ring counter (`TimingGen`) steps through T0 to T4 and the `ControlLogic` module decodes the opcode into the control signals for each stage.

| State | Stage | Signals |
|---|---|---|
| **T0** | Instruction fetch | `InstRead` |
| **T1** | Register read | `RegFileRead` |
| **T2** | Execute | `ALUSave`, `ZflagSave`, `CflagSave` |
| **T3** | Memory / stack / I/O | `SRAMRead`, `SRAMWrite`, `StackRead`, `StackWrite`, `INportRead`, `OUTportWrite` |
| **T4** | Write-back / PC update | `RegFileWrite`, then either `PCenable` (PC + 1) or `PCupdate` (jump, call, return) |

### What each instruction class does

| Class | Instructions | T1 | T2 | T3 | T4 |
|---|---|---|---|---|---|
| ALU, flags updated | `ADD`…`DEC`, shifts, rotates | read | ALU + Z/C | | write RD |
| Compare | `CMP`, `CMPI` | read | ALU + Z/C | | |
| Move | `MOV` | read | ALU | | write RD |
| Constant move | `MOVI`, `MOVF` | | ALU | | write RD |
| Load | `LOAD`, `LOADI` | | | SRAM read | write RD |
| Store | `STORE`, `STOREI` | read | | SRAM write | |
| Stack | `PUSH` | read | | stack write | |
| | `POP` | | | stack read | write RD |
| Multiply | `MULT` | read | ALU + Z/C | stack write (high byte) | write RD (low byte) |
| Call / return | `CALL` | | | stack write (return address) | PC ← `ADDR` |
| | `RET` | | | stack read | PC ← popped address |
| Jumps | `JMP`, `JMPZ`, `JMPNZ`, `JMPC`, `JMPNC` | | | | PC ← `ADDR` if condition true |
| Input | `IN` | | | input port read | write RD |
| Output | `OUT` | read | | output port write | |

An opcode that is not in the instruction set asserts no control signals, so the processor stays on that instruction until reset.

### Module hierarchy

```
processor                       (processor.v, top level)
├── TimingGen                   T0..T4 ring counter
├── ProgCounter                 12-bit PC, +1 or load
├── InstMEM4096                 4096 x 32-bit, $readmemb("program.bin"), splits the instruction fields
├── ControlLogic                opcode + T-state + flags -> all control signals
├── RegisterFile                16 x 8-bit, 3 read ports, 1 write port
│   ├── Decoder4to16_withE      write-select decoder
│   ├── eightbitRegwithLoad     register cell (x16, plus 3 read-output registers)
│   └── MUX16to1_8bit           read-port muxes (x3)
├── ALU8                        arithmetic, logic, shift/rotate, multiplier, Z/C flags
├── SRAM4096                    data memory
├── Stack256                    stack memory and stack pointer
│   ├── StackControlLogic       push/pop control with full/empty guards
│   ├── SRAM256                 stack storage
│   ├── MUX4to1_8bit            SP next-value and address muxes (x2)
│   └── eightbitRegwithLoad     stack pointer register
├── INport                      4 input ports, selected by a 4-bit address
├── OUTport                     4 output ports, selected by a 4-bit address
└── WriteBackMUX                ALU / memory / immediate / input port -> register file
```

### Top-level ports

| Port | Direction | Width | Description |
|---|---|---|---|
| `Clk` | in | 1 | Clock |
| `Reset` | in | 1 | Asynchronous reset, active high |
| `InpExtWorld1` … `InpExtWorld4` | in | 8 each | External input ports 0 to 3 |
| `OutExtWorld1` … `OutExtWorld4` | out | 8 each | External output ports 8 to B |

### Write-back select

| `WBsel` | Source | Used by |
|---|---|---|
| `00` | ALU output | ALU instructions, `MOV`, `MOVI`, `MOVF`, `MULT` |
| `01` | Memory (SRAM, or latched stack output for `POP`) | `LOAD`, `POP` |
| `10` | Immediate data `IMM[7:0]` | |
| `11` | Input port | `IN` |

### Stack

- `PUSH`: writes at `mem[SP]`, then `SP ← SP + 1`. If `SP = 0xFF` the push does nothing.
- `POP`: `SP ← SP − 1`, then `RD ← mem[SP]`. If `SP = 0x00` the pop does nothing.
- `CALL` pushes the return address (`PC + 1`) and `RET` pops it into the PC.
- `MULT` pushes the high byte of the product, so you read it with `POP`.

<p align="center"><img src="docs/stack_push_pop_diagram.png" width="700" alt="Stack PUSH and POP behaviour"></p>

## Instruction Set Architecture

### Instruction format

| Bits | Field | Width |
|---|---|---|
| `[31:24]` | OPCODE | 8 |
| `[23:20]` | Destination (RD) | 4 |
| `[19:16]` | Source-1 (RS1) | 4 |
| `[15:12]` | Source-2 (RS2) | 4 |
| `[11:0]` | IMM | 12 |

How `IMM` is used:

| Name | Bits | Used for |
|---|---|---|
| `ADDR` | `IMM[11:0]` | 12-bit data-memory address (`LOAD`, `STORE`), jump and call targets |
| `IMMDATA` | `IMM[7:0]` | 8-bit immediate (`ADDI`, `SUBI`, `CMPI`, `ANDI`, `ORI`, `EXORI`, `MOVI`) |
| `RS3` | `IMM[3:0]` | Third source register (`STOREI` data) |
| `ADDR4` | `IMM[3:0]` | Port address for `IN` and `OUT` |
| `XP` | `{RS1[3:0], RS2[7:0]}` | 12-bit pointer used by `LOADI` and `STOREI` |

<p align="center"><img src="docs/instruction_format.png" width="700" alt="32-bit instruction format"></p>

### Opcode table

The same table is in [`Description/OpCode.pdf`](Description/OpCode.pdf).

| Opcode | Mnemonic | Operation | Flags |
|---|---|---|---|
| `00` | `NOP` | No operation | none |
| `01` | `ADD` | `RD ← RS1 + RS2` | C, Z |
| `02` | `ADDI` | `RD ← RS1 + IMMDATA` | C, Z |
| `03` | `ADDC` | `RD ← RS1 + RS2 + C` | C, Z |
| `04` | `SUB` | `RD ← RS1 + ~RS2 + 1` | C, Z |
| `05` | `SUBI` | `RD ← RS1 + ~IMMDATA + 1` | C, Z |
| `06` | `SUBC` | `RD ← RS1 + ~RS2 + C` | C, Z |
| `07` | `CMP` | `RS1 + ~RS2 + 1` (flags only) | C, Z |
| `08` | `CMPI` | `RS1 + ~IMMDATA + 1` (flags only) | C, Z |
| `09` | `AND` | `RD ← RS1 & RS2` | Z |
| `0A` | `ANDI` | `RD ← RS1 & IMMDATA` | Z |
| `0B` | `OR` | `RD ← RS1 \| RS2` | Z |
| `0C` | `ORI` | `RD ← RS1 \| IMMDATA` | Z |
| `0D` | `EXOR` | `RD ← RS1 ^ RS2` | Z |
| `0E` | `EXORI` | `RD ← RS1 ^ IMMDATA` | Z |
| `0F` | `INC` | `RD ← RS1 + 1` | Z |
| `10` | `DEC` | `RD ← RS1 − 1` | Z |
| `11` | `MOVI` | `RD ← IMMDATA` | none |
| `12` | `MOV` | `RD ← RS1` | none |
| `13` | `MOVF` | `RD ← {C, 6'b0, Z}` | none |
| `14` | `LOAD` | `RD ← M[ADDR]` | none |
| `15` | `LOADI` | `RD ← M[XP]` | none |
| `16` | `STORE` | `M[ADDR] ← RS1` | none |
| `17` | `STOREI` | `M[XP] ← RS3` | none |
| `18` | `LRS` | Logical shift right by 1, `C = RS1[0]` | C, Z |
| `19` | `ARS` | Arithmetic shift right by 1, `C = RS1[0]` | C, Z |
| `1A` | `LLS` | Logical shift left by 1, `C = RS1[7]` | C, Z |
| `1B` | `ROTR` | Rotate right by 1, `C = RS1[0]` | C, Z |
| `1C` | `ROTL` | Rotate left by 1, `C = RS1[7]` | C, Z |
| `1D` | `ROTRC` | Rotate right through carry, `C = RS1[0]` | C, Z |
| `1E` | `ROTLC` | Rotate left through carry, `C = RS1[7]` | C, Z |
| `1F` | `JMPZ ADDR` | Jump if `Z = 1` | none |
| `20` | `JMPNZ ADDR` | Jump if `Z = 0` | none |
| `21` | `JMPC ADDR` | Jump if `C = 1` | none |
| `22` | `JMPNC ADDR` | Jump if `C = 0` | none |
| `23` | `CALL ADDR` | Push return address, jump to `ADDR` | none |
| `24` | `RET` | Pop return address into PC | none |
| `25` | `PUSH` | `Stack ← RS1` | none |
| `26` | `POP` | `RD ← Stack` | none |
| `27` | `MULT` | Unsigned `RS1 × RS2`: low byte to `RD`, high byte pushed on the stack | C, Z |
| `28` | `IN` | `RD ← PORT[ADDR4]` (ports 0 to 3) | none |
| `29` | `OUT` | `PORT[ADDR4] ← RS1` (ports 8 to B) | none |
| `2A` | `JMP ADDR` | Unconditional jump | none |

Notes on the implementation:

- **Subtract and compare:** `C` is the borrow, so `C = 1` means `RS1 < operand` (unsigned). After `CMPI R, imm`: equal gives Z=1, C=0; greater gives Z=0, C=0; less gives Z=0, C=1.
- **Logic instructions** (`AND`, `OR`, `EXOR` and their immediate forms) set `Z` from the result and clear `C`.
- **`INC` and `DEC`** update both `Z` and `C`.
- **`MULT`** sets `Z` when the 16-bit product is zero and `C` when the high byte is non-zero.
- **`MOV`, `MOVI`, `MOVF`** leave the flags unchanged.

## Verified programs

These programs were run in simulation and inspected in GTKWave. Values are in hex.

| Program | What it checks | Result |
|---|---|---|
| `MOVI R1,42` / `STORE [123],R1` / `LOAD R2,[123]` | SRAM write then read back | `R2 = 42` |
| `MOVI R0,03` / `MOVI R1,12` / `MOVI R3,99` / `STORE [312],R3` / `LOADI R2,R0,R1` | Store, then load through the pointer `XP = {R0[3:0], R1} = 0x312` | `R2 = 99` (`Main/loadi_test.bin`) |
| `MOVI R1,55` / `MOVI R2,AA` / `PUSH R1` / `PUSH R2` / `POP R3` / `POP R4` | Stack is LIFO, SP goes 0→1→2→1→0 | `R3 = AA`, `R4 = 55` |
| `MOVI R1,07` / `MOVI R2,04` / `ADD R3,R1,R2` | Addition | `R3 = 0B` |
| `MOVI R1,0F` / `MOVI R2,07` / `SUB R3,R1,R2` | Subtraction | `R3 = 08` |
| `MOVI R1,0A` / `CMPI R1,0A` / `CMPI R1,05` / `CMPI R1,0F` | Compare and flags | Z=1; Z=0,C=0; Z=0,C=1 |
| `MOVI R1,14` / `MOVI R2,14` / `MULT R3,R1,R2` / `POP R4` | 8×8 multiply, product `0x0190` | `R3 = 90`, `R4 = 01` |
| `MOVI R1,3C` / `MOVI R2,55` / `EXOR R3,R1,R2` | Bitwise XOR | `R3 = 69` |
| `MOVI R1,FF` / `MOVI R2,01` / `ADD R3,R1,R2` / `ROTLC R4,R3` | Carry out, then rotate left through carry | `R3 = 00` (Z=1, C=1), `R4 = 01` |
| `CALL 04` … `RET` … `JMP 06` | Subroutine call and return | PC goes 01→04→05→02→03→06 |
| `JMP 02` | Unconditional jump skips an instruction | PC goes to 02 |
| `SUB R3,R1,R2` then `JMPNZ 05` | Branch taken when Z=0 | PC goes 03→05 |
| `ADD R3,R1,R2` then `JMPC 05` | Branch taken when C=1 | PC goes 03→05 |
| `IN R1..R4` / `OUT 8..B, R1..R4` / `NOP` | 4 input ports and 4 output ports | Ports read `AA 55 0F F0` and written back unchanged |

### Waveforms

<details>
<summary><b>Memory and stack</b></summary>

**MOVI, STORE, LOAD**
![MOVI STORE LOAD](docs/mem_movi_store_load.png)

**MOVI, PUSH, POP**
![PUSH POP](docs/stack_push_pop_waveform.png)

**MOVI, STORE, LOADI**
![LOADI](docs/mem_loadi.png)
</details>

<details>
<summary><b>Arithmetic</b></summary>

**ADD**
![ADD](docs/alu_add.png)

**SUB**
![SUB](docs/alu_sub.png)

**CMPI**
![CMPI](docs/alu_cmpi.png)

**MULT**
![MULT](docs/alu_mult.png)
</details>

<details>
<summary><b>Logic and rotate</b></summary>

**EXOR**
![EXOR](docs/logic_exor.png)

**ADD then ROTLC**
![ROTLC](docs/logic_rotlc.png)
</details>

<details>
<summary><b>Jumps, call and return</b></summary>

**CALL and RET**
![CALL RET](docs/branch_call_ret.png)

**JMP**
![JMP](docs/jump_jmp.png)

**JMPNZ**
![JMPNZ](docs/jump_jmpnz.png)

**JMPC**
![JMPC](docs/jump_jmpc.png)
</details>

<details>
<summary><b>I/O</b></summary>

**IN**
![IN](docs/io_in.png)

**OUT**
![OUT](docs/io_out.png)
</details>

## Repository structure

```
RISC_PROCESSOR/
├── Main/                          # complete processor (the version submitted for the course)
│   ├── processor.v                # top-level module
│   ├── subcomponents.v            # all sub-modules in one file
│   ├── processor_tb.v             # top-level testbench
│   └── program.bin                # instruction memory image (binary text, one word per line)
├── Components/                    # the same sub-modules, one file each, with unit testbenches
│   ├── Design_Files/              # ALU8.v, ControlLogic.v, RegisterFile.v, Stack256.v, ...
│   ├── Testbench_Files/           # <Module>_tb.v for every design file
│   └── GTK_Wave_Format_Files/     # saved GTKWave layouts (call_ret, stack, general format)
├── Description/                   # ISA.pdf, OpCode.pdf, project guidelines
├── docs/                          # presentation and waveform images used in this README
├── LICENSE
└── README.md
```

### Sub-modules

Every module below is in `Components/Design_Files/<name>.v` with a testbench in `Components/Testbench_Files/<name>_tb.v`. The processor build uses `Main/subcomponents.v`, which holds all of these modules plus `WriteBackMUX`.

| Module | Purpose |
|---|---|
| `ALU8` | Arithmetic, logic, shifts, rotates, 8×8 multiplier, Z and C flags |
| `ControlLogic` | Turns opcode, T-state and flags into every control signal |
| `TimingGen` | T0 to T4 ring counter |
| `ProgCounter` | 12-bit program counter (+1 or load) |
| `InstMEM4096` | 4096 × 32-bit instruction memory, splits the instruction fields |
| `RegisterFile` | 16 × 8-bit registers, 3 read ports, 1 write port |
| `Decoder4to16_withE` | Write-select decoder for the register file |
| `eightbitRegwithLoad` | 8-bit register with load enable |
| `MUX16to1_8bit` | Register-file read mux |
| `MUX4to1_8bit` | Stack pointer and stack address muxes |
| `SRAM4096` | 4096 × 8-bit data memory |
| `SRAM256` | 256 × 8-bit stack storage |
| `Stack256` | Stack memory with stack pointer |
| `StackControlLogic` | Push/pop control with full and empty guards |
| `INport` | 4 input ports, 4-bit address |
| `OUTport` | 4 output ports, 4-bit address |

## Getting started

### Requirements

- A Verilog simulator, for example [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [GTKWave](https://gtkwave.sourceforge.net/) to view the waveforms

### Run the whole processor

`InstMEM4096` loads `program.bin` with `$readmemb`, so run the simulation from inside `Main/`.

```bash
git clone https://github.com/<your-username>/<repo-name>.git
cd <repo-name>/Main

iverilog -o cpu_sim processor.v subcomponents.v processor_tb.v
vvp cpu_sim
gtkwave wave.vcd
```

The testbench holds `Reset` high for 20 ns, then runs for 2000 ns (200 clock cycles, up to 40 instructions). It prints the PC, opcode, T-state and save signals as they change, and writes `wave.vcd`. The four input ports are set to:

| Port | Value |
|---|---|
| `InpExtWorld1` | `AA` |
| `InpExtWorld2` | `55` |
| `InpExtWorld3` | `0F` |
| `InpExtWorld4` | `F0` |

To open the waveform with a saved signal layout:

```bash
gtkwave wave.vcd ../Components/GTK_Wave_Format_Files/stack.gtkw
```

### Run a single module testbench

Compile all the design files with one testbench and pick the testbench as the top module. This example runs the ALU test:

```bash
cd Components
iverilog -s ALU8_tb -o alu_sim Design_Files/*.v Testbench_Files/ALU8_tb.v
vvp alu_sim
```

Replace `ALU8_tb` with the testbench module name for the module you want to test (for example `RegisterFile_tb` or `Stack256_tb`).

### Run your own program

1. Write the program using the opcode table above.
2. Encode each instruction as 32 bits in the format `OPCODE | RD | RS1 | RS2 | IMM`, written as binary text, one instruction per line. For example `MOVI R1, 0x42` is `00010001 0001 0000 0000 000001000010` (without the spaces).
3. Save the file as `Main/program.bin`, replacing the existing one.
4. Run the simulation and check `PC`, `ALUout`, the flags and the control signals in GTKWave.

An online assembler can produce these words if its output is set to binary.

## Documentation

- Project slides with all waveforms: [`docs/presentation.pdf`](docs/presentation.pdf)
- Instruction set: [`Description/OpCode.pdf`](Description/OpCode.pdf)
- Instruction format: [`Description/ISA.pdf`](Description/ISA.pdf)

## Limitations

- Non-pipelined, so every instruction takes 5 clock cycles.
- `CALL` pushes an 8-bit return address and `RET` restores it with the upper 4 PC bits set to zero, so call and return only work for program addresses `0x00` to `0xFF`.
- The stack is shared by `PUSH`/`POP`, `CALL`/`RET` and the `MULT` high byte, and it holds at most 255 entries. A push on a full stack or a pop on an empty stack is ignored.
- An undefined opcode stops the processor until reset.
- Adders have no saturation or overflow flag, only the carry flag.

## License

MIT, see [LICENSE](LICENSE).
