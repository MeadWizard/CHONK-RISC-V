# RV32I Flags

**RV32I has no architectural status or condition-code flags** (such as Zero, Carry, Negative, or Overflow flags found in x86 or ARM).

Instead of updating a central flags register after arithmetic operations, the RISC-V RV32I specification handles comparisons and branching directly using general-purpose registers (`x0`–`x31`) to simplify out-of-order execution and pipelining.

## How RV32I Replaces Traditional Flags

* **Conditional Branches.** Branch instructions (`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`) compare two source registers directly and jump in a single instruction without reading a prior status register.
* **Boolean Comparisons.** Set-less-than instructions (`SLT`, `SLTU`, `SLTI`, `SLTIU`) write a `1` or `0` directly into a destination register (`rd`) instead of setting a flag bit.
* **Overflow & Carry Detection.** Arithmetic operations wrap around silently without trapping or setting flags. Software detects unsigned carry or signed overflow explicitly using comparison instructions:
  * **Unsigned Carry (`a + b`):** Perform `ADD sum, a, b`, then check `SLTU carry, sum, a` (`carry` becomes `1` if `sum < a`).
  * **Signed Overflow:** Checked using `SLT` instructions to verify if adding two numbers with the same sign produces a result with the opposite sign.
