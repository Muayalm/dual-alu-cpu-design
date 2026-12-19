# Dual-ALU CPU Design

An 8-bit CPU implemented in SystemVerilog using a dual-ALU architecture and a custom 16-bit instruction format.

## Architecture

- 8-bit datapath
- 16-bit instruction format
- 8 general-purpose registers with a protected zero register
- 256-word instruction memory
- 256-byte data memory
- Dual arithmetic and logic units
- Program counter and control unit
- Status register with Zero, Negative, Carry, and Overflow flags

## Supported Instructions

| Category | Instructions |
| --- | --- |
| Arithmetic | ADD, SUB, ADDI, SLT |
| Logical | AND, OR, XOR, NOT |
| Shift | SLL, SRL, SRA |
| Memory | LW, SW |
| Branch | BEQ, BNE, BLT, BGE |
| Control | J, HALT |

## RTL Modules

| Module | Description |
| --- | --- |
| alu1.sv | Arithmetic and comparison operations |
| alu2.sv | Logical and shift operations |
| control_unit.sv | Instruction decoding and control signals |
| register_file.sv | Register storage and access |
| imem.sv | Instruction memory |
| dmem.sv | Data memory |
| pc.sv | Program counter |
| result_mux.sv | Result and write-back selection |
| status_register.sv | Processor status flags |
| dual_alu_cpu.sv | Top-level CPU module |

## Verification

The project includes an integration testbench and a directed testbench covering:

- Instruction execution
- Register updates
- Memory operations
- Program counter behavior
- Zero register protection
- Carry and borrow handling
- Signed overflow
- Flag preservation
- Shift boundary conditions

Hexadecimal memory initialization and expected output files are included.

## Technologies

- SystemVerilog
- Xilinx Vivado 2018.3
- RTL Design
- Digital Logic
- Functional Simulation

## Getting Started

1. Clone or download the repository.
2. Open the included .xpr project in Vivado.
3. Select the desired simulation testbench.
4. Run Behavioral Simulation.
5. Inspect the waveform and test results.

## Academic Context

Developed as a Computer Architecture course project at Izmir Bakircay University, Department of Computer Engineering, 2026.

## Author

Muhammet Ali Yalım

