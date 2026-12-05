library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use work.RV32I_constants.all;

entity mall_tb is
end mall_tb;

architecture sim of mall_tb is

    component mall_comp is
        port(
            -- Globalt --
            clk, rst : in std_logic;

            -------- IN --------
            X : in bit; 

            -------- UT -------
            Y : out bit 
        );
    end component;

    signal tb_clk, tb_rst : std_logic;

    signal tb_x, tb_y : bit;

begin

    UUT : mall_comp port map (
        clk => tb_clk,
        rst => tb_rst,
        x => tb_x,
        y => tb_y
    );

    process
	begin
	for i in 0 to 100 loop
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
        
        tb_x <= '0';

    	wait until rising_edge(tb_clk);
    	wait for half_clk_cycle;

		if tb_y = '1' then
            report HT & HT & "Test 1 pass...";
        else
            report HT & HT & "Test 1 FAIL!!!" severity error;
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