library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.RV32I_constants.all;

entity ALU_tb is
end ALU_tb;

architecture sim of ALU_tb is

	component ALU_comp is
	port(
		-- Globalt --
		clk, rst : in std_logic;

		-------- IN --------
		regA : in num_word_t;
		regB : in num_word_t;
		digitC : in num_word_t;
		control_signals : in std_logic_vector(3 downto 0); 
		-- control_signals msb representerar immeadiate

		-------- UT -------
		Z : out std_logic; -- 1 då resultatet är 0
		N : out std_logic; -- 1 då msb = 1
		V : out std_logic; -- 1 vid overflow
		C : out std_logic; -- 1 vid carry
		D2 : out num_word_t
	);
	end component;

	signal tb_clk, tb_rst : std_logic;
	
	signal tb_regA : num_word_t;
	signal tb_regB : num_word_t;
	signal tb_digitC : num_word_t;
	signal tb_control_signals : std_logic_vector(3 downto 0);

	signal tb_Z, tb_N, tb_V, tb_C : std_logic;
	signal tb_D2 : num_word_t;

	----- konstanter för ALU kontrollsignaler -----
	-- baserat på sida 604 (585) i volume 1 av inst. set manual
	-- stega igenom alla 42 inst. och inse att inga 
	-- andra definieras av rv32i
	-- NOP, bitvis NOT och negation (i.e 1 -> -1) kan göras med 
	-- nedanstående funktionalitet också !!!
	constant ADD_c : std_logic_vector(2 downto 0) := 	"001"; -- ALU ADD
	constant XOR_c : std_logic_vector(2 downto 0) := 	"010"; -- ALU XOR
	constant OR_c : std_logic_vector(2 downto 0) := 	"011"; -- ALU OR
	constant AND_c : std_logic_vector(2 downto 0) := 	"100"; -- ALU AND
	constant LSL_c : std_logic_vector(2 downto 0) := 	"101"; -- ALU LSL		
	constant LSR_c : std_logic_vector(2 downto 0) := 	"110"; -- ALU AND	
	constant SUB_c  : std_logic_vector(2 downto 0) := 	"111"; -- ALU OR

