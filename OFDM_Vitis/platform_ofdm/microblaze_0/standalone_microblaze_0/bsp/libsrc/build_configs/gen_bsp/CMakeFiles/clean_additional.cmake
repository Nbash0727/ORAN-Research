# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "")
  file(REMOVE_RECURSE
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\include\\lwipopts.h"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\include\\sleep.h"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\include\\xemac_ieee_reg.h"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\include\\xiltimer.h"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\include\\xlwipconfig.h"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\include\\xtimer_config.h"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\lib\\liblwip220.a"
  "C:\\GRAD\\DigitalCom\\OFDM_Vitis\\platform_ofdm\\microblaze_0\\standalone_microblaze_0\\bsp\\lib\\libxiltimer.a"
  )
endif()
