# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  #Adding Page
  set Page_0 [ipgui::add_page $IPINST -name "Page 0"]
  ipgui::add_param $IPINST -name "FFT_SIZE" -parent ${Page_0}
  ipgui::add_param $IPINST -name "N_FRAMES" -parent ${Page_0}


}

proc update_PARAM_VALUE.FFT_SIZE { PARAM_VALUE.FFT_SIZE } {
	# Procedure called to update FFT_SIZE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.FFT_SIZE { PARAM_VALUE.FFT_SIZE } {
	# Procedure called to validate FFT_SIZE
	return true
}

proc update_PARAM_VALUE.N_FRAMES { PARAM_VALUE.N_FRAMES } {
	# Procedure called to update N_FRAMES when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.N_FRAMES { PARAM_VALUE.N_FRAMES } {
	# Procedure called to validate N_FRAMES
	return true
}


proc update_MODELPARAM_VALUE.FFT_SIZE { MODELPARAM_VALUE.FFT_SIZE PARAM_VALUE.FFT_SIZE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.FFT_SIZE}] ${MODELPARAM_VALUE.FFT_SIZE}
}

proc update_MODELPARAM_VALUE.N_FRAMES { MODELPARAM_VALUE.N_FRAMES PARAM_VALUE.N_FRAMES } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.N_FRAMES}] ${MODELPARAM_VALUE.N_FRAMES}
}

