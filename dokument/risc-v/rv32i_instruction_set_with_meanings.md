# RV32I Base Instruction Set (with meanings)

The first seven columns are the encoding table exactly as before. Two columns have been added on the right: the full name of each instruction and what it does.

## Notation used in the "Meaning" column

- `x[n]` is integer register *n*. `x0` always reads as 0 and writes to it are discarded.
- `pc` is the address of the current instruction. Unless an instruction changes it, the next `pc` is `pc + 4`.
- `sext(...)` sign-extends to 32 bits. `zext(...)` zero-extends to 32 bits.
- `M[a]` is memory at byte address `a` (little-endian). A bit slice such as `[7:0]` says how many bits are accessed.
- `<s` and `>=s` compare as signed numbers. `<u` and `>=u` compare as unsigned numbers.
- `>>u` is a logical right shift (zeros shifted in). `>>s` is an arithmetic right shift (sign bit copied in).
- `AND`, `OR` and `XOR` are bitwise operations.
- Integer arithmetic wraps modulo 2^32. RV32I never traps on overflow.
- `offset` for branches and `JAL` is built from the scattered immediate bits shown in the encoding columns:
  - Branch (B-type): `offset = sext({imm[12], imm[11], imm[10:5], imm[4:1], 0})`, range ±4 KiB.
  - `JAL` (J-type): `offset = sext({imm[20], imm[19:12], imm[11], imm[10:1], 0})`, range ±1 MiB.
  - Bit 0 of the offset is always 0, so targets are multiples of 2 bytes. Without the C extension, a taken jump or branch to a target that is not 4-byte aligned raises an instruction-address-misaligned exception.

## RV32I Base Instruction Set

