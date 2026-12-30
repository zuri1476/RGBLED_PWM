
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_rgbled_pwm_core is
end tb_rgbled_pwm_core;

architecture sim of tb_rgbled_pwm_core is

    signal clk   : std_logic := '0';
    signal rst_n : std_logic := '0';
    signal done  : std_logic := '0';

    -- LED0 duties
    signal led0_r_duty : std_logic_vector(7 downto 0);
    signal led0_g_duty : std_logic_vector(7 downto 0);
    signal led0_b_duty : std_logic_vector(7 downto 0);

    -- LED1 duties
    signal led1_r_duty : std_logic_vector(7 downto 0);
    signal led1_g_duty : std_logic_vector(7 downto 0);
    signal led1_b_duty : std_logic_vector(7 downto 0);

    -- PWM outputs
    signal led0_r_pwm : std_logic;
    signal led0_g_pwm : std_logic;
    signal led0_b_pwm : std_logic;

    signal led1_r_pwm : std_logic;
    signal led1_g_pwm : std_logic;
    signal led1_b_pwm : std_logic;

begin

    -- Clock 100 MHz
    clk <= not clk after 5 ns when done = '0' else '0';

    -- Device Under Test
    DUT: entity work.rgbled_pwm_core
        port map (
            clk => clk,
            rst_n => rst_n,

            led0_r_duty => led0_r_duty,
            led0_g_duty => led0_g_duty,
            led0_b_duty => led0_b_duty,

            led1_r_duty => led1_r_duty,
            led1_g_duty => led1_g_duty,
            led1_b_duty => led1_b_duty,

            led0_r_pwm => led0_r_pwm,
            led0_g_pwm => led0_g_pwm,
            led0_b_pwm => led0_b_pwm,

            led1_r_pwm => led1_r_pwm,
            led1_g_pwm => led1_g_pwm,
            led1_b_pwm => led1_b_pwm
        );

    -- Test process
    process

        variable errors : integer := 0;

        procedure check_case(
            name : string;

            d0r, d0g, d0b : std_logic_vector(7 downto 0);
            d1r, d1g, d1b : std_logic_vector(7 downto 0);

            e0r, e0g, e0b : integer;
            e1r, e1g, e1b : integer
        ) is

            variable h0r, h0g, h0b : integer := 0;
            variable h1r, h1g, h1b : integer := 0;

        begin

            -- Reset counter
            rst_n <= '0';

            led0_r_duty <= d0r;
            led0_g_duty <= d0g;
            led0_b_duty <= d0b;

            led1_r_duty <= d1r;
            led1_g_duty <= d1g;
            led1_b_duty <= d1b;

            wait for 40 ns;

            rst_n <= '1';
            wait for 1 ns;

            -- Sample counter = 0
            if led0_r_pwm = '1' then h0r := h0r + 1; end if;
            if led0_g_pwm = '1' then h0g := h0g + 1; end if;
            if led0_b_pwm = '1' then h0b := h0b + 1; end if;

            if led1_r_pwm = '1' then h1r := h1r + 1; end if;
            if led1_g_pwm = '1' then h1g := h1g + 1; end if;
            if led1_b_pwm = '1' then h1b := h1b + 1; end if;

            -- Count one complete PWM period (512 clocks)
            for i in 1 to 511 loop

                wait until falling_edge(clk);

                if led0_r_pwm = '1' then h0r := h0r + 1; end if;
                if led0_g_pwm = '1' then h0g := h0g + 1; end if;
                if led0_b_pwm = '1' then h0b := h0b + 1; end if;

                if led1_r_pwm = '1' then h1r := h1r + 1; end if;
                if led1_g_pwm = '1' then h1g := h1g + 1; end if;
                if led1_b_pwm = '1' then h1b := h1b + 1; end if;

            end loop;

            -- Check all six channels
            if h0r /= e0r then
                errors := errors + 1;
                report name & ": LED0_R FAIL" severity error;
            end if;

            if h0g /= e0g then
                errors := errors + 1;
                report name & ": LED0_G FAIL" severity error;
            end if;

            if h0b /= e0b then
                errors := errors + 1;
                report name & ": LED0_B FAIL" severity error;
            end if;

            if h1r /= e1r then
                errors := errors + 1;
                report name & ": LED1_R FAIL" severity error;
            end if;

            if h1g /= e1g then
                errors := errors + 1;
                report name & ": LED1_G FAIL" severity error;
            end if;

            if h1b /= e1b then
                errors := errors + 1;
                report name & ": LED1_B FAIL" severity error;
            end if;

            if h0r = e0r and h0g = e0g and h0b = e0b and
               h1r = e1r and h1g = e1g and h1b = e1b then

                report name & ": ALL CHANNELS PASS";

                report "LED0 = " &
                    integer'image(h0r) & ", " &
                    integer'image(h0g) & ", " &
                    integer'image(h0b);

                report "LED1 = " &
                    integer'image(h1r) & ", " &
                    integer'image(h1g) & ", " &
                    integer'image(h1b);

            end if;

        end procedure;

    begin

        -- TEST 1: Six independent duty values
        check_case(
            "TEST 1",
            x"00", x"40", x"80",
            x"C0", x"FF", x"20",
            0, 64, 128,
            192, 255, 32
        );

        -- TEST 2: All channels OFF
        check_case(
            "TEST 2",
            x"00", x"00", x"00",
            x"00", x"00", x"00",
            0, 0, 0,
            0, 0, 0
        );

        -- TEST 3: Maximum duty
        check_case(
            "TEST 3",
            x"FF", x"FF", x"FF",
            x"FF", x"FF", x"FF",
            255, 255, 255,
            255, 255, 255
        );

        -- Final result
        if errors = 0 then
            report "RESULT: ALL TESTS PASSED";
        else
            report "RESULT: " &
                integer'image(errors) & " ERRORS"
                severity error;
        end if;

        done <= '1';
        wait;

    end process;

end sim;
