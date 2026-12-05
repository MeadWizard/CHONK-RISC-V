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
	for i in 0 to 450 loop
		tb_clk <= '0';
		wait for 5 ns;
		tb_clk <= '1';
		wait for 5 ns;
	end loop;
	end process;

	process

		variable passed : BOOLEAN := TRUE;
		
	begin

		report " " & HT & "Starting simulation...";
        report "";
        
        -- Reset
        tb_rst <= '1';
		wait for 2 ns;
		tb_rst <= '0';

		----- TEST 1 -----

		report HT & "Testing Addition" severity note;
	
		tb_control_signals <= "0" & cADD;
		tb_regA <= X"0006";
    	tb_regB <= X"0003";
		tb_digitC <= X"0001";
    	wait until rising_edge(tb_clk);
    	wait for 1 ns;
		assert (
    	  tb_D2 = X"0009"
    	)
    	report "Addition FAILED."
    	severity error;
	
		tb_control_signals <= "1" & cADD;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0007"
    	)
    	report "Addition Immediate FAILED."
    	severity error;

		----- TEST 2 -----
		
		report HT & "Testing Subtraction" severity note;

		tb_control_signals <= "0" & cSUB;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0003"
    	)
    	report "Subtraction FAILED."
    	severity error;
	
		tb_control_signals <= "1" & cSUB;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0005"
    	)
    	report "Subtraction Immediate FAILED."
    	severity error;

		----- TEST 3 -----

		report HT & "Testing Multiplication" severity note;

		tb_control_signals <= "0" & cMUL;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0012"
    	)
    	report "Multiplication FAILED."
    	severity error;

		tb_control_signals <= "1" & cMUL;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0006"
    	)
    	report "Multiplication Immediate FAILED."
    	severity error;

		----- TEST 4 -----

		report HT & "Testing LSL" severity note;
	
		tb_control_signals <= "0" & cLSL;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"000C"
    	)
    	report "Logical Shift Left FAILED."
    	severity error;
	
		tb_control_signals <= "1" & cLSL;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"000C"
    	)
    	report "Logical Shift Left (Immeadiate) FAILED."
    	severity error;

		----- TEST 5 -----

		report HT & "Testing LSR" severity note;
	
		tb_control_signals <= "0" & cLSR;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0003"
    	)
    	report "Logical Shift Right FAILED."
    	severity error;
	
		tb_control_signals <= "1" & cLSR;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0003"
    	)
    	report "Logical Shift Right (Immeadiate) FAILED."
    	severity error;

		----- TEST 6 -----

		report HT & "Testing AND" severity note;
	
		tb_control_signals <= "0" & cAND;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0002"
    	)
    	report "And FAILED."
    	severity error;
	
		tb_control_signals <= "1" & cAND;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0000"
    	)
    	report "AND (Immeadiate) FAILED."
    	severity error;

		----- TEST 7 -----
	
		report HT & "Testing OR" severity note;

		tb_control_signals <= "0" & cOR;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0007"
    	)
    	report "Or FAILED."
    	severity error;
	
		tb_control_signals <= "1" & cOR;
    	wait until rising_edge(tb_clk);
		wait for 1 ns;
    	assert (
    	  tb_D2 = X"0007"
    	)
    	report "OR (Immeadiate) FAILED."
    	severity error;
		
		wait; -- wait forever, will finish simulation
	end process;
		
end architecture;
