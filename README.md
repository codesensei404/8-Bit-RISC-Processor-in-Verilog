# Computer-Organizatation-and-Architecture-16-bit-CPU-Verilog-HDL-
This repo keep track of the 08-Bit CPU made using Verilog HDL which runs on 32-Bit long instruction commands. (Assembler to be used from online sources)


* CPU Architecture Overview

This project implements a custom 8-bit microprocessor using Verilog. It features a custom instruction set, dedicated I/O handling, and a finite state machine for execution timing.

Architecture Type: 8-bit Data Path with a 12-bit Memory Address Space.

Execution Model: 5-cycle non-pipelined execution (T0 to T4), corresponding to Fetch, Decode/Register Read, Execute, Memory/IO, and Write-Back/Branch.

ALU Capabilities: Supports standard arithmetic and logic operations, bitwise shifts/rotations, and includes an 8x8 hardware multiplier that outputs a 16-bit result.

Flags: Implements Zero (Zflag) and Carry/Overflow (Cflag) flags for conditional branching.

Memory & I/O: Features dedicated signals for SRAM data memory, Stack operations, and mapped I/O (4 IN ports, 4 OUT ports).


* Instruction Set Architecture (ISA)

The CPU relies on an 8-bit Opcode. Operations 0x00 through 0x2F are routed to the ALU, while operations 0x30 and above are handled by the main Control Logic for memory, I/O, and branching.
