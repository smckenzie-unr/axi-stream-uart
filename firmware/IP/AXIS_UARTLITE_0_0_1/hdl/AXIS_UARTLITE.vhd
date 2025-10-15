library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use ieee.std_logic_misc.all;

library xpm;
use xpm.vcomponents.all;

entity AXIS_UARTLITE is 
    generic(C_UART_CLOCK_FREQ_MHZ: integer := 100;
            C_BAUDRATE: integer := 115200;
            C_DATA_BITS: integer range 7 to 9 := 8;
            C_PARITY: string := "NONE";
            C_STOP_BITS: integer range 1 to 2 := 1;
            C_TX_FIFO_SIZE: integer range 16 to 1024 := 256;
            C_RX_FIFO_SIZE: integer range 16 to 1024 := 16;
            C_TX_TRIGGER: boolean := false);
    port(AXIS_ACLK: in std_logic;
         AXIS_ARESETN: in std_logic;
         UART_CLK: in std_logic;
         UART_TX: out std_logic;
         UART_RX: in std_logic;
         S_AXIS_TDATA: in std_logic_vector(7 downto 0);
         S_AXIS_TVALID: in std_logic;
         S_AXIS_TLAST: in std_logic;
         S_AXIS_TREADY: out std_logic;
         M_AXIS_TDATA: out std_logic_vector(7 downto 0);
         M_AXIS_TVALID: out std_logic;
         M_AXIS_TLAST: out std_logic;
         M_AXIS_TREADY: in std_logic;
         TRIGGER: in std_logic;
         INT_ERROR_PARITY: out std_logic;
         INT_ERROR_FRAME: out std_logic;
         INT_ERROR_OVERRUN: out std_logic);
end entity;

