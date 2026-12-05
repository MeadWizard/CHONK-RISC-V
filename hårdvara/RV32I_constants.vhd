library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use IEEE.math_real.all;

package RV32I_constants is
    /* 

    alla siffror är en mindre eftersom att vid dekleraringen 
    av en signal 0-indexeras bitarna

    I dokumentationen "Instruction Set Manual, Volume I" används termen
    XLEN istället för det jag här kallar register Width. 

    Om man ska byta från XLEN 32 till 64 behöver man ändra alla de 
    konstanter som inte beror på XLEN och även XLEN såklart.

    Man behöver även ändra i:
    * RM.vhd
    ...med flera

    */

    constant XLEN : integer := 32; -- RV32I

    -- Collection of bits: instruction word for example.
    subtype bit_word_t is std_logic_vector(XLEN-1 downto 0);

    -- A number to do math with: register data for example.
    subtype num_word_t is unsigned(XLEN-1 downto 0);

    -- Simulation constants
    constant clk_cycle : TIME := 10 ns;
    constant half_clk_cycle : TIME := 5 ns;

    ------- Register Constants ------- 

    constant register_data_width : integer := XLEN-1; -- 31 downto 0
    
    constant n_xregisters : integer := 31; -- 0 to 31 -- xregister are general purpose registers

    constant reg_adress_width : integer := integer(log2(real(n_xregisters))); -- log2(32)=5 

    subtype register_index_t is std_logic_vector(reg_adress_width-1 downto 0);  -- 4 downto 0

    ------- Instruction Constants -------
    
    constant instruction_width : integer := XLEN-1; -- 31 downto 0

    constant opcode_width : integer := 7;

    subtype opcode_t is std_logic_Vector(opcode_width-1 downto 0);

    -- constant name : integer := number; --

end package;