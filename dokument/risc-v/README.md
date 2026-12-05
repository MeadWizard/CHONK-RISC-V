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