# ============================================================
# Makefile för GHDL-simulering
# Användning:
#   make          - kompilerar, länkar och kör simuleringen
#   make wave     - öppnar vågformen i GTKWave
#   make clean    - tar bort genererade filer
# ============================================================

# --- ÄNDRA DESSA ---------------------------------------------

# VHDL-filer som ska kompileras (design först, testbänk sist)
FILES = ../RV32I_constants.vhd mall.vhd mall_tb.vhd

# Namnet på testbänkens entity
TB = mall_tb

# Hur länge simuleringen ska köras
STOP = 100ns

# Namn på vågformsfilen
VCD = work-out.vcd

# -------------------------------------------------------------

# --- OS-detektering (rör ej) ---------------------------------
# Windows sätter miljövariabeln OS=Windows_NT
ifeq ($(OS),Windows_NT)
    EXE = .exe
    ifdef MSYSTEM
        # Git Bash / MSYS2: Unix-liknande skal, rm finns
        RM = rm -f
    else
        # cmd.exe / PowerShell
        RM = del /Q /F
        NULL = 2>nul
    endif
else
    # Linux / macOS / WSL
    EXE =
    RM = rm -f
endif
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
	ghdl -r --std=08 $(TB) --stop-time=$(STOP) --vcd=$(VCD) --assert-level=error

# Debug: hitta vad som orskar dina varningar, stannar vid första varning
debug: elaborate
	ghdl -r --std=08 $(TB) --stop-time=$(STOP) --vcd=$(VCD) --assert-level=warning --backtrace-severity=warning

# Öppna vågformen i Surfer (VSCode-tillägg)
wave: run
	code $(VCD)

# Städa bort genererade filer (fungerar på Windows och Linux)
clean:
	-$(RM) *.cf *.o $(VCD) $(TB)$(EXE) $(NULL)

.PHONY: all analyze elaborate run wave clean