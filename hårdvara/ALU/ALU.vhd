library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.RV32I_constants.all;

entity ALU_comp is
	port (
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
end ALU_comp;


architecture behav of ALU_comp is

	signal valueA : num_word_t;
	signal valueB : num_word_t;
	-- XLEN pga en extra bit för carry/overflow
	signal temp   : unsigned(XLEN downto 0); 
	signal result : num_word_t := (others => '0');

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

	alias control_signal_immeadiate is control_signals(3);
	alias control_signal_aluop is control_signals(2 downto 0);

	begin

	-- process_p are process names

	valuea_p : valueA <= regA;

	----- MUX för en immeadiate eller ingen -----
	valueb_p : with control_signal_immeadiate select

		valueB 	<= 	regB 			when '0',
					digitC 			when '1',
					(others => '0') when others;

	----- OPERATIONER ----
	temp_p : with control_signal_aluop select

		temp <= ('0' & valueA) + ('0' & valueB) when ADD_c,
				('0' & valueA) - ('0' & valueB) when SUB_c,
				(others => '0') when others;

	result_p : with control_signal_aluop select

		result <= temp(31 downto 0) 		when ADD_c,
				temp(31 downto 0) 			when SUB_c,
				valueA(30 downto 0) & '0' 	when LSL_c,
				'0' & valueA(31 downto 1) 	when LSR_c, 
				valueA and valueB 			when AND_c,
				valueA or valueB 			when OR_c,
				(others => '0') when others;
		

	----- FLAGGOR -----
	cflag_p : with control_signal_aluop select
		C <= temp(31+1) when ADD_c,
			 temp(31+1) when SUB_c,
			 '0' when others;

	/*
	vflag_p : V <= '1' when ((valueA(31) xor valueB(31)) = '0') and ((valueA(31) xor temp(31)) = '1') 
			 and (ADD_c = control_signal_aluop or SUB_c = control_signal_aluop) 
			 else '0';
	*/

	vflag_p : V <= '1' when ((valueA(31) xor valueB(31)) = '0') and ((valueA(31) xor temp(31)) = '1') 
			 and (ADD_c = control_signal_aluop or SUB_c = control_signal_aluop) 
			 else '0';

	nflag_p : N <= '1' when result(31) = '1' else '0';
	
	zflag_p : Z <= '1' when (std_logic_vector(result) = X"00000000") else '0'; -- and (cNOP /= control_signal_aluop))

	----- D2 ------
	output_register_p : process(clk)
	begin
		if rising_edge(clk) then
			if rst='1' then
				D2 <= (others => '0');
			else
				D2 <= result;
			end if;
		end if;
	end process;

end architecture;