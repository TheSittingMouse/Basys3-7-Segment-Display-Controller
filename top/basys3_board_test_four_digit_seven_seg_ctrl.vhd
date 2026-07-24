library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity basys3_board_test_four_digit_seven_seg_ctrl is
    Port (
        clk : in std_logic;
        seg : out std_logic_vector (6 downto 0);
        dp : out std_logic;
        an : out std_logic_vector (3 downto 0)
    );
end basys3_board_test_four_digit_seven_seg_ctrl;

architecture rtl of basys3_board_test_four_digit_seven_seg_ctrl is
    constant c_HALF_SECOND_TICKS : natural := 50000000 - 1;

    signal r_tick_count : natural range 0 to c_HALF_SECOND_TICKS := 0;
    signal r_step : natural range 0 to 3 := 0;
    signal r_lfsr : std_logic_vector(15 downto 0) := x"ACE1";

    signal w_disp_1_val : natural range 0 to 16;
    signal w_disp_2_val : natural range 0 to 16;
    signal w_disp_3_val : natural range 0 to 16;
    signal w_disp_4_val : natural range 0 to 16;
    signal w_dp_idx : natural range 0 to 3;

    function to_digit(i_value : std_logic_vector(3 downto 0)) return natural is
    begin
        return to_integer(unsigned(i_value)) mod 10;
    end function;

begin

    e_DISPLAY : entity work.four_digit_seven_seg_ctrl
    port map (
        i_clk => clk,
        i_disp_1_val => w_disp_1_val,
        i_disp_2_val => w_disp_2_val,
        i_disp_3_val => w_disp_3_val,
        i_disp_4_val => w_disp_4_val,
        i_dp_idx => w_dp_idx,
        o_seg => seg,
        o_dp => dp,
        o_an => an
    );

    p_PATTERN_SELECT : process (r_step, r_lfsr) is
    begin
        w_disp_1_val <= to_digit(r_lfsr(3 downto 0));
        w_disp_2_val <= 16;
        w_disp_3_val <= 16;
        w_disp_4_val <= 16;
        w_dp_idx <= 0;

        case r_step is
            when 0 =>
                null;
            when 1 =>
                w_disp_2_val <= to_digit(r_lfsr(7 downto 4));
                w_dp_idx <= 1;
            when 2 =>
                w_disp_2_val <= to_digit(r_lfsr(7 downto 4));
                w_disp_3_val <= to_digit(r_lfsr(11 downto 8));
                w_dp_idx <= 2;
            when others =>
                w_disp_2_val <= to_digit(r_lfsr(7 downto 4));
                w_disp_3_val <= to_digit(r_lfsr(11 downto 8));
                w_disp_4_val <= to_digit(r_lfsr(15 downto 12));
                w_dp_idx <= 3;
        end case;
    end process p_PATTERN_SELECT;

    p_SEQUENCE : process (clk) is
        variable v_feedback : std_logic;
        variable v_next_lfsr : std_logic_vector(15 downto 0);
    begin
        if rising_edge(clk) then
            if r_tick_count = c_HALF_SECOND_TICKS then
                r_tick_count <= 0;

                if r_step = 3 then
                    r_step <= 0;
                else
                    r_step <= r_step + 1;
                end if;

                v_feedback := r_lfsr(15) xor r_lfsr(13) xor r_lfsr(12) xor r_lfsr(10);
                v_next_lfsr := r_lfsr(14 downto 0) & v_feedback;
                r_lfsr <= v_next_lfsr;
            else
                r_tick_count <= r_tick_count + 1;
            end if;
        end if;
    end process p_SEQUENCE;

end rtl;