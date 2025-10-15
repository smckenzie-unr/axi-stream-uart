# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  #Adding Group
  set AXI_Parameters [ipgui::add_group $IPINST -name "AXI Parameters"]
  set AXI_ADDRESS_BUS_WIDTH [ipgui::add_param $IPINST -name "AXI_ADDRESS_BUS_WIDTH" -parent ${AXI_Parameters} -widget comboBox]
  set_property tooltip {[AXI_ADDRESS_BUS_WIDTH] Sets the axi address bus width.} ${AXI_ADDRESS_BUS_WIDTH}
  set AXI_DATA_BUS_WIDTH [ipgui::add_param $IPINST -name "AXI_DATA_BUS_WIDTH" -parent ${AXI_Parameters} -widget comboBox]
  set_property tooltip {[AXI_DATA_BUS_WIDTH] Sets the axi data bus width.} ${AXI_DATA_BUS_WIDTH}

  #Adding Group
  set Version [ipgui::add_group $IPINST -name "Version" -layout horizontal]
  set FW_MAJOR [ipgui::add_param $IPINST -name "FW_MAJOR" -parent ${Version}]
  set_property tooltip {[FW_MAJOR] Sets the FW major version} ${FW_MAJOR}
  set FW_MINOR [ipgui::add_param $IPINST -name "FW_MINOR" -parent ${Version}]
  set_property tooltip {[FW_MINOR] Sets the FW minor version} ${FW_MINOR}
  set FW_PATCH [ipgui::add_param $IPINST -name "FW_PATCH" -parent ${Version}]
  set_property tooltip {[FW_PATCH] Sets the FW patch version.} ${FW_PATCH}

  #Adding Group
  set Build_Date [ipgui::add_group $IPINST -name "Build Date"]
  set DATE_CODE [ipgui::add_param $IPINST -name "DATE_CODE" -parent ${Build_Date}]
  set_property tooltip {[DATE_CODE] Sets the build date in hex} ${DATE_CODE}


}

proc update_PARAM_VALUE.AXI_ADDRESS_BUS_WIDTH { PARAM_VALUE.AXI_ADDRESS_BUS_WIDTH } {
	# Procedure called to update AXI_ADDRESS_BUS_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.AXI_ADDRESS_BUS_WIDTH { PARAM_VALUE.AXI_ADDRESS_BUS_WIDTH } {
	# Procedure called to validate AXI_ADDRESS_BUS_WIDTH
	return true
}

proc update_PARAM_VALUE.AXI_DATA_BUS_WIDTH { PARAM_VALUE.AXI_DATA_BUS_WIDTH } {
	# Procedure called to update AXI_DATA_BUS_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.AXI_DATA_BUS_WIDTH { PARAM_VALUE.AXI_DATA_BUS_WIDTH } {
	# Procedure called to validate AXI_DATA_BUS_WIDTH
	return true
}

proc update_PARAM_VALUE.DATE_CODE { PARAM_VALUE.DATE_CODE } {
	# Procedure called to update DATE_CODE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.DATE_CODE { PARAM_VALUE.DATE_CODE } {
	# Procedure called to validate DATE_CODE
	return true
}

proc update_PARAM_VALUE.FW_MAJOR { PARAM_VALUE.FW_MAJOR } {
	# Procedure called to update FW_MAJOR when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.FW_MAJOR { PARAM_VALUE.FW_MAJOR } {
	# Procedure called to validate FW_MAJOR
	return true
}

proc update_PARAM_VALUE.FW_MINOR { PARAM_VALUE.FW_MINOR } {
	# Procedure called to update FW_MINOR when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.FW_MINOR { PARAM_VALUE.FW_MINOR } {
	# Procedure called to validate FW_MINOR
	return true
}

proc update_PARAM_VALUE.FW_PATCH { PARAM_VALUE.FW_PATCH } {
	# Procedure called to update FW_PATCH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.FW_PATCH { PARAM_VALUE.FW_PATCH } {
	# Procedure called to validate FW_PATCH
	return true
}

proc update_PARAM_VALUE.C_S_AXI_BASEADDR { PARAM_VALUE.C_S_AXI_BASEADDR } {
	# Procedure called to update C_S_AXI_BASEADDR when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_S_AXI_BASEADDR { PARAM_VALUE.C_S_AXI_BASEADDR } {
	# Procedure called to validate C_S_AXI_BASEADDR
	return true
}

proc update_PARAM_VALUE.C_S_AXI_HIGHADDR { PARAM_VALUE.C_S_AXI_HIGHADDR } {
	# Procedure called to update C_S_AXI_HIGHADDR when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_S_AXI_HIGHADDR { PARAM_VALUE.C_S_AXI_HIGHADDR } {
	# Procedure called to validate C_S_AXI_HIGHADDR
	return true
}


proc update_MODELPARAM_VALUE.AXI_ADDRESS_BUS_WIDTH { MODELPARAM_VALUE.AXI_ADDRESS_BUS_WIDTH PARAM_VALUE.AXI_ADDRESS_BUS_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.AXI_ADDRESS_BUS_WIDTH}] ${MODELPARAM_VALUE.AXI_ADDRESS_BUS_WIDTH}
}

proc update_MODELPARAM_VALUE.AXI_DATA_BUS_WIDTH { MODELPARAM_VALUE.AXI_DATA_BUS_WIDTH PARAM_VALUE.AXI_DATA_BUS_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.AXI_DATA_BUS_WIDTH}] ${MODELPARAM_VALUE.AXI_DATA_BUS_WIDTH}
}

proc update_MODELPARAM_VALUE.FW_MAJOR { MODELPARAM_VALUE.FW_MAJOR PARAM_VALUE.FW_MAJOR } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.FW_MAJOR}] ${MODELPARAM_VALUE.FW_MAJOR}
}

proc update_MODELPARAM_VALUE.FW_MINOR { MODELPARAM_VALUE.FW_MINOR PARAM_VALUE.FW_MINOR } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.FW_MINOR}] ${MODELPARAM_VALUE.FW_MINOR}
}

proc update_MODELPARAM_VALUE.FW_PATCH { MODELPARAM_VALUE.FW_PATCH PARAM_VALUE.FW_PATCH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.FW_PATCH}] ${MODELPARAM_VALUE.FW_PATCH}
}

proc update_MODELPARAM_VALUE.DATE_CODE { MODELPARAM_VALUE.DATE_CODE PARAM_VALUE.DATE_CODE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.DATE_CODE}] ${MODELPARAM_VALUE.DATE_CODE}
}

