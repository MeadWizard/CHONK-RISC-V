library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.RV32I_constants.all;

entity RM_tb is
end RM_tb;

architecture sim of RM_tb is

    component RM_comp is
        port(
            -- Globalt --
            clk, rst : in std_logic;

            -- Keyboard --
            KB_scancode : in std_logic_vector(7 downto 0);
            KB_interrupt : in std_logic;
            
            -------- IN --------
            IR1 : in bit_word_t;
            IR2 : in bit_word_t; 
            Indata : in num_word_t; 
            CU_write_enable : in std_logic;
            
            -------- OUT -------
            regA_out : out num_word_t;
            regB_out : out num_word_t
        );
    end component;

    signal tb_clk : std_logic;
    signal tb_rst : std_logic;

    signal tb_kb_scancode : std_logic_vector(7 downto 0);
    signal tb_kb_interrupt : std_logic;

    signal tb_IR1 : bit_word_t;
    signal tb_IR2 : bit_word_t;
    signal tb_din : num_word_t;
    signal tb_we : std_logic;

    signal tb_regA_out : num_word_t;
    signal tb_regB_out : num_word_t;

begin

    UUT : RM_comp port map (
        clk => tb_clk,
        rst => tb_rst,
        kb_scancode => tb_kb_scancode,
        kb_interrupt => tb_kb_interrupt,
        IR1 => tb_IR1,
        IR2 => tb_IR2,
        indata => tb_din,
        CU_write_enable => tb_we,
        regA_out => tb_regA_out,
        regB_out => tb_regB_out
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

		----- TEST 1 -----
        -- testar att skriva till r8

		report HT & HT & "Test 1" severity note;
        
        tb_kb_scancode <= "00000000";
		tb_IR1 <= "0000000" & "00001" & "00001" & "000" & "00001" & "0000000";
		tb_IR2 <= "0000000" & "00001" & "00001" & "000" & "01000" & "0000000";
    	tb_din <= X"22222222"; -- på plats 8 
		tb_we <= '1';

    	wait until rising_edge(tb_clk);
    	wait for 1 ns;
		if tb_regA_out = X"00000000" and tb_regB_out = X"00000000" then
            report HT & HT & "Test 1 pass...";
        else
            report HT & HT & "Test 1 FAIL!!!" severity error;
            passed := FALSE;
        end if;

        ----- TEST 2 -----
        -- testar att skriva till r6 och läs r8

		report HT & HT & "Test 2" severity note;
        
        tb_kb_scancode <= "00000000";
		tb_IR1 <= "0000000" & "00001" & "00001" & "000" & "00001" & "0000000";
		tb_IR2 <= "0000000" & "00001" & "01000" & "000" & "00110" & "0000000";
    	tb_din <= X"11111111"; -- på plats 6
		tb_we <= '1';

    	wait until rising_edge(tb_clk);
    	wait for 1 ns;
		if tb_regA_out = X"22222222" and tb_regB_out = X"00000000" then
            report HT & HT & "Test 2 pass...";
        else
            report HT & HT & "Test 2 FAIL!!!" severity error;
            passed := FALSE;
        end if;

        ----- TEST 3 -----
        -- testa att skriva till r0 och läsa r6

        report HT & HT & "Test 3" severity note;

        tb_kb_scancode <= "00000000"; -- skit i nu
		tb_IR1 <= "0000000" & "00001" & "00001" & "000" & "00001" & "0000000";
		tb_IR2 <= "0000000" & "00110" & "00001" & "000" & "00000" & "0000000";
    	tb_din <= X"33333333"; -- på plats 0
		tb_we <= '1';

    	wait until rising_edge(tb_clk);
    	wait for 1 ns;
		if tb_regA_out = X"00000000" and tb_regB_out = X"11111111" then
            report HT & HT & "Test 3 pass...";
        else
            report HT & HT & "Test 3 FAIL!!!" severity error;
            passed := FALSE;
        end if;

        ------ Test 4 ------
        -- testar att läsa r0, så att det alltid är 0

        report HT & HT & "Test 4" severity note;

        tb_kb_scancode <= "00000000"; -- skit i nu
		tb_IR1 <= "0000000" & "00001" & "00001" & "000" & "00001" & "0000000";
		tb_IR2 <= "0000000" & "00000" & "00000" & "000" & "00000" & "0000000";
    	tb_din <= X"44444444"; 
		tb_we <= '0';

    	wait until rising_edge(tb_clk);
    	wait for 1 ns;
        if tb_regA_out = X"00000000" and tb_regB_out = X"00000000" then
            report HT & HT & "Test 4 pass...";
        else
            report HT & HT & "Test 4 FAIL!!!" severity error;
            passed := FALSE;
        end if;

        ------ Avslut ------

        if passed then
            report "";
            report HT & HT & "All tests passed.";
            report "";
        else
            report "";
            report HT & HT & "Atleast one test FAILED.";
            report "";
        end if;

        report HT & HT & "Stopping simulation...";
        report "";

        wait; -- vänta förevigt, stannar simulering

    end process;

end architecture;