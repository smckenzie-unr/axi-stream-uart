# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  #Adding Group
  set Block_Parameters [ipgui::add_group $IPINST -name "Block Parameters"]
  set C_UART_CLOCK_FREQ_MHZ [ipgui::add_param $IPINST -name "C_UART_CLOCK_FREQ_MHZ" -parent ${Block_Parameters}]
  set_property tooltip {[C_UART_CLOCK_FREQ_MHZ] Sets the uart clock frequency for baud rate calculation.} ${C_UART_CLOCK_FREQ_MHZ}
  set C_TX_TRIGGER [ipgui::add_param $IPINST -name "C_TX_TRIGGER" -parent ${Block_Parameters}]
  set_property tooltip {[C_TX_TRIGGER] Enables a trigger to transmit data from the UART TX.} ${C_TX_TRIGGER}
  set C_INTERRUPTS [ipgui::add_param $IPINST -name "C_INTERRUPTS" -parent ${Block_Parameters}]
  set_property tooltip {Will enable the UART interrupt signals} ${C_INTERRUPTS}

  #Adding Group
  set UART_Parameters [ipgui::add_group $IPINST -name "UART Parameters"]
  set C_BAUDRATE [ipgui::add_param $IPINST -name "C_BAUDRATE" -parent ${UART_Parameters}]
  set_property tooltip {[C_BAUDRATE] Sets the UART Baudrate} ${C_BAUDRATE}
  set C_DATA_BITS [ipgui::add_param $IPINST -name "C_DATA_BITS" -parent ${UART_Parameters} -widget comboBox]
  set_property tooltip {[C_DATA_BITS] Set the number of bits in the data for UART} ${C_DATA_BITS}
  set C_PARITY [ipgui::add_param $IPINST -name "C_PARITY" -parent ${UART_Parameters} -widget comboBox]
  set_property tooltip {[C_PARITY] Sets the parity bit of the UART} ${C_PARITY}
  set C_STOP_BITS [ipgui::add_param $IPINST -name "C_STOP_BITS" -parent ${UART_Parameters} -widget comboBox]
  set_property tooltip {[C_STOP_BITS] Sets the number of stop bits in the UART} ${C_STOP_BITS}

  #Adding Group
  set UART_FIFO_Parameters [ipgui::add_group $IPINST -name "UART FIFO Parameters"]
  set C_TX_FIFO_SIZE [ipgui::add_param $IPINST -name "C_TX_FIFO_SIZE" -parent ${UART_FIFO_Parameters}]
  set_property tooltip {[C_TX_FIFO_SIZE] Sets the fifo depth for tx data bits} ${C_TX_FIFO_SIZE}
  set C_RX_FIFO_SIZE [ipgui::add_param $IPINST -name "C_RX_FIFO_SIZE" -parent ${UART_FIFO_Parameters}]
  set_property tooltip {[C_RX_FIFO_SIZE] Sets the RX fifo depth for databits} ${C_RX_FIFO_SIZE}


}

proc update_PARAM_VALUE.C_BAUDRATE { PARAM_VALUE.C_BAUDRATE } {
	# Procedure called to update C_BAUDRATE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_BAUDRATE { PARAM_VALUE.C_BAUDRATE } {
	# Procedure called to validate C_BAUDRATE
	return true
}

proc update_PARAM_VALUE.C_DATA_BITS { PARAM_VALUE.C_DATA_BITS } {
	# Procedure called to update C_DATA_BITS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_DATA_BITS { PARAM_VALUE.C_DATA_BITS } {
	# Procedure called to validate C_DATA_BITS
	return true
}

proc update_PARAM_VALUE.C_INTERRUPTS { PARAM_VALUE.C_INTERRUPTS } {
	# Procedure called to update C_INTERRUPTS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_INTERRUPTS { PARAM_VALUE.C_INTERRUPTS } {
	# Procedure called to validate C_INTERRUPTS
	return true
}

proc update_PARAM_VALUE.C_PARITY { PARAM_VALUE.C_PARITY } {
	# Procedure called to update C_PARITY when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_PARITY { PARAM_VALUE.C_PARITY } {
	# Procedure called to validate C_PARITY
	return true
}

