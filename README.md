# MIPS32 5-Stage Pipelined Processor (VHDL)

A 32-bit 5-stage pipelined MIPS processor (`IF`, `ID`, `EX`, `MEM`, `WB`) implemented in VHDL and verified on a **Digilent Nexys A7** FPGA board.

## Overview

This implementation separates the MIPS32 datapath into five concurrent pipeline stages using inter-stage registers (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`).

- **Structural hazard avoidance**: The Register File performs writes on the **falling edge** of the clock (`WB`) and asynchronous reads during `ID`, allowing simultaneous write-back and decode in the same clock cycle.
- **Data & control hazards**: Handled statically in the preloaded instruction stream using `NOP` instructions (no hardware forwarding or stall unit).

## Architecture & Source Files (`src/`)

| File | Entity | Description |
| :--- | :--- | :--- |
| `test_env.vhd` | `test_env` | Top-level module wiring all stages, pipeline registers, FPGA I/O, LEDs, and display MUX |
| `instruction_fetch.vhd` | `instruction_fetch` | Program Counter (PC), next-PC logic (`PC+4`, branch, jump), and 128×32-bit Instruction ROM |
| `IF_ID_REG.vhd` | `IF_ID_REG` | Pipeline register between `IF` and `ID` |
| `instruction_decode.vhd` | `instruction_decode` | 32×32-bit Register File (falling-edge write), field extraction, and sign/zero extension |
| `control_unit.vhd` | `control_unit` | Main Control Unit decoding the 6-bit opcode into `WB`, `M`, and `EX` control bundles |
| `ID_EX_REG.vhd` | `ID_EX_REG` | Pipeline register between `ID` and `EX` |
| `instruction_execute.vhd` | `instruction_execute` | ALU Control, 32-bit ALU, `Zero` flag, branch target calculation, and `RegDst` MUX |
| `EX_MEM_REG.vhd` | `EX_MEM_REG` | Pipeline register between `EX` and `MEM` |
| `mem.vhd` | `mem` | 64×32-bit Data RAM (synchronous write, asynchronous read) and ALU result passthrough |
| `MEM_WB_REG.vhd` | `MEM_WB_REG` | Pipeline register between `MEM` and `WB` |
| `mpg.vhd` | `mpg` | Button debouncer / mono-pulse generator for manual clock stepping |
| `ssd.vhd` | `ssd` | 8-digit hexadecimal 7-segment display driver |

## Supported Instructions

| Type | Instructions |
| :--- | :--- |
| **R-Type** | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `slt` |
| **I-Type** | `addi`, `andi`, `lw`, `sw`, `beq`, `bne` |
| **J-Type** | `j` |

## Built-in Test Program

The Instruction ROM (`instruction_fetch.vhd`) and Data RAM (`mem.vhd`) are preloaded with a pipelined (NOP-scheduled) test program:

1. Reads `Min` (`10`), `Max` (`20`), and array length `N` (`3`) from RAM byte addresses `0`, `4`, and `8`.
2. Iterates over the array starting at byte address `20` (`[5, 14, 16]`) and computes separate sums for even and odd elements within `[Min, Max]`.
3. Writes the larger sum to byte address `12` (expected: `14 + 16 = 30` / `0x0000001E`).
4. Reverses all 32 bits of the maximum sum and writes the result to byte address `16` (expected: `0x78000000`).

## FPGA Controls (Nexys A7)

- **`btn(0)`**: Single-step clock pulse (via `mpg`)
- **`btn(1)`**: Reset Program Counter to `0`
- **`sw(7 downto 5)`**: Selects the 32-bit value shown on the 7-segment display:
  - `000`: Instruction (`IF` stage)
  - `001`: `PC + 4` (`IF` stage)
  - `010`: `RD1` (`EX` stage)
  - `011`: `RD2` (`EX` stage)
  - `100`: Extended Immediate (`EX` stage)
  - `101`: ALU Result (`EX` stage)
  - `110`: Data RAM Read Data (`MEM` stage)
  - `111`: Write-Back Data (`WB` stage)
- **`led(11 downto 0)`**: Displays control signals from the `ID` stage:
  - `led(11 downto 9)`: `ALUOp`
  - `led(8)`: `RegDst`
  - `led(7)`: `ExtOp`
  - `led(6)`: `ALUSrc`
  - `led(5)`: `BNE`
  - `led(4)`: `Branch` (`beq`)
  - `led(3)`: `Jump`
  - `led(2)`: `MemWrite`
  - `led(1)`: `MemToReg`
  - `led(0)`: `RegWrite`

## Additional Files

- `schematic.pdf` — Synthesized RTL schematic
- `Desen pipeline.jpeg` — Pipeline architecture diagram