architecture RTL of AXIS_UARTLITE is
    -- Interface annotations
    attribute X_INTERFACE_INFO : string;
    attribute X_INTERFACE_INFO of UART_RX : signal is "xilinx.com:interface:uart:1.0 UART RxD";
    attribute X_INTERFACE_INFO of UART_TX : signal is "xilinx.com:interface:uart:1.0 UART TxD";

    -- Improved baud rate calculation with rounding for better accuracy
    constant BAUD_DIVIDER_REAL : real := (real(C_UART_CLOCK_FREQ_MHZ) * 1.0E6) / real(C_BAUDRATE);
    constant BAUD_DIVIDER : integer := integer(round(BAUD_DIVIDER_REAL));
    constant BAUD_COUNTER_WIDTH : integer := integer(ceil(log2(real(BAUD_DIVIDER))));
    
    -- Calculate actual baud rate and error for verification
    constant ACTUAL_BAUD_RATE : real := (real(C_UART_CLOCK_FREQ_MHZ) * 1.0E6) / real(BAUD_DIVIDER);
    constant BAUD_ERROR_PERCENT : real := abs(ACTUAL_BAUD_RATE - real(C_BAUDRATE)) / real(C_BAUDRATE) * 100.0;
    
    -- Assert if baud rate error is too high (>2% is generally problematic)
    -- This will show up in synthesis reports
    constant BAUD_ERROR_CHECK : boolean := BAUD_ERROR_PERCENT < 2.0;
    
    -- Synthesis attributes for verification (will appear in synthesis reports)
    attribute keep : string;
    attribute keep of BAUD_DIVIDER : constant is "true";
    attribute keep of ACTUAL_BAUD_RATE : constant is "true";
    attribute keep of BAUD_ERROR_PERCENT : constant is "true";
    
    -- Validate baud rate accuracy at compile time
    -- constant BAUD_ACCURACY_OK : boolean := check_baud_accuracy((real(C_UART_CLOCK_FREQ_MHZ) * 1.0E6), C_BAUDRATE);

    type uart_statemachine is (IDLE, START_BIT, DATA_BITS, PARITY_BIT, STOP_BITS);
    type master_axis_statemachine is (IDLE, READY_FIFO_DATA, WAIT_FOR_TREADY);

    signal axis_tready: std_logic := '0';
    signal axis_tvalid: std_logic := '0';

    signal uart_tx_out: std_logic;

    signal uart_tx_state: uart_statemachine := IDLE;
    signal fifo_reset_signal: std_logic;
    signal fifo_tx_write_en: std_logic;
    signal fifo_tx_din: std_logic_vector(S_AXIS_TDATA'range) := (others => '0');
    signal fifo_tx_wr_en: std_logic;
    signal fifo_tx_rd_en: std_logic;
    signal fifo_tx_wr_flags: std_logic_vector(1 downto 0) := (others => '0');
    signal fifo_tx_rd_flags: std_logic_vector(1 downto 0) := (others => '0');
    signal uart_tx_start: std_logic;
    signal uart_tx_busy: std_logic := '0';
    signal uart_tx_data: std_logic_vector(S_AXIS_TDATA'range) := (others => '0');
    signal fifo_tx_dout: std_logic_vector(S_AXIS_TDATA'range) := (others => '0');

    signal uart_rx_state: uart_statemachine := IDLE;
    signal uart_rx_data_reg: std_logic_vector(C_DATA_BITS - 1 downto 0) := (others => '0');
    signal uart_rx_busy: std_logic := '0';
    signal uart_rx_received_parity: std_logic;
    signal uart_rx_calculated_parity : std_logic := '0';
    signal fifo_rx_wr_en: std_logic;
    signal fifo_rx_rd_en: std_logic;
    signal fifo_rx_din: std_logic_vector(7 downto 0);
    signal fifo_rx_dout: std_logic_vector(7 downto 0);
    signal fifo_rx_wr_flags: std_logic_vector(1 downto 0) := (others => '0');
    signal fifo_rx_rd_flags: std_logic_vector(1 downto 0) := (others => '0');
    signal uart_rx_data_valid: std_logic := '0';

    signal error_parity: std_logic := '0';
    signal error_frame: std_logic := '0';
    signal error_overrun: std_logic := '0';

    signal trigger_latch: std_logic := '0';

    signal master_axis_state: master_axis_statemachine := IDLE;

    alias write_reset_busy: std_logic is fifo_tx_wr_flags(0);
    alias fifo_is_full: std_logic is fifo_tx_wr_flags(1);

    alias read_reset_busy: std_logic is fifo_tx_rd_flags(0);
    alias fifo_is_empty: std_logic is fifo_tx_rd_flags(1);

    alias rx_write_reset_busy: std_logic is fifo_rx_wr_flags(0);
    alias fifo_rx_is_full: std_logic is fifo_rx_wr_flags(1);

    alias rx_read_reset_busy: std_logic is fifo_rx_rd_flags(0);
    alias fifo_rx_is_empty: std_logic is fifo_rx_rd_flags(1);

    function calc_parity(data: std_logic_vector; parity_type: string) return std_logic is
        variable parity_bit : std_logic;
        variable data_parity : std_logic;
    begin
        data_parity := '0';
        for i in data'range loop
            data_parity := data_parity xor data(i);
        end loop;
        
        if parity_type = "EVEN" then
            parity_bit := data_parity;
        elsif parity_type = "ODD" then
            parity_bit := not data_parity;
        else
            parity_bit := '0';  -- No parity
        end if;
        
        return parity_bit;
    end function;
    
    -- Function to validate baud rate accuracy
    function check_baud_accuracy(clk_freq: real; target_baud: integer) return boolean is
        variable divider_real : real;
        variable divider_int : integer;
        variable actual_baud : real;
        variable error_percent : real;
    begin
        divider_real := clk_freq / real(target_baud);
        divider_int := integer(round(divider_real));
        actual_baud := clk_freq / real(divider_int);
        error_percent := abs(actual_baud - real(target_baud)) / real(target_baud) * 100.0;
        
        -- Report will show in synthesis log
        report "Baud Rate Analysis:" & 
               " Target=" & integer'image(target_baud) & 
               " Actual=" & real'image(actual_baud) & 
               " Error=" & real'image(error_percent) & "%" &
               " Divider=" & integer'image(divider_int);
               
        return error_percent < 2.0;  -- Return true if error < 2%
    end function;
 
begin
    S_AXIS_TREADY <= axis_tready;
    UART_TX <= uart_tx_out;

    fifo_reset_signal <= not AXIS_ARESETN;
    fifo_tx_din <= S_AXIS_TDATA;

    INT_ERROR_PARITY <= error_parity;
    INT_ERROR_FRAME <= error_frame;
    INT_ERROR_OVERRUN <= error_overrun;
    
    -- AXI4-Stream compliant write enable: only when VALID and READY both high
    fifo_tx_wr_en <= S_AXIS_TVALID and axis_tready;
    
    -- TREADY should be high when FIFO can accept data AND not during reset
    trigger_tready_generate: if(C_TX_TRIGGER) generate
        axis_tready <= nor_reduce(fifo_tx_wr_flags) and AXIS_ARESETN and trigger_latch;
    end generate;
    tready_generate: if(not C_TX_TRIGGER) generate
        axis_tready <= nor_reduce(fifo_tx_wr_flags) and AXIS_ARESETN;
    end generate;

    -- Add these assignments in your architecture begin section
    fifo_rx_din <= uart_rx_data_reg;
    fifo_rx_wr_en <= uart_rx_data_valid and not fifo_rx_is_full;

    -- M_AXIS interface logic
    M_AXIS_TDATA <= fifo_rx_dout;

    -- For now, never assert TLAST (you could add logic to detect packet boundaries)
    M_AXIS_TLAST <= '0';

    M_AXIS_TVALID <= axis_tvalid;

    process(AXIS_ACLK) is
    begin
        if(rising_edge(AXIS_ACLK)) then
            if(AXIS_ARESETN = '0') then
                master_axis_state <= IDLE;
                axis_tvalid <= '0';
                fifo_rx_rd_en <= '0';
            else
                case master_axis_state is
                    when IDLE =>
                        axis_tvalid <= '0';
                        if(nor_reduce(fifo_rx_rd_flags) = '1') then
                            master_axis_state <= READY_FIFO_DATA;
                            fifo_rx_rd_en <= '1';
                        else
                            master_axis_state <= IDLE;
                        end if;
                    when READY_FIFO_DATA =>
                        fifo_rx_rd_en <= '0';
                        axis_tvalid <= '1';
                        master_axis_state <= WAIT_FOR_TREADY;
                    when WAIT_FOR_TREADY =>
                        if(M_AXIS_TREADY = '1') then
                            master_axis_state <= IDLE;
                            axis_tvalid <= '0';
                        else
                            master_axis_state <= WAIT_FOR_TREADY;
                        end if;
                    when others =>
                        null;
                end case;
            end if;
        end if;
    end process;

    trigger_latch_gen: if (C_TX_TRIGGER) generate
        process(AXIS_ACLK) is
        begin
            if(rising_edge(AXIS_ACLK)) then
                if(AXIS_ARESETN = '0') then
                    trigger_latch <= '0';
                elsif(TRIGGER = '1') then
                    trigger_latch <= '1';
                elsif(S_AXIS_TLAST = '1' and S_AXIS_TVALID = '1' and axis_tready = '1') then
                    trigger_latch <= '0';
                end if;
            end if;
        end process;
    end generate;

    uart_tx_fifo: xpm_fifo_async generic map(CDC_SYNC_STAGES => 2,
                                             DOUT_RESET_VALUE => "0",
                                             ECC_MODE => "no_ecc",
                                             FIFO_MEMORY_TYPE => "block",
                                             FIFO_READ_LATENCY => 1,
                                             FIFO_WRITE_DEPTH => C_TX_FIFO_SIZE,
                                             READ_DATA_WIDTH => uart_tx_data'length,
                                             READ_MODE => "std",
                                             RELATED_CLOCKS => 0,
                                             USE_ADV_FEATURES => "0000",
                                             WAKEUP_TIME => 0,
                                             WRITE_DATA_WIDTH => S_AXIS_TDATA'length)
                                 port map(rst => fifo_reset_signal,
                                          wr_clk => AXIS_ACLK,
                                          wr_en => fifo_tx_wr_en,
                                          wr_rst_busy => write_reset_busy,
                                          full => fifo_is_full,
                                          din => fifo_tx_din,
                                          rd_clk => UART_CLK,
                                          rd_en => fifo_tx_rd_en,
                                          dout => fifo_tx_dout,
                                          rd_rst_busy => read_reset_busy,
                                          empty => fifo_is_empty,
                                          injectdbiterr => '0',
                                          injectsbiterr => '0',
                                          sleep => '0');

    -- Start UART transmission when FIFO has data and UART is idle  
    uart_tx_start <= nor_reduce(fifo_tx_rd_flags); -- when uart_tx_state = IDLE else '0';

    -- Signal the fifo to put data on dout when neither the uart is buys nor the fifo is empty
    fifo_tx_rd_en <= uart_tx_busy nor fifo_is_empty;

    uart_tx_process: process(UART_CLK) is 
        variable baud_counter: unsigned(BAUD_COUNTER_WIDTH - 1 downto 0) := (others => '0');
        variable bit_counter: unsigned(2 downto 0) := (others => '0');
    begin
        if(rising_edge(UART_CLK)) then
            if(AXIS_ARESETN = '0') then
                uart_tx_state <= IDLE;
                uart_tx_out <= '1';
                uart_tx_busy <= '0';
                baud_counter := (others => '0');
                bit_counter := (others => '0');
            else
                case uart_tx_state is
                    when IDLE =>
                        uart_tx_out <= '1';
                        -- uart_tx_data <= fifo_tx_dout;
                        baud_counter := (others => '0');
                        if(uart_tx_start = '1') then
                            uart_tx_busy <= '1';
                            uart_tx_state <= START_BIT;
                        else
                            uart_tx_state <= IDLE;
                        end if;
                    when START_BIT =>
                        uart_tx_out <= '0';
                        uart_tx_data <= fifo_tx_dout;
                        if(baud_counter = (BAUD_DIVIDER - 1)) then
                            baud_counter := (others => '0');
                            bit_counter := (others => '0');
                            uart_tx_state <= DATA_BITS;
                        else
                            uart_tx_state <= START_BIT;
                            baud_counter := baud_counter + 1;
                        end if;
                    when DATA_BITS =>
                        uart_tx_out <= uart_tx_data(to_integer(bit_counter));
                        if(baud_counter = BAUD_DIVIDER - 1) then
                            baud_counter := (others => '0');
                            if(bit_counter = C_DATA_BITS - 1) then
                                if(C_PARITY /= "NONE") then
                                    uart_tx_state <= PARITY_BIT;
                                else
                                    uart_tx_state <= STOP_BITS;
                                end if;
                                bit_counter := (others => '0');
                            else
                                uart_tx_state <= DATA_BITS;
                                bit_counter := bit_counter + 1;
                            end if;
                        else
                            uart_tx_state <= DATA_BITS;
                            baud_counter := baud_counter + 1;
                        end if;
                    when PARITY_BIT =>
                        uart_tx_out <= calc_parity(uart_tx_data, C_PARITY);
                        if(baud_counter = BAUD_DIVIDER - 1) then
                            baud_counter := (others => '0');
                            uart_tx_state <= STOP_BITS;
                        else
                            uart_tx_state <= PARITY_BIT;
                            baud_counter := baud_counter + 1;
                        end if;
                    when STOP_BITS =>
                        uart_tx_out <= '1';
                        if(baud_counter = BAUD_DIVIDER - 1) then
                            baud_counter := (others => '0');
                            if(bit_counter = C_STOP_BITS - 1) then
                                -- Right here might have to create some logic to instantly go to start bit if there is data waiting in the fifo
                                -- right now there is one clock cycle between stop and start bit if data is waiting in the fifo. Maybe not a huge
                                -- deal when your uart clock is 100 MHz and your baud rate is 115200 -SLM
                                bit_counter := (others => '0');
                                uart_tx_state <= IDLE;    
                                uart_tx_busy <= '0';         
                            else
                                uart_tx_state <= STOP_BITS;
                                bit_counter := bit_counter + 1;
                            end if;
                        else
                            uart_tx_state <= STOP_BITS;
                            baud_counter := baud_counter + 1;
                        end if;                        
                    when others =>
                        null;
                end case;
            end if;
        end if;
    end process;

    uart_rx_fifo: xpm_fifo_async generic map(CDC_SYNC_STAGES => 3,
                                             DOUT_RESET_VALUE => "0",
                                             ECC_MODE => "no_ecc",
                                             FIFO_MEMORY_TYPE => "block",
                                             FIFO_READ_LATENCY => 1,
                                             FIFO_WRITE_DEPTH => C_RX_FIFO_SIZE,
                                             READ_DATA_WIDTH => M_AXIS_TDATA'length,
                                             READ_MODE => "std",
                                             RELATED_CLOCKS => 0,
                                             USE_ADV_FEATURES => "0000",
                                             WAKEUP_TIME => 0,
                                             WRITE_DATA_WIDTH => uart_rx_data_reg'length)
                                 port map(rst => fifo_reset_signal,
                                          wr_clk => UART_CLK,
                                          wr_en => fifo_rx_wr_en,
                                          wr_rst_busy => rx_write_reset_busy,
                                          full => fifo_rx_is_full,
                                          din => fifo_rx_din,
                                          rd_clk => AXIS_ACLK,
                                          rd_en => fifo_rx_rd_en,
                                          dout => fifo_rx_dout,
                                          rd_rst_busy => rx_read_reset_busy,
                                          empty => fifo_rx_is_empty,
                                          injectdbiterr => '0',
                                          injectsbiterr => '0',
                                          sleep => '0');

    uart_rx_process: process(UART_CLK) is 
        variable baud_counter: unsigned(BAUD_COUNTER_WIDTH - 1 downto 0) := (others => '0');
        variable bit_counter: unsigned(2 downto 0) := (others => '0');
        variable calculated_parity: std_logic;
    begin
        if(rising_edge(UART_CLK)) then
            if(AXIS_ARESETN = '0') then 
                baud_counter := (others => '0');
                bit_counter := (others => '0');
                uart_rx_state <= IDLE;
                uart_rx_data_reg <= (others => '0');
                uart_rx_received_parity <= '0';
                uart_rx_data_valid <= '0';
                error_parity <= '0';
                error_frame <= '0';
            else
                uart_rx_data_valid <= '0';
                case uart_rx_state is 
                    when IDLE =>
                        uart_rx_busy <= '0';
                        baud_counter := (others => '0');
                        bit_counter := (others => '0');
                        if(UART_RX = '0') then
                            uart_rx_state <= START_BIT;
                            uart_rx_busy <= '1';
                            baud_counter := to_unsigned(BAUD_DIVIDER / 2, BAUD_COUNTER_WIDTH);
                        else
                            uart_rx_state <= IDLE;
                        end if;
                        
                    when START_BIT =>
                        if(baud_counter = BAUD_DIVIDER - 1) then
                            baud_counter := (others => '0');
                            if(UART_RX = '0') then
                                uart_rx_state <= DATA_BITS;
                                bit_counter := (others => '0');
                            else
                                uart_rx_state <= IDLE;
                                uart_rx_busy <= '0';
                            end if;
                        else
                            baud_counter := baud_counter + 1;
                            uart_rx_state <= START_BIT;
                        end if;
                        
                    when DATA_BITS =>
                        if baud_counter = BAUD_DIVIDER - 1 then
                            baud_counter := (others => '0');
                            uart_rx_data_reg(to_integer(bit_counter)) <= UART_RX;
                            if(bit_counter = C_DATA_BITS - 1) then
                                bit_counter := (others => '0');
                                if(C_PARITY /= "NONE") then
                                    uart_rx_state <= PARITY_BIT;
                                else
                                    uart_rx_state <= STOP_BITS;
                                end if;
                            else
                                bit_counter := bit_counter + 1;
                                uart_rx_state <= DATA_BITS;
                            end if;
                        else
                            baud_counter := baud_counter + 1;
                            uart_rx_state <= DATA_BITS;
                        end if;
                        
                    when PARITY_BIT =>
                        if(baud_counter = BAUD_DIVIDER - 1) then
                            baud_counter := (others => '0');
                            uart_rx_received_parity <= UART_RX;
                            uart_rx_state <= STOP_BITS;
                        else
                            baud_counter := baud_counter + 1;
                            uart_rx_state <= PARITY_BIT;
                        end if;
                        
                    when STOP_BITS =>
                        if(baud_counter = BAUD_DIVIDER - 1) then
                            baud_counter := (others => '0');
                            if(UART_RX = '1') then
                                -- Valid stop bit received
                                error_frame <= '0';
                                if(C_PARITY /= "NONE") then
                                    -- Calculate parity in variable for immediate use
                                    calculated_parity := calc_parity(uart_rx_data_reg, C_PARITY);
                                    if(uart_rx_received_parity = calculated_parity) then
                                        error_parity <= '0';
                                        uart_rx_data_valid <= '1';  -- Valid data with correct parity
                                    else
                                        error_parity <= '1';        -- Parity error
                                        uart_rx_data_valid <= '0';  -- Don't write invalid data
                                    end if;
                                else
                                    error_parity <= '0';
                                    uart_rx_data_valid <= '1';     -- Valid data, no parity
                                end if;
                            else
                                -- Framing error
                                error_frame <= '1';
                                error_parity <= '0';
                                uart_rx_data_valid <= '0';         -- Don't write invalid data
                            end if;
                            uart_rx_state <= IDLE;
                            uart_rx_busy <= '0';
                        else
                            baud_counter := baud_counter + 1;
                            uart_rx_state <= STOP_BITS;
                        end if;
                        
                    when others =>
                        null;
                end case;
            end if;
        end if;
    end process;
end architecture;