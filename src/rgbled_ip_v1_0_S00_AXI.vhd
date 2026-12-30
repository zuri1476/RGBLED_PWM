
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rgbled_ip_v1_0_S00_AXI is
    generic (
        C_S_AXI_DATA_WIDTH : integer := 32;
        C_S_AXI_ADDR_WIDTH : integer := 5
    );
    port (
        -- PWM outputs
        led0_r_pwm : out std_logic;
        led0_g_pwm : out std_logic;
        led0_b_pwm : out std_logic;

        led1_r_pwm : out std_logic;
        led1_g_pwm : out std_logic;
        led1_b_pwm : out std_logic;

        -- AXI signals
        S_AXI_ACLK    : in std_logic;
        S_AXI_ARESETN : in std_logic;

        S_AXI_AWADDR  : in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
        S_AXI_AWPROT  : in std_logic_vector(2 downto 0);
        S_AXI_AWVALID : in std_logic;
        S_AXI_AWREADY : out std_logic;

        S_AXI_WDATA   : in std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
        S_AXI_WSTRB   : in std_logic_vector((C_S_AXI_DATA_WIDTH/8)-1 downto 0);
        S_AXI_WVALID  : in std_logic;
        S_AXI_WREADY  : out std_logic;

        S_AXI_BRESP   : out std_logic_vector(1 downto 0);
        S_AXI_BVALID  : out std_logic;
        S_AXI_BREADY  : in std_logic;

        S_AXI_ARADDR  : in std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
        S_AXI_ARPROT  : in std_logic_vector(2 downto 0);
        S_AXI_ARVALID : in std_logic;
        S_AXI_ARREADY : out std_logic;

        S_AXI_RDATA   : out std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
        S_AXI_RRESP   : out std_logic_vector(1 downto 0);
        S_AXI_RVALID  : out std_logic;
        S_AXI_RREADY  : in std_logic
    );
end rgbled_ip_v1_0_S00_AXI;

