library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.RV32I_constants.all;

entity RM_comp is
	port(
		-- Globalt --
		clk, rst : in std_logic;

		-- Keyboard --
		KB_scancode : in std_logic_vector(7 downto 0);
		KB_interrupt : in std_logic;
		
		-------- IN --------
		IR1 : in bit_word_t; -- Dataforwarding?
		IR2 : in bit_word_t; -- Det som används
		Indata : in num_word_t; 
		CU_write_enable : in std_logic;
		
		-------- UT -------
		regA_out : out num_word_t;
		regB_out : out num_word_t
	);
end RM_comp;

architecture behav of RM_comp is

	-- Memory
	type RM_t is array(0 to n_xregisters) of num_word_t;
	signal RM : RM_t := (others => (others => '0'));

	-- Source Register (rs) & Destination Register (ds) of operation
	alias rs1 : register_index_t is IR2(19 downto 15);
	alias rs2 : register_index_t is IR2(24 downto 20); 
	alias rd : register_index_t is IR2(11 downto 7); 

begin

	process(clk)
	begin
		
		if rising_edge(clk) then
			
			if (rst = '1') then

				RM <= (others => (others => '0'));

			elsif CU_write_enable = '1' then
				
				-- Första och sista registret är reserverat
				if (not (rd = "00000" or rd = "11111")) then

					RM(to_integer(unsigned(rd))) <= indata;

				end if;
			
			end if;
			
			if KB_interrupt = '1' then

				-- PS2 inmatning skrivs alltid till r15
				RM(15)(7 downto 0) <= unsigned(KB_scancode);
			
			end if;
		
		end if;	
	end process;

	-- Läsning av register, två utgångar
	regA_out <= RM(to_integer(unsigned(rs1))); 
	regB_out <= RM(to_integer(unsigned(rs2)));


end architecture;
