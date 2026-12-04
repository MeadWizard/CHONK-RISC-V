# ============================================================
# Makefile för GHDL-simulering
# Användning:
#   make          - kompilerar, länkar och kör simuleringen
#   make wave     - öppnar vågformen i GTKWave
#   make clean    - tar bort genererade filer
# ============================================================

# --- ÄNDRA DESSA ---------------------------------------------

# VHDL-filer som ska kompileras (design först, testbänk sist)
FILES = ../RV32I_constants.vhd RM.vhd RM_tb.vhd

# Namnet på testbänkens entity
TB = RM_tb

# Hur länge simuleringen ska köras
STOP = 1us

# Namn på vågformsfilen
VCD = out.vcd

# -------------------------------------------------------------

# Standardmål: kör hela kedjan
all: run

# Analyze: kompilera filerna (skapar .cf-fil)
analyze:
	ghdl -a --std=08 $(FILES)

# Elaborate: länka ihop komponenter för simulering
elaborate: analyze
	ghdl -e --std=08 $(TB)

# Run: kör simuleringen och skapa vcd-fil
run: elaborate
	ghdl -r --std=08 $(TB) --stop-time=$(STOP) --vcd=$(VCD)

# Öppna vågformen i Surfer (VSCode-tillägg)
wave: run
	code $(VCD)

# Städa bort genererade filer
clean:
#Windows
	-del /Q *.cf *.o $(VCD) $(TB).exe
#Linux
#rm -f *.cf *.o $(VCD) $(TB)

.PHONY: all analyze elaborate run wave clean