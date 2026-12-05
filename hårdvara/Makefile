# ============================================================
# ÖVERGRIPANDE Makefile för GHDL-simulering av PROJEKTET
#
# Användning:
#   make          - Simulera ALLA enskilda moduler i deras mappar
# 	make clean 	  - Ta bort .cf- och .vcd- och .log-filer i denna mapp
# ============================================================

# --- OS-detektering ------------------------------------------
# Windows sätter miljövariabeln OS=Windows_NT
ifeq ($(OS),Windows_NT)
    EXE = .exe
    ifdef MSYSTEM
        # Git Bash / MSYS2: Unix-liknande skal, rm finns
        RM = rm -f
		CAT = cat
    else
        # cmd.exe / PowerShell
        RM = del /Q /F
        NULL = 2>nul
		CAT = type
    endif
else
    # Linux / macOS / WSL
    EXE =
    RM = rm -f
	CAT = cat
endif
# -------------------------------------------------------------

# Standardmål: Simulera alla enskilda moduler
sim-all: sim-rm sim-alu 

# Simulera registerminne
sim-rm:
	@-make --no-print-directory -C RM > sim-rm.log 2>&1 && echo RM: PASSED|| ($(CAT) sim-rm.log && echo RM: FAILED)
	@-$(RM) sim-rm.log $(NULL)

# Simulera aritmetiska logiska enheten
sim-alu:
	@-make --no-print-directory -C ALU > sim-alu.log 2>&1 && echo ALU: PASSED|| ($(CAT) sim-alu.log && echo ALU: FAILED)
	@-$(RM) sim-alu.log $(NULL)

# Simulera nästa modul!!!
#sim-MODULE:
#	@-make --no-print-directory -C MODULE > sim-MODULE.log 2>&1 && echo MODULE: PASSED|| ($(CAT) sim-MODULE.log && echo MODULE: FAILED)
#	@-$(RM) sim-MODULE.log $(NULL)

# Clean: ta bort alla .log .vcd .cf filer som råkar vara i denna mapp MEN inte nästlat
clean:
	-$(RM) *.cf *.vcd *.log

# Lägg till nästa modul!!!
.PHONY: sim-all clean sim-rm sim-alu 