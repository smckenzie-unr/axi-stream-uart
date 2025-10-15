#ARTY-Z7 board IO34 on zynq pin W10 --> UART TX
#ARTY-Z7 board IO35 on zynq pin W6 --> UART RX


set_property PACKAGE_PIN W10 [get_ports UART_txd]
set_property IOSTANDARD LVCMOS33 [get_ports UART_txd]

set_property PACKAGE_PIN W6 [get_ports UART_rxd]
set_property IOSTANDARD LVCMOS33 [get_ports UART_rxd]