proc update_PARAM_VALUE.C_RX_FIFO_SIZE { PARAM_VALUE.C_RX_FIFO_SIZE } {
	# Procedure called to update C_RX_FIFO_SIZE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_RX_FIFO_SIZE { PARAM_VALUE.C_RX_FIFO_SIZE } {
	# Procedure called to validate C_RX_FIFO_SIZE
	return true
}

proc update_PARAM_VALUE.C_STOP_BITS { PARAM_VALUE.C_STOP_BITS } {
	# Procedure called to update C_STOP_BITS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_STOP_BITS { PARAM_VALUE.C_STOP_BITS } {
	# Procedure called to validate C_STOP_BITS
	return true
}

proc update_PARAM_VALUE.C_TX_FIFO_SIZE { PARAM_VALUE.C_TX_FIFO_SIZE } {
	# Procedure called to update C_TX_FIFO_SIZE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_TX_FIFO_SIZE { PARAM_VALUE.C_TX_FIFO_SIZE } {
	# Procedure called to validate C_TX_FIFO_SIZE
	return true
}

proc update_PARAM_VALUE.C_TX_TRIGGER { PARAM_VALUE.C_TX_TRIGGER } {
	# Procedure called to update C_TX_TRIGGER when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_TX_TRIGGER { PARAM_VALUE.C_TX_TRIGGER } {
	# Procedure called to validate C_TX_TRIGGER
	return true
}

proc update_PARAM_VALUE.C_UART_CLOCK_FREQ_MHZ { PARAM_VALUE.C_UART_CLOCK_FREQ_MHZ } {
	# Procedure called to update C_UART_CLOCK_FREQ_MHZ when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_UART_CLOCK_FREQ_MHZ { PARAM_VALUE.C_UART_CLOCK_FREQ_MHZ } {
	# Procedure called to validate C_UART_CLOCK_FREQ_MHZ
	return true
}


proc update_MODELPARAM_VALUE.C_UART_CLOCK_FREQ_MHZ { MODELPARAM_VALUE.C_UART_CLOCK_FREQ_MHZ PARAM_VALUE.C_UART_CLOCK_FREQ_MHZ } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_UART_CLOCK_FREQ_MHZ}] ${MODELPARAM_VALUE.C_UART_CLOCK_FREQ_MHZ}
}

proc update_MODELPARAM_VALUE.C_BAUDRATE { MODELPARAM_VALUE.C_BAUDRATE PARAM_VALUE.C_BAUDRATE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_BAUDRATE}] ${MODELPARAM_VALUE.C_BAUDRATE}
}

proc update_MODELPARAM_VALUE.C_DATA_BITS { MODELPARAM_VALUE.C_DATA_BITS PARAM_VALUE.C_DATA_BITS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_DATA_BITS}] ${MODELPARAM_VALUE.C_DATA_BITS}
}

proc update_MODELPARAM_VALUE.C_PARITY { MODELPARAM_VALUE.C_PARITY PARAM_VALUE.C_PARITY } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_PARITY}] ${MODELPARAM_VALUE.C_PARITY}
}

proc update_MODELPARAM_VALUE.C_STOP_BITS { MODELPARAM_VALUE.C_STOP_BITS PARAM_VALUE.C_STOP_BITS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_STOP_BITS}] ${MODELPARAM_VALUE.C_STOP_BITS}
}

proc update_MODELPARAM_VALUE.C_TX_FIFO_SIZE { MODELPARAM_VALUE.C_TX_FIFO_SIZE PARAM_VALUE.C_TX_FIFO_SIZE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_TX_FIFO_SIZE}] ${MODELPARAM_VALUE.C_TX_FIFO_SIZE}
}

proc update_MODELPARAM_VALUE.C_RX_FIFO_SIZE { MODELPARAM_VALUE.C_RX_FIFO_SIZE PARAM_VALUE.C_RX_FIFO_SIZE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_RX_FIFO_SIZE}] ${MODELPARAM_VALUE.C_RX_FIFO_SIZE}
}

proc update_MODELPARAM_VALUE.C_TX_TRIGGER { MODELPARAM_VALUE.C_TX_TRIGGER PARAM_VALUE.C_TX_TRIGGER } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_TX_TRIGGER}] ${MODELPARAM_VALUE.C_TX_TRIGGER}
}

