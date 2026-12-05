-- VHDL Architecture for entity_name
-- which is part of the hobby project CHONK-RISC-V
-- Created by Ivar Lenner


LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;


ENTITY mall_comp IS

port (
		-- Globalt --
		clk, rst : in std_logic;

		-------- IN --------
		X : in bit; 

		-------- UT -------
		Y : out bit 
	);

END ENTITY mall_comp;

--- Beskrivning --- 
/*
Beskrivning? Länk till diagram?
*/

ARCHITECTURE behav OF mall_comp IS
BEGIN

    -- Kommentar
	Y <= not X;

END ARCHITECTURE behav;
