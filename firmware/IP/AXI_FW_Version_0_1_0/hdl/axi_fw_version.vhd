library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;
use ieee.numeric_std.all;

entity AXI_FW_Version is
    generic(AXI_ADDRESS_BUS_WIDTH  : integer range 32 to 128 := 32;
	        AXI_DATA_BUS_WIDTH     : integer range 32 to 128 := 32;
	        FW_MAJOR               : integer := 0;
	        FW_MINOR               : integer := 0;
	        FW_PATCH               : integer := 1;
	        DATE_CODE              : std_logic_vector(31 downto 0) := X"20241015");
	port(S_AXI_CLK                 : in std_logic;
	     S_AXI_ARESETN             : in std_logic;
	     S_AXI_ARADDR              : in std_logic_vector(AXI_ADDRESS_BUS_WIDTH - 1 downto 0);
	     S_AXI_ARVALID             : in std_logic;
	     S_AXI_ARREADY             : out std_logic;
	     S_AXI_RDATA               : out std_logic_vector(AXI_DATA_BUS_WIDTH - 1 downto 0);
	     S_AXI_RVALID              : out std_logic;
	     S_AXI_RREADY              : in std_logic;
	     S_AXI_RRESP               : out std_logic_vector(1 downto 0);
	     S_AXI_AWADDR              : in std_logic_vector(AXI_ADDRESS_BUS_WIDTH - 1 downto 0) := (others => '0');
         S_AXI_AWVALID             : in std_logic := '0';
         S_AXI_AWREADY             : out std_logic;
         S_AXI_WDATA               : in std_logic_vector(AXI_DATA_BUS_WIDTH - 1 downto 0) := (others => '0');
         S_AXI_WSTRB               : in std_logic_vector((AXI_DATA_BUS_WIDTH / 8) - 1 downto 0) := (others => '0');
         S_AXI_WVALID              : in std_logic := '0';
         S_AXI_WREADY              : out std_logic;
         S_AXI_BRESP               : out std_logic_vector(1 downto 0);
         S_AXI_BVALID              : out std_logic;
         S_AXI_BREADY              : in std_logic := '0');
end axi_fw_version;

architecture RTL of AXI_FW_Version is
 type FW_VERSION is record
        MAJOR : natural;
        MINOR : natural;
        PATCH : natural;
        DATE : std_logic_vector(31 downto 0);
    end record FW_VERSION;
    type state_machine is (IDLE,
                           ADDRESS_LATCH,
                           DATA_OUT,
                           ADDRESS_ERROR);
    constant version        : FW_VERSION := (MAJOR => FW_MAJOR, 
                                             MINOR => FW_MINOR, 
                                             PATCH => FW_PATCH, 
                                             DATE => DATE_CODE);
    constant NUM_REGS       : integer := 4;
    constant ADDR_LSB       : integer := (AXI_ADDRESS_BUS_WIDTH / 32) + 1;
    constant ADDR_MSB       : integer := integer(ceil(log2(real(NUM_REGS - 1)))) + ADDR_LSB - 1;
    constant OKAY           : std_logic_vector(1 downto 0) := "00";
    constant EXOKAY         : std_logic_vector(1 downto 0) := "01";
    constant SLVERR         : std_logic_vector(1 downto 0) := "10";
    constant DECERR         : std_logic_vector(1 downto 0) := "11";
    signal axi_arready      : std_logic := '0';
    signal axi_rdata        : std_logic_vector(S_AXI_RDATA'length - 1 downto 0) := (others => '0');
    signal axi_rvalid       : std_logic := '0';
    signal axi_rresp        : std_logic_vector(1 downto 0) := (others => '0');
    signal address          : integer := 0;
    signal axi_bresp        : std_logic_vector(1 downto 0) := OKAY;
    signal axi_bvalid       : std_logic := '1';
begin
    S_AXI_BRESP <= axi_bresp;
    S_AXI_BVALID <= axi_bvalid;
    S_AXI_ARREADY <= axi_arready;
    S_AXI_RDATA <= axi_rdata;
    S_AXI_RVALID <= axi_rvalid;
    S_AXI_RRESP <= axi_rresp;
    read_statemachine_proc : process(S_AXI_CLK) is
        variable current_state : state_machine := IDLE;
    begin
        if(rising_edge(S_AXI_CLK)) then
            if(S_AXI_ARESETN = '0') then
                current_state := IDLE;
                address <= 0;
                axi_arready <= '0';
                axi_rvalid <= '0';
                axi_rresp <= SLVERR;
            else
                case current_state is
                    when ADDRESS_LATCH =>
                        axi_arready <= '1';
                        address <= to_integer(unsigned(S_AXI_ARADDR(ADDR_MSB downto ADDR_LSB)));
                        if address < NUM_REGS then
                            current_state := DATA_OUT;
                        else
                            current_state := ADDRESS_ERROR;
                        end if;
                    when DATA_OUT =>
                        axi_arready <= '0';
                        axi_rvalid <= '1';
                        axi_rresp <= OKAY;
                        if S_AXI_RREADY = '1' then
                            current_state := IDLE;
                        else
                            current_state := DATA_OUT;
                        end if;
                    when ADDRESS_ERROR =>
                        axi_arready <= '0';
                        axi_rresp <= DECERR;
                        if S_AXI_RREADY = '1' then
                            current_state := IDLE;
                        else
                            current_state := ADDRESS_ERROR;
                        end if;
                    when others => --IDLE
                        axi_rvalid <= '0';
                        axi_rresp <= SLVERR;
                        if(S_AXI_ARVALID = '1') then
                            current_state := ADDRESS_LATCH;
                        else
                            current_state := IDLE;
                        end if;
                end case;
            end if;
        end if;
    end process read_statemachine_proc;
    data_out_proc : process(address) is
    begin
        case address is
            when 0 =>
                axi_rdata <= std_logic_vector(to_unsigned(version.MAJOR, axi_rdata'length));
            when 1 =>
                axi_rdata <= std_logic_vector(to_unsigned(version.MINOR, axi_rdata'length));
            when 2 =>
                axi_rdata <= std_logic_vector(to_unsigned(version.PATCH, axi_rdata'length));
            when 3 =>
                axi_rdata <= version.DATE;
            when others =>
                axi_rdata <= (others => '0');
        end case;
    end process data_out_proc;
end architecture;