architecture arch_imp of rgbled_ip_v1_0_S00_AXI is

    -- AXI signals
    signal axi_awaddr  : std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
    signal axi_awready : std_logic;
    signal axi_wready  : std_logic;
    signal axi_bresp   : std_logic_vector(1 downto 0);
    signal axi_bvalid  : std_logic;

    signal axi_araddr  : std_logic_vector(C_S_AXI_ADDR_WIDTH-1 downto 0);
    signal axi_arready : std_logic;
    signal axi_rdata   : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal axi_rresp   : std_logic_vector(1 downto 0);
    signal axi_rvalid  : std_logic;

    -- Address decoding
    constant ADDR_LSB : integer := 2;
    constant OPT_MEM_ADDR_BITS : integer := 2;

    -- Six AXI registers
    signal slv_reg0 : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg1 : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg2 : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg3 : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg4 : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal slv_reg5 : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);

    signal slv_reg_wren : std_logic;
    signal slv_reg_rden : std_logic;
    signal reg_data_out : std_logic_vector(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal aw_en : std_logic;

begin

    -- AXI output assignments
    S_AXI_AWREADY <= axi_awready;
    S_AXI_WREADY  <= axi_wready;
    S_AXI_BRESP   <= axi_bresp;
    S_AXI_BVALID  <= axi_bvalid;

    S_AXI_ARREADY <= axi_arready;
    S_AXI_RDATA   <= axi_rdata;
    S_AXI_RRESP   <= axi_rresp;
    S_AXI_RVALID  <= axi_rvalid;


    ------------------------------------------------
    -- WRITE ADDRESS READY
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_awready <= '0';
                aw_en <= '1';

            else
                if (axi_awready = '0' and
                    S_AXI_AWVALID = '1' and
                    S_AXI_WVALID = '1' and
                    aw_en = '1') then

                    axi_awready <= '1';
                    aw_en <= '0';

                elsif (S_AXI_BREADY = '1' and axi_bvalid = '1') then
                    aw_en <= '1';
                    axi_awready <= '0';

                else
                    axi_awready <= '0';
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- WRITE ADDRESS LATCH
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_awaddr <= (others => '0');

            else
                if (axi_awready = '0' and
                    S_AXI_AWVALID = '1' and
                    S_AXI_WVALID = '1' and
                    aw_en = '1') then

                    axi_awaddr <= S_AXI_AWADDR;
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- WRITE DATA READY
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_wready <= '0';

            else
                if (axi_wready = '0' and
                    S_AXI_WVALID = '1' and
                    S_AXI_AWVALID = '1' and
                    aw_en = '1') then

                    axi_wready <= '1';
                else
                    axi_wready <= '0';
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- REGISTER WRITE ENABLE
    ------------------------------------------------

    slv_reg_wren <= axi_wready and S_AXI_WVALID
                    and axi_awready and S_AXI_AWVALID;


    ------------------------------------------------
    -- SIX REGISTER WRITE LOGIC
    ------------------------------------------------

    process(S_AXI_ACLK)

        variable loc_addr :
            std_logic_vector(OPT_MEM_ADDR_BITS downto 0);

    begin
        if rising_edge(S_AXI_ACLK) then

            if S_AXI_ARESETN = '0' then

                slv_reg0 <= (others => '0');
                slv_reg1 <= (others => '0');
                slv_reg2 <= (others => '0');
                slv_reg3 <= (others => '0');
                slv_reg4 <= (others => '0');
                slv_reg5 <= (others => '0');

            else

                loc_addr :=
                    axi_awaddr(ADDR_LSB + OPT_MEM_ADDR_BITS
                               downto ADDR_LSB);

                if slv_reg_wren = '1' then

                    case loc_addr is

                        -- 0x00: LED0_R
                        when "000" =>
                            for i in 0 to 3 loop
                                if S_AXI_WSTRB(i) = '1' then
                                    slv_reg0(i*8+7 downto i*8)
                                        <= S_AXI_WDATA(i*8+7 downto i*8);
                                end if;
                            end loop;

                        -- 0x04: LED0_G
                        when "001" =>
                            for i in 0 to 3 loop
                                if S_AXI_WSTRB(i) = '1' then
                                    slv_reg1(i*8+7 downto i*8)
                                        <= S_AXI_WDATA(i*8+7 downto i*8);
                                end if;
                            end loop;

                        -- 0x08: LED0_B
                        when "010" =>
                            for i in 0 to 3 loop
                                if S_AXI_WSTRB(i) = '1' then
                                    slv_reg2(i*8+7 downto i*8)
                                        <= S_AXI_WDATA(i*8+7 downto i*8);
                                end if;
                            end loop;

                        -- 0x0C: LED1_R
                        when "011" =>
                            for i in 0 to 3 loop
                                if S_AXI_WSTRB(i) = '1' then
                                    slv_reg3(i*8+7 downto i*8)
                                        <= S_AXI_WDATA(i*8+7 downto i*8);
                                end if;
                            end loop;

                        -- 0x10: LED1_G
                        when "100" =>
                            for i in 0 to 3 loop
                                if S_AXI_WSTRB(i) = '1' then
                                    slv_reg4(i*8+7 downto i*8)
                                        <= S_AXI_WDATA(i*8+7 downto i*8);
                                end if;
                            end loop;

                        -- 0x14: LED1_B
                        when "101" =>
                            for i in 0 to 3 loop
                                if S_AXI_WSTRB(i) = '1' then
                                    slv_reg5(i*8+7 downto i*8)
                                        <= S_AXI_WDATA(i*8+7 downto i*8);
                                end if;
                            end loop;

                        when others =>
                            null;

                    end case;
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- WRITE RESPONSE
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_bvalid <= '0';
                axi_bresp <= "00";

            else
                if (axi_awready = '1' and
                    S_AXI_AWVALID = '1' and
                    axi_wready = '1' and
                    S_AXI_WVALID = '1' and
                    axi_bvalid = '0') then

                    axi_bvalid <= '1';
                    axi_bresp <= "00";

                elsif (S_AXI_BREADY = '1' and axi_bvalid = '1') then
                    axi_bvalid <= '0';
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- READ ADDRESS READY
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_arready <= '0';
                axi_araddr <= (others => '1');

            else
                if (axi_arready = '0' and S_AXI_ARVALID = '1') then

                    axi_arready <= '1';
                    axi_araddr <= S_AXI_ARADDR;

                else
                    axi_arready <= '0';
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- READ RESPONSE VALID
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then
            if S_AXI_ARESETN = '0' then
                axi_rvalid <= '0';
                axi_rresp <= "00";

            else
                if (axi_arready = '1' and
                    S_AXI_ARVALID = '1' and
                    axi_rvalid = '0') then

                    axi_rvalid <= '1';
                    axi_rresp <= "00";

                elsif (axi_rvalid = '1' and S_AXI_RREADY = '1') then
                    axi_rvalid <= '0';
                end if;
            end if;
        end if;
    end process;


    ------------------------------------------------
    -- REGISTER READ ENABLE
    ------------------------------------------------

    slv_reg_rden <= axi_arready and S_AXI_ARVALID
                    and (not axi_rvalid);


    ------------------------------------------------
    -- SIX REGISTER READ MULTIPLEXER
    ------------------------------------------------

    process(
        slv_reg0, slv_reg1, slv_reg2,
        slv_reg3, slv_reg4, slv_reg5,
        axi_araddr
    )

        variable loc_addr :
            std_logic_vector(OPT_MEM_ADDR_BITS downto 0);

    begin

        loc_addr :=
            axi_araddr(ADDR_LSB + OPT_MEM_ADDR_BITS
                       downto ADDR_LSB);

        case loc_addr is

            when "000" =>
                reg_data_out <= slv_reg0;

            when "001" =>
                reg_data_out <= slv_reg1;

            when "010" =>
                reg_data_out <= slv_reg2;

            when "011" =>
                reg_data_out <= slv_reg3;

            when "100" =>
                reg_data_out <= slv_reg4;

            when "101" =>
                reg_data_out <= slv_reg5;

            when others =>
                reg_data_out <= (others => '0');

        end case;

    end process;


    ------------------------------------------------
    -- READ DATA OUTPUT
    ------------------------------------------------

    process(S_AXI_ACLK)
    begin
        if rising_edge(S_AXI_ACLK) then

            if S_AXI_ARESETN = '0' then
                axi_rdata <= (others => '0');

            else
                if slv_reg_rden = '1' then
                    axi_rdata <= reg_data_out;
                end if;
            end if;

        end if;
    end process;


    ------------------------------------------------
    -- RGB LED PWM CORE
    ------------------------------------------------

    rgbled_pwm_inst : entity work.rgbled_pwm_core

        port map (

            clk   => S_AXI_ACLK,
            rst_n => S_AXI_ARESETN,

            -- LED0
            led0_r_duty => slv_reg0(7 downto 0),
            led0_g_duty => slv_reg1(7 downto 0),
            led0_b_duty => slv_reg2(7 downto 0),

            -- LED1
            led1_r_duty => slv_reg3(7 downto 0),
            led1_g_duty => slv_reg4(7 downto 0),
            led1_b_duty => slv_reg5(7 downto 0),

            -- PWM outputs
            led0_r_pwm => led0_r_pwm,
            led0_g_pwm => led0_g_pwm,
            led0_b_pwm => led0_b_pwm,

            led1_r_pwm => led1_r_pwm,
            led1_g_pwm => led1_g_pwm,
            led1_b_pwm => led1_b_pwm
        );

end arch_imp;
