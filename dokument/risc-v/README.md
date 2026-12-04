## Förklaring

Hitta den senaste uppdaterade versionen av instruktionssetet: 
https://docs.riscv.org/reference/home/index.html

PDF:s i denna mapp är hämtade från ovan länk.

* Instruction Set Manual, Volume I - basen
* Instruction Set Manual, Volume II - för att göra OS-kompatibelt

Relevant för mig är volume I, kapitel 1 och 36.

## Andra relevant länkar:

Testa din processor:

https://medium.com/@iqrajawad4559/verifying-the-rv32i-processor-directed-automated-testbenches-c97df7fad6f2

## Kommentar om instruktionssetet

Något jag tyckte var konstigt precis är att det finns 42 olika instruktioner i RV32I,
men endast 11 distinkta opkoder. De som delar opkod har ungefär samma dataväg dvs gör
ungefär samma sak.

Jag TROR att anledningen till att det finns mycket redundans är för att man till exempel ska kunna utvidga 
från RV32I till RV32IM för multiplicering och dividerings-instruktioner. Hade alla tillägg använts hade 
jag gissat på att redundansen i instruktionsordet hade minskat för det finns mycket mer instruktioner.

| Tecken | Namn | Vad som tilläggs
|---|---|---|
|M|	Multiply/divide	| MUL, MULH, MULHSU, MULHU, DIV, DIVU, REM, REMU
|A|	Atomics	LR/SC and AMO instructions | (A = Zalrsc + Zaamo)
|F|	Single-precision float	| 32 FP registers, FADD.S, FLW and so on
|D|	Double-precision float	| Requires F
|Q|	Quad-precision float	| Requires D
|C|	Compressed |	16-bit encodings of common instructions
|B|	Bit manipulation |	A bundle of Zba + Zbb + Zbs
|V|	Vector |	Scalable vector instructions
|H|	Hypervisor |	Virtualization (privileged architecture)

Source: The RISC-V Instruction Set Manual, Volume I, Chapter 36 (RV32/64G Instruction Set Listings).

Note: Markdown has no column spans, so a field that spans several columns sits in its first column and the cells it covers are left blank.

## RV32I Instruction formats

| 31:25 | 24:20 | 19:15 | 14:12 | 11:7 | 6:0 | Type |
|---|---|---|---|---|---|---|
| funct7 | rs2 | rs1 | funct3 | rd | opcode | R type |
| imm[11:0] | | rs1 | funct3 | rd | opcode | I-type |
| imm[11:5] | rs2 | rs1 | funct3 | imm[4:0] | opcode | S-type |
| imm[12\|10:5] | rs2 | rs1 | funct3 | imm[4:1\|11] | opcode | B-type |
| imm[31:12] | | | | rd | opcode | U-type |
| imm[20\|10:1\|11\|19:12] | | | | rd | opcode | J-type |

## RV32I Base Instruction Set

| 31:25 | 24:20 | 19:15 | 14:12 | 11:7 | 6:0 | Instruction |
|---|---|---|---|---|---|---|
| imm[31:12] | | | | rd | 0110111 | LUI |
| imm[31:12] | | | | rd | 0010111 | AUIPC |
| imm[20\|10:1\|11\|19:12] | | | | rd | 1101111 | JAL |
| imm[11:0] | | rs1 | 000 | rd | 1100111 | JALR |
| imm[12\|10:5] | rs2 | rs1 | 000 | imm[4:1\|11] | 1100011 | BEQ |
| imm[12\|10:5] | rs2 | rs1 | 001 | imm[4:1\|11] | 1100011 | BNE |
| imm[12\|10:5] | rs2 | rs1 | 100 | imm[4:1\|11] | 1100011 | BLT |
| imm[12\|10:5] | rs2 | rs1 | 101 | imm[4:1\|11] | 1100011 | BGE |
| imm[12\|10:5] | rs2 | rs1 | 110 | imm[4:1\|11] | 1100011 | BLTU |
| imm[12\|10:5] | rs2 | rs1 | 111 | imm[4:1\|11] | 1100011 | BGEU |
| imm[11:0] | | rs1 | 000 | rd | 0000011 | LB |
| imm[11:0] | | rs1 | 001 | rd | 0000011 | LH |
| imm[11:0] | | rs1 | 010 | rd | 0000011 | LW |
| imm[11:0] | | rs1 | 100 | rd | 0000011 | LBU |
| imm[11:0] | | rs1 | 101 | rd | 0000011 | LHU |
| imm[11:5] | rs2 | rs1 | 000 | imm[4:0] | 0100011 | SB |
| imm[11:5] | rs2 | rs1 | 001 | imm[4:0] | 0100011 | SH |
| imm[11:5] | rs2 | rs1 | 010 | imm[4:0] | 0100011 | SW |
| imm[11:0] | | rs1 | 000 | rd | 0010011 | ADDI |
| imm[11:0] | | rs1 | 010 | rd | 0010011 | SLTI |
| imm[11:0] | | rs1 | 011 | rd | 0010011 | SLTIU |
| imm[11:0] | | rs1 | 100 | rd | 0010011 | XORI |
| imm[11:0] | | rs1 | 110 | rd | 0010011 | ORI |
| imm[11:0] | | rs1 | 111 | rd | 0010011 | ANDI |
| 0000000 | shamt | rs1 | 001 | rd | 0010011 | SLLI |
| 0000000 | shamt | rs1 | 101 | rd | 0010011 | SRLI |
| 0100000 | shamt | rs1 | 101 | rd | 0010011 | SRAI |
| 0000000 | rs2 | rs1 | 000 | rd | 0110011 | ADD |
| 0100000 | rs2 | rs1 | 000 | rd | 0110011 | SUB |
| 0000000 | rs2 | rs1 | 001 | rd | 0110011 | SLL |
| 0000000 | rs2 | rs1 | 010 | rd | 0110011 | SLT |
| 0000000 | rs2 | rs1 | 011 | rd | 0110011 | SLTU |
| 0000000 | rs2 | rs1 | 100 | rd | 0110011 | XOR |
| 0000000 | rs2 | rs1 | 101 | rd | 0110011 | SRL |
| 0100000 | rs2 | rs1 | 101 | rd | 0110011 | SRA |
| 0000000 | rs2 | rs1 | 110 | rd | 0110011 | OR |
| 0000000 | rs2 | rs1 | 111 | rd | 0110011 | AND |
| fm \| pred \| succ | | rs1 | 000 | rd | 0001111 | FENCE |
| 1000 \| 0011 \| 0011 | | 00000 | 000 | 00000 | 0001111 | FENCE.TSO |
| 0000 \| 0001 \| 0000 | | 00000 | 000 | 00000 | 0001111 | PAUSE |
| 000000000000 | | 00000 | 000 | 00000 | 1110011 | ECALL |
| 000000000001 | | 00000 | 000 | 00000 | 1110011 | EBREAK |
