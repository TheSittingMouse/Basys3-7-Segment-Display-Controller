
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


--type t_disp is array (0 to 3) of natural range 0 to 15;


entity four_val_mux is
    Port (
        i_clk : in std_logic;
        i_disp_1_val : in natural range 0 to 16;
        i_disp_2_val : in natural range 0 to 16;
        i_disp_3_val : in natural range 0 to 16;
        i_disp_4_val : in natural range 0 to 16;
        i_dp_idx : in natural range 0 to 3;
        
        o_val_mux : out natural range 0 to 16;
        o_which_mux : out natural range 0 to 3;
        o_dp_mux : out std_logic
    );
end four_val_mux;

architecture Behavioral of four_val_mux is
    constant c_ON_CYCLES : natural := 400000; -- 4 ms per digit
    constant c_OFF_CYCLES : natural := 10;
    constant c_SINGLE_DISP_CYCLES : natural := c_ON_CYCLES + c_OFF_CYCLES;
    
    signal r_COUNTER : natural range 0 to c_SINGLE_DISP_CYCLES - 1 := 0;
    signal r_WHICH : natural range 0 to 3 := 0;
begin
    
    p_MUX_DISPS : process (i_clk) is
        variable v_COUNTER : natural range 0 to c_SINGLE_DISP_CYCLES - 1;
        variable v_WHICH : natural range 0 to 3;
    begin
        if rising_edge(i_clk) then
            v_COUNTER := r_COUNTER;
            v_WHICH := r_WHICH;
            
            if r_COUNTER = c_SINGLE_DISP_CYCLES - 1 then
                v_COUNTER := 0;
                
                if r_WHICH = 3 then
                    v_WHICH := 0;
                else
                    v_WHICH := r_WHICH + 1;
                end if;
            else
                v_COUNTER := r_COUNTER + 1;
            end if;
            
            r_COUNTER <= v_COUNTER;
            r_WHICH <= v_WHICH;
            o_which_mux <= v_WHICH;
            
            if v_COUNTER < c_ON_CYCLES then
                case v_WHICH is
                    when 0 => o_val_mux <= i_disp_1_val;
                    when 1 => o_val_mux <= i_disp_2_val;
                    when 2 => o_val_mux <= i_disp_3_val;
                    when 3 => o_val_mux <= i_disp_4_val;
                end case;
                
                if i_dp_idx = v_WHICH then
                    o_dp_mux <= '1';
                else
                    o_dp_mux <= '0';
                end if;
            else
                o_val_mux <= 16;
                o_dp_mux <= '0';
            end if;
        end if;    
    
    end process p_MUX_DISPS;


end Behavioral;