| 31:25 | 24:20 | 19:15 | 14:12 | 11:7 | 6:0 | Instruction | Full name | Meaning |
|---|---|---|---|---|---|---|---|---|
| imm[31:12] | | | | rd | 0110111 | LUI | Load Upper Immediate | Puts the 20-bit immediate in the upper 20 bits of `rd` and zeroes the lower 12 bits: `x[rd] = imm[31:12] << 12`. Combine with ADDI to build any 32-bit constant. |
| imm[31:12] | | | | rd | 0010111 | AUIPC | Add Upper Immediate to PC | Adds the shifted upper immediate to the address of this instruction: `x[rd] = pc + (imm[31:12] << 12)`. Used for PC-relative addressing (together with ADDI, a load, or JALR). |
| imm[20\|10:1\|11\|19:12] | | | | rd | 1101111 | JAL | Jump And Link | Saves the return address in `rd`, then jumps PC-relative: `x[rd] = pc + 4; pc = pc + sext(offset)`. With `rd = x1` it is a function call; with `rd = x0` it is a plain jump. |
| imm[11:0] | | rs1 | 000 | rd | 1100111 | JALR | Jump And Link Register | Jumps to a register-based address and saves the return address in `rd`: `t = pc + 4; pc = (x[rs1] + sext(imm)) & ~1; x[rd] = t`. The target is computed before `rd` is written. Used for returns (`jalr x0, 0(x1)`) and indirect calls. |
| imm[12\|10:5] | rs2 | rs1 | 000 | imm[4:1\|11] | 1100011 | BEQ | Branch if Equal | `if (x[rs1] == x[rs2]) pc = pc + sext(offset)`; otherwise continues at `pc + 4`. |
| imm[12\|10:5] | rs2 | rs1 | 001 | imm[4:1\|11] | 1100011 | BNE | Branch if Not Equal | `if (x[rs1] != x[rs2]) pc = pc + sext(offset)` |
| imm[12\|10:5] | rs2 | rs1 | 100 | imm[4:1\|11] | 1100011 | BLT | Branch if Less Than (signed) | `if (x[rs1] <s x[rs2]) pc = pc + sext(offset)` |
| imm[12\|10:5] | rs2 | rs1 | 101 | imm[4:1\|11] | 1100011 | BGE | Branch if Greater or Equal (signed) | `if (x[rs1] >=s x[rs2]) pc = pc + sext(offset)` |
| imm[12\|10:5] | rs2 | rs1 | 110 | imm[4:1\|11] | 1100011 | BLTU | Branch if Less Than, Unsigned | `if (x[rs1] <u x[rs2]) pc = pc + sext(offset)` |
| imm[12\|10:5] | rs2 | rs1 | 111 | imm[4:1\|11] | 1100011 | BGEU | Branch if Greater or Equal, Unsigned | `if (x[rs1] >=u x[rs2]) pc = pc + sext(offset)` |
| imm[11:0] | | rs1 | 000 | rd | 0000011 | LB | Load Byte | Loads 8 bits and sign-extends them: `x[rd] = sext(M[x[rs1] + sext(imm)][7:0])` |
| imm[11:0] | | rs1 | 001 | rd | 0000011 | LH | Load Halfword | Loads 16 bits and sign-extends them: `x[rd] = sext(M[x[rs1] + sext(imm)][15:0])` |
| imm[11:0] | | rs1 | 010 | rd | 0000011 | LW | Load Word | Loads 32 bits: `x[rd] = M[x[rs1] + sext(imm)][31:0]` |
| imm[11:0] | | rs1 | 100 | rd | 0000011 | LBU | Load Byte Unsigned | Loads 8 bits and zero-extends them: `x[rd] = zext(M[x[rs1] + sext(imm)][7:0])` |
| imm[11:0] | | rs1 | 101 | rd | 0000011 | LHU | Load Halfword Unsigned | Loads 16 bits and zero-extends them: `x[rd] = zext(M[x[rs1] + sext(imm)][15:0])` |
| imm[11:5] | rs2 | rs1 | 000 | imm[4:0] | 0100011 | SB | Store Byte | Stores the low 8 bits of `rs2`: `M[x[rs1] + sext(imm)][7:0] = x[rs2][7:0]`. The immediate is `{imm[11:5], imm[4:0]}`. |
| imm[11:5] | rs2 | rs1 | 001 | imm[4:0] | 0100011 | SH | Store Halfword | Stores the low 16 bits of `rs2`: `M[x[rs1] + sext(imm)][15:0] = x[rs2][15:0]` |
| imm[11:5] | rs2 | rs1 | 010 | imm[4:0] | 0100011 | SW | Store Word | Stores all 32 bits of `rs2`: `M[x[rs1] + sext(imm)][31:0] = x[rs2][31:0]` |
| imm[11:0] | | rs1 | 000 | rd | 0010011 | ADDI | Add Immediate | `x[rd] = x[rs1] + sext(imm)`. Overflow wraps. There is no SUBI; use a negative immediate. `ADDI x0, x0, 0` is the NOP. |
| imm[11:0] | | rs1 | 010 | rd | 0010011 | SLTI | Set Less Than Immediate (signed) | `x[rd] = (x[rs1] <s sext(imm)) ? 1 : 0` |
| imm[11:0] | | rs1 | 011 | rd | 0010011 | SLTIU | Set Less Than Immediate Unsigned | `x[rd] = (x[rs1] <u sext(imm)) ? 1 : 0`. The immediate is sign-extended first, then compared as an unsigned number. `SLTIU rd, rs1, 1` sets `rd` to 1 if `rs1` is zero (SEQZ). |
| imm[11:0] | | rs1 | 100 | rd | 0010011 | XORI | XOR Immediate | `x[rd] = x[rs1] XOR sext(imm)`. `XORI rd, rs1, -1` is a bitwise NOT. |
| imm[11:0] | | rs1 | 110 | rd | 0010011 | ORI | OR Immediate | `x[rd] = x[rs1] OR sext(imm)` |
| imm[11:0] | | rs1 | 111 | rd | 0010011 | ANDI | AND Immediate | `x[rd] = x[rs1] AND sext(imm)` |
| 0000000 | shamt | rs1 | 001 | rd | 0010011 | SLLI | Shift Left Logical Immediate | Shifts left by a constant, filling with zeros: `x[rd] = x[rs1] << shamt`. `shamt` (bits 24:20) is 0 to 31. |
| 0000000 | shamt | rs1 | 101 | rd | 0010011 | SRLI | Shift Right Logical Immediate | Shifts right by a constant, filling with zeros: `x[rd] = x[rs1] >>u shamt` |
| 0100000 | shamt | rs1 | 101 | rd | 0010011 | SRAI | Shift Right Arithmetic Immediate | Shifts right by a constant, copying the sign bit in: `x[rd] = x[rs1] >>s shamt`. Differs from SRLI only in funct7 (bit 30 set). |
| 0000000 | rs2 | rs1 | 000 | rd | 0110011 | ADD | Add | `x[rd] = x[rs1] + x[rs2]`. Overflow wraps. |
| 0100000 | rs2 | rs1 | 000 | rd | 0110011 | SUB | Subtract | `x[rd] = x[rs1] - x[rs2]`. Overflow wraps. |
| 0000000 | rs2 | rs1 | 001 | rd | 0110011 | SLL | Shift Left Logical | `x[rd] = x[rs1] << x[rs2][4:0]`. Only the low 5 bits of `rs2` give the shift amount. |
| 0000000 | rs2 | rs1 | 010 | rd | 0110011 | SLT | Set Less Than (signed) | `x[rd] = (x[rs1] <s x[rs2]) ? 1 : 0` |
| 0000000 | rs2 | rs1 | 011 | rd | 0110011 | SLTU | Set Less Than Unsigned | `x[rd] = (x[rs1] <u x[rs2]) ? 1 : 0`. `SLTU rd, x0, rs2` sets `rd` to 1 if `rs2` is non-zero (SNEZ). |
| 0000000 | rs2 | rs1 | 100 | rd | 0110011 | XOR | Exclusive OR | `x[rd] = x[rs1] XOR x[rs2]` |
| 0000000 | rs2 | rs1 | 101 | rd | 0110011 | SRL | Shift Right Logical | `x[rd] = x[rs1] >>u x[rs2][4:0]`, filling with zeros. |
| 0100000 | rs2 | rs1 | 101 | rd | 0110011 | SRA | Shift Right Arithmetic | `x[rd] = x[rs1] >>s x[rs2][4:0]`, copying the sign bit in. |
| 0000000 | rs2 | rs1 | 110 | rd | 0110011 | OR | OR | `x[rd] = x[rs1] OR x[rs2]` |
| 0000000 | rs2 | rs1 | 111 | rd | 0110011 | AND | AND | `x[rd] = x[rs1] AND x[rs2]` |
| fm \| pred \| succ | | rs1 | 000 | rd | 0001111 | FENCE | Memory and I/O Fence | Orders memory and I/O accesses as seen by other harts and devices: everything in the predecessor set (`pred`) is ordered before everything in the successor set (`succ`). Each of `pred` and `succ` has the bits I (device input), O (device output), R (memory read), W (memory write). `fm = 0000` is a normal fence. `rs1` and `rd` are reserved and must be zero. |
| 1000 \| 0011 \| 0011 | | 00000 | 000 | 00000 | 0001111 | FENCE.TSO | Fence, Total Store Ordering | A FENCE with `fm = 1000`, `pred = RW`, `succ = RW`. It orders earlier loads before later loads and stores, and earlier stores before later stores. It does not order an earlier store before a later load, which is what the TSO memory model already allows. |
| 0000 \| 0001 \| 0000 | | 00000 | 000 | 00000 | 0001111 | PAUSE | Pause hint | A FENCE encoding with `pred = W` and `succ` empty (defined by the Zihintpause extension). It hints that the hart should briefly slow down or yield, for example inside a spin-wait loop. It has no architectural effect, so it behaves like a NOP where unsupported. |
| 000000000000 | | 00000 | 000 | 00000 | 1110011 | ECALL | Environment Call | Requests a service from the execution environment (for example the OS or firmware) by raising an environment-call exception. How arguments and the call number are passed is defined by the ABI (Linux, for instance, uses `a7` for the system call number). |
| 000000000001 | | 00000 | 000 | 00000 | 1110011 | EBREAK | Environment Breakpoint | Raises a breakpoint exception and hands control to the debugging environment. Used by debuggers to stop execution. |

## Common pseudoinstructions

RV32I has no dedicated instructions for these. Assemblers expand them into the instructions above.

| Pseudo | Expands to | Meaning |
|---|---|---|
| `nop` | `addi x0, x0, 0` | Do nothing |
| `mv rd, rs` | `addi rd, rs, 0` | Copy a register |
| `li rd, imm` | `addi rd, x0, imm` (small) or `lui` + `addi` (large) | Load a constant |
| `not rd, rs` | `xori rd, rs, -1` | Bitwise NOT |
| `neg rd, rs` | `sub rd, x0, rs` | Negate |
| `seqz rd, rs` | `sltiu rd, rs, 1` | `rd = (rs == 0)` |
| `snez rd, rs` | `sltu rd, x0, rs` | `rd = (rs != 0)` |
| `j offset` | `jal x0, offset` | Unconditional jump |
| `jr rs` | `jalr x0, 0(rs)` | Jump to register |
| `ret` | `jalr x0, 0(x1)` | Return from function |
| `beqz rs, offset` | `beq rs, x0, offset` | Branch if zero |
| `bgt rs, rt, offset` | `blt rt, rs, offset` | Branch if greater (operands swapped) |
