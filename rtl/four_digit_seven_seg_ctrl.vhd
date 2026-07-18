library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity four_digit_seven_seg_ctrl is
    Port (
        i_clk : in std_logic;
        i_disp_1_val : in natural range 0 to 16;
        i_disp_2_val : in natural range 0 to 16;
        i_disp_3_val : in natural range 0 to 16;
        i_disp_4_val : in natural range 0 to 16;
        i_dp_idx : in natural range 0 to 3;
        
        o_seg : out std_logic_vector (6 downto 0);
        o_dp : out std_logic;
        o_an : out std_logic_vector (3 downto 0)
    );
end four_digit_seven_seg_ctrl;

architecture Structural of four_digit_seven_seg_ctrl is
    signal w_VAL : natural range 0 to 16;
    signal w_WHICH : natural range 0 to 3;
    signal w_DP : std_logic;
begin

    e_VAL_MUX : entity work.four_val_mux
    port map (
        i_clk => i_clk,
        i_disp_1_val => i_disp_1_val,
        i_disp_2_val => i_disp_2_val,
        i_disp_3_val => i_disp_3_val,
        i_disp_4_val => i_disp_4_val,
        i_dp_idx => i_dp_idx,
        o_val_mux => w_VAL,
        o_which_mux => w_WHICH,
        o_dp_mux => w_DP
    );
    
    e_DISP_CTRL : entity work.disp_ctrl
    port map (
        i_number => w_VAL,
        i_which_disp => w_WHICH,
        i_dp_enable => w_DP,
        o_val_disp => o_seg,
        o_dp_disp => o_dp,
        o_which_disp => o_an
    );

end Structural;
