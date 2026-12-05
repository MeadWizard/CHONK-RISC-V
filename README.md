# CHONK-RISC-V

![Jättevacker logga för hobbyprojektet](chonkriscv.png "Logga") 

### Sammanfattning

Projektet, Chonk-RISC-V, är en processorkärna (för FPGA syntetisering) som implementerar en RISC-V instruktionsuppsättning (***RV32I*** Maj 2010 UC Berkeley). Målet är kompabilitet med specifikationen och verifierabarhet genom tester.

Projektet bygger vidare på ett grupparbete från en kurs i datorkonstruktion där vi designade en processor som var anpassad för att spela Othello. Den processorn bestod av en 2-stegs pipeline och var uppdelat i program och dataminne, dvs hade en Harvard-arkitektur. Den hade ingen "Data-Forwarding" vilket innebar att många NOP:s behövde petas in manuellt efter vissa instruktioner i assembly-programmet som skulle exekveras på processorn.

| Status        |               |
|---|---|
| Design        | Pågår         |
| Simulering    | Pågår         |
| Syntes        | Ej påbörjad   |
| FPGA-körning  | Ej påbörjad   |

Giltiga statusvärden är ej *påbörjad*, *pågår*, *klar*, samt *klar och testad*.

### Verifiering

Verifieringen av att detta projekt uppfyller kriterierna för att räknas som RV32I-kompatibel kommer vara icke-formell/funktionell verifiering främst genom egna enhetstester genom testbänkar. Projektet ska även verifieras med officiella kompatibilitetstester i form av ```riscv-arch-test```. För att använda de testerna behöver man tydligen skriva ett plugin för att tala of hur kärnan startas och och minnessignaturer utläses. Efter det om jag känner mig riktigt tuff så kanske det blir formell matematisk verifiering vad det nu innebär, men det låter coolt!
  
## Struktur för projektet

Projektet producerar tre delar:

- Dokumentationsdelen 
``` ./dokument ```- (Kravspecifikation, Designspecifikation & Teknisk Dokumentation)
- Hårdvarudelen 
``` ./hårdvara ``` - (Datorkonstruktionen: Design och Testbänkar skrivna i VHDL)
- Mjukvarudelen 
``` ./mjukvara ```- (Den uppkommna koden i det egna assembly-språket framtaget)

## Blockdiagram för hårdvara

...

![Block diagram](Pipelinead_dator_detalj_2.0.png "Block Diagram") 



# Utvecklings-Guide

## Set-up GHDL/ModelSim

Jag har valt att testa projektutveckling med open-source alternativ som [GHDL](https://github.com/ghdl/ghdl) för VHDL-simulering och VSCode tillägget Surfer för visualisering av simuleringarna. Alternativt går det också att simulera och visualisera signaler med ModelSim, och där fann jag det lättast att ta [ModelSim - Intel FPGA Starter Edition 2020.1](https://www.altera.com/downloads/simulation-tools/modelsim-fpgas-standard-edition-software-version-18-1). Om man har glömt eller inte vet hur man jobbar med ModelSim kan jag tipsa om att man kollar på [denna video](https://www.youtube.com/watch?v=9mpRF6bAY1g).

Ladda ner GHDL på [Windows](https://winstall.app/apps/ghdl.ghdl.ucrt64.mcode):
```
winget install -e --id ghdl.ghdl.ucrt64.mcode GnuWin32.Make
```

Ladda ner GHDL på Ubuntu/Debian: 
```
sudo apt update
sudo apt install GHDL make
```

Ladda ner GHDL på Arch:
```
sudo pacman -S ghdl make
```

Verfiera med
```
ghdl --version
```

Kom ihåg att lägga till extensions för ***VHDL syntax highlighting***, ***TerosHDL*** (diagram-generering) och ***Surfer*** (vågformsvisualisering) i **VSCode**.

```
code --install-extension puorc.awesome-vhdl
code --install-extension teros-technology.teroshdl
code --install-extension surfer-project.surfer
```

TerosHDL kan användas för att generera blockdiagram från en vhdl-fil.

## Hur simulerar man med GHDL?

Man kan kompilera filer med hjälp av -a (för analyze) vilket MÅSTE göras i hierarkisk ordning (störst först). Man brukar kalla lägre hierarkiska entitys de som implementeras eller används i andra högre hierarkiska entitys. Så eftersom testbänkar implementerar det som ska testas gör att det testade (din "Unit Under Test") behöver kompileras först, därefter testbänken. Om jag använder/implementerar en mindre komponent inuti en större behöver de mindre kompileras först.

Typiskt Exempel:
```
# Analyze: Kompilera filer. Skapar en .cf-fil.
ghdl -a --std=08 vhdl-fil.vhdl vhdl-tb.vhdl

# Elaborate: Länka komponenter för simulering, skapa objekt.
ghdl -e --std=08 vhdl-entity-tb

# Run: Kör simulering med olika flaggor, vcd för format. Skapar en out.vcd-fil som kan öppnas med surfer
ghdl -r --std=08 vhdl-entity-tb --stop-time=1us --vcd=out.vcd 
```

För att kolla på simuleringen så öppnar du out.vcd i VSCode, då öppnas surfer automatiskt.

Om simuleringar ska köras flera gånger kan en surfer state-file (.surf.ron) skapas, så man slipper välja vilka signaler som man vill titta på om och om igen för sin testbänk.

Ett annat tips kan vara att automatisera det med en makefile likt 
```./hårdvara/_mall/Makefile```. Det går också att göra bash-script eller liknande men det är inte effektivt för flera utvecklare på olika maskiner eller för stora projekt. Observera att exemplet behöver ändras för make clean beroende på om du är på windows eller linux.

## Open source alternativ till grafisk design av hårdvara
HDLDesigner har vi kommit i kontakt med i kursen TSTE12 vid LiU, men det är dyrt och kräver licens genom högskola eller företag. Det enda alternativet jag hittat till detta är, [Digital](https://github.com/hneemann/digital), en utveckling av logicsim som används för utbildningssyfte. 

## Referensguide för VHDL
[Denna är rekommenderad från TSTE12](https://www.vhdl-online.de/). [Digilent verkade bra också](https://digilent.com/reference/programmable-logic/guides/getting-started-with-vhdl).

## Kodskelett/Mallar

Det finns också ett kodskelett man kan använda om man vill slippa skriva lite kod. (Se 
```./hårdvara/_mall/mall.vhd```)

## Projektstatus och checklista

hittas i ```./checklista.md```

## Simulera och testa

För att simulera och testa har jag börjat göra en makefile för varje submodul enligt ```./hårdvara/_mall/Makefile``` och dessa kan individuellt köras i varje submoduls mapp med ```make```. Men man kan också köra alla submodulers enskilda tester genom att köra ```./hårdvara/Makefile```. Om man börjar på en ny submodul kan man alltså lägga till så att den submodulen kan köras från ```./hårdvara/Makefile```, annars körs inte den tillsammans med alla andra som den ska.