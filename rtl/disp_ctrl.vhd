
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity disp_ctrl is
    Port (
        i_number : in natural range 0 to 16;
        i_which_disp : in natural range 0 to 3;
        i_dp_enable : in std_logic;
        
        o_val_disp : out std_logic_vector (6 downto 0);
        o_dp_disp : out std_logic;
        o_which_disp : out std_logic_vector (3 downto 0)
    );
end disp_ctrl;

architecture Behavioral of disp_ctrl is
begin

    p_VAL_DISP_SELECT : process (i_number) is
    begin
        case i_number is
            when 0  => o_val_disp <= "1000000";
            when 1  => o_val_disp <= "1111001";
            when 2  => o_val_disp <= "0100100";
            when 3  => o_val_disp <= "0110000";
            when 4  => o_val_disp <= "0011001";
            when 5  => o_val_disp <= "0010010";
            when 6  => o_val_disp <= "0000010";
            when 7  => o_val_disp <= "1111000";
            when 8  => o_val_disp <= "0000000";
            when 9  => o_val_disp <= "0010000";
            when 10 => o_val_disp <= "0001000";
            when 11 => o_val_disp <= "0000011";
            when 12 => o_val_disp <= "1000110";
            when 13 => o_val_disp <= "0100001";
            when 14 => o_val_disp <= "0000110";
            when 15 => o_val_disp <= "0001110";
            when others => o_val_disp <= "1111111";
        end case;
    end process p_VAL_DISP_SELECT;
    
    p_WHICH_DISP_SELECT : process(i_which_disp) is
    begin
        case i_which_disp is
            when 0 => o_which_disp <= "1110";
            when 1 => o_which_disp <= "1101";
            when 2 => o_which_disp <= "1011";
            when 3 => o_which_disp <= "0111";
        end case;
end process p_WHICH_DISP_SELECT;
    
    p_DP : process (i_dp_enable) is
    begin
        o_dp_disp <= not i_dp_enable;
    end process p_DP;

end Behavioral;
