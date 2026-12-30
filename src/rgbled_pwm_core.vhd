
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity rgbled_pwm_core is
    Port (
        clk    : in std_logic;
        rst_n  : in std_logic;

        -- LED RGB 0
        led0_r_duty : in std_logic_vector(7 downto 0);
        led0_g_duty : in std_logic_vector(7 downto 0);
        led0_b_duty : in std_logic_vector(7 downto 0);

        -- LED RGB 1
        led1_r_duty : in std_logic_vector(7 downto 0);
        led1_g_duty : in std_logic_vector(7 downto 0);
        led1_b_duty : in std_logic_vector(7 downto 0);

        -- PWM outputs
        led0_r_pwm : out std_logic;
        led0_g_pwm : out std_logic;
        led0_b_pwm : out std_logic;

        led1_r_pwm : out std_logic;
        led1_g_pwm : out std_logic;
        led1_b_pwm : out std_logic
    );
end rgbled_pwm_core;

architecture Behavioral of rgbled_pwm_core is

    -- 9-bit counter: 0 to 511
    signal pwm_counter : unsigned(8 downto 0)
                       := (others => '0');

begin

    -- PWM counter
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            pwm_counter <= (others => '0');

        elsif rising_edge(clk) then
            pwm_counter <= pwm_counter + 1;
        end if;
    end process;

    -- LED RGB 0: independent PWM channels
    led0_r_pwm <= '1' when pwm_counter <
        resize(unsigned(led0_r_duty), 9) else '0';

    led0_g_pwm <= '1' when pwm_counter <
        resize(unsigned(led0_g_duty), 9) else '0';

    led0_b_pwm <= '1' when pwm_counter <
        resize(unsigned(led0_b_duty), 9) else '0';

    -- LED RGB 1: independent PWM channels
    led1_r_pwm <= '1' when pwm_counter <
        resize(unsigned(led1_r_duty), 9) else '0';

    led1_g_pwm <= '1' when pwm_counter <
        resize(unsigned(led1_g_duty), 9) else '0';

    led1_b_pwm <= '1' when pwm_counter <
        resize(unsigned(led1_b_duty), 9) else '0';

end Behavioral;