begin

	UUT : ALU_comp port map(
		clk => tb_clk,
		rst => tb_rst,

		regA => tb_regA,
		regB => tb_regB,
		digitC => tb_digitC,
		control_signals => tb_control_signals,
		
		Z => tb_Z,
		N => tb_N,
		V => tb_V,
		C => tb_C,
		D2 => tb_D2
	);
	
	process
	begin
	for i in 0 to 10 loop
		tb_clk <= '0';
		wait for half_clk_cycle;
		tb_clk <= '1';
		wait for half_clk_cycle;
	end loop;
	end process;

	process

		variable passed : BOOLEAN := TRUE;
		
	begin

		report "";
		report HT & HT & "Starting simulation...";
        report "";
        
        -- Reset
        tb_rst <= '1';
		wait for clk_cycle;
		tb_rst <= '0';

		----- TEST ADD -----

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"00000006";
    	tb_regB <= X"00000003";
		tb_digitC <= X"00000001";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000009" then
            report HT & HT & "Test ADD pass...";
        else
            report HT & HT & "Test ADD FAIL!!!" severity error;
            passed := FALSE;
        end if;
	
		tb_control_signals <= "1" & ADD_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	if tb_D2 = X"00000007" then
            report HT & HT & "Test ADDI pass...";
        else
            report HT & HT & "Test ADDI FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST SUB -----
		
		tb_control_signals <= "0" & SUB_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	if tb_D2 = X"00000003" then
            report HT & HT & "Test SUB pass...";
        else
            report HT & HT & "Test SUB FAIL!!!" severity error;
            passed := FALSE;
        end if;
	
		tb_control_signals <= "1" & SUB_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	if tb_D2 = X"00000005" then
            report HT & HT & "Test SUBI pass...";
        else
            report HT & HT & "Test SUBI FAIL!!!" severity error;
            passed := FALSE;
        end if;

		/*
		----- TEST MUL -----

		report HT & "Testing Multiplication" severity note;

		tb_control_signals <= "0" & cMUL;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	assert (
    	  tb_D2 = X"00000012"
    	)
    	report "Multiplication FAILED."
    	severity error;

		tb_control_signals <= "1" & cMUL;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	assert (
    	  tb_D2 = X"00000006"
    	)
    	report "Multiplication Immediate FAILED."
    	severity error;
		*/

		----- TEST LSL -----

		tb_control_signals <= "0" & LSL_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
		if tb_D2 = X"0000000C" then
            report HT & HT & "Test LSL pass...";
        else
            report HT & HT & "Test LSL FAIL!!!" severity error;
            passed := FALSE;
        end if;
	
		tb_control_signals <= "1" & LSL_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;

		if tb_D2 = X"0000000C" then
            report HT & HT & "Test LSLI pass...";
        else
            report HT & HT & "Test LSLI FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST LSR -----

		tb_control_signals <= "0" & LSR_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	
		if tb_D2 = X"00000003" then
            report HT & HT & "Test LSR pass...";
        else
            report HT & HT & "Test LSR FAIL!!!" severity error;
            passed := FALSE;
        end if;
	
		tb_control_signals <= "1" & LSR_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	
		if tb_D2 = X"00000003" then
            report HT & HT & "Test LSRI pass...";
        else
            report HT & HT & "Test LSRI FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST AND -----
	
		tb_control_signals <= "0" & AND_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;

    	if tb_D2 = X"00000002" then
            report HT & "Test AND pass...";
        else
            report HT & "Test AND FAIL!!!" severity error;
            passed := FALSE;
        end if;
	
		tb_control_signals <= "1" & AND_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	
		if tb_D2 = X"00000000" then
            report HT & "Test ANDI pass...";
        else
            report HT & "Test ANDI FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST OR -----
	
		tb_control_signals <= "0" & OR_c;
    	wait until rising_edge(tb_clk);
		wait for half_clk_cycle;
    	if tb_D2 = X"00000007" then
            report HT & "Test OR pass...";
        else
            report HT & "Test OR FAIL!!!" severity error;
            passed := FALSE;
        end if;
	
		tb_control_signals <= "1" & OR_c;
		wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;
        if tb_D2 = X"00000007" then
            report HT & "Test ORI pass...";
        else
            report HT & "Test ORI FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST Z-FLAG -----
		-- 1 då resultatet av alun är 0
		
		report "";

		tb_control_signals <= "0" & SUB_c;
		tb_regA <= X"00000006";
    	tb_regB <= X"00000006";
		tb_digitC <= X"00000000";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000000" and tb_Z = '1' then
            report HT & "Test1 Z-flag pass...";
        else
            report HT & "Test1 Z-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		tb_control_signals <= "1" & SUB_c;
		tb_regA <= X"00000006";
    	tb_regB <= X"00000000";
		tb_digitC <= X"00000006";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000000" and tb_Z = '1' then
            report HT & "Test2 Z-flag pass...";
        else
            report HT & "Test2 Z-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST N-FLAG -----
		-- 1 då resultatets MSB är 1 dvs kan tolkas negativt

		report "";

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"00000006";
    	tb_regB <= X"80000006";
		tb_digitC <= X"80000021";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"8000000C" and tb_N = '1' then
            report HT & "Test1 N-flag pass...";
        else
            report HT & "Test1 N-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;
		
		tb_control_signals <= "1" & ADD_c;
    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"80000027" and tb_N = '1' then
            report HT & "Test2 N-flag pass...";
        else
            report HT & "Test2 N-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST V-FLAG -----
		-- 1 då vid en overflow av 2-komplementstal
		
		report "";

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"00100001";
    	tb_regB <= X"FFFFFFFF";
		tb_digitC <= X"FFF00000";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00100000" and tb_V = '0' then
            report HT & "Test1 V-flag pass...";
        else
            report HT & "Test1 V-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;
		
		tb_control_signals <= "1" & ADD_c;
    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000001" and tb_V = '0' then
            report HT & "Test2 V-flag pass...";
        else
            report HT & "Test2 V-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"7FFFFFFF";
    	tb_regB <= X"00000001";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"80000000" and tb_V = '1' then
            report HT & "Test3 V-flag pass...";
        else
            report HT & "Test3 V-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"80000000";
    	tb_regB <= X"80000000";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000000" and tb_V = '1' then
            report HT & "Test4 V-flag pass...";
        else
            report HT & "Test4 V-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		----- TEST C-FLAG -----
		-- 1 då temps MSB är 1 dvs vid en overflow
		
		report "";

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"00100001";
    	tb_regB <= X"FFFFFFFF";
		tb_digitC <= X"FFF00000";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00100000" and tb_C = '1' then
            report HT & "Test1 C-flag pass...";
        else
            report HT & "Test1 C-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;
		
		tb_control_signals <= "1" & ADD_c;
    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000001" and tb_C = '1' then
            report HT & "Test2 C-flag pass...";
        else
            report HT & "Test2 C-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"7FFFFFFF";
    	tb_regB <= X"00000001";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"80000000" and tb_C = '0' then
            report HT & "Test3 C-flag pass...";
        else
            report HT & "Test3 C-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

		tb_control_signals <= "0" & ADD_c;
		tb_regA <= X"80000000";
    	tb_regB <= X"80000000";

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_D2 = X"00000000" and tb_C = '1' then
            report HT & "Test4 C-flag pass...";
        else
            report HT & "Test4 C-flag FAIL!!!" severity error;
            passed := FALSE;
        end if;

        ------ Avslut ------

        if passed then
            report "";
            report HT & "All tests passed.";
            report "";
        else
            report "";
            report HT & "Atleast one test FAILED.";
            report "";
        end if;

        report HT & HT & "Stopping simulation...";
		report "";

        wait; -- vänta förevigt, stannar simulering
	end process;
		
end architecture;
