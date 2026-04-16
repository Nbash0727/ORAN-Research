# Additional clean files
cmake_minimum_required(VERSION 3.16)

if("${CONFIG}" STREQUAL "" OR "${CONFIG}" STREQUAL "")
  file(REMOVE_RECURSE
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/include/lwipopts.h"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/include/sleep.h"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/include/xemac_ieee_reg.h"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/include/xiltimer.h"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/include/xlwipconfig.h"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/include/xtimer_config.h"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/lib/liblwip220.a"
  "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/lib/libxiltimer.a"
  )
endif()
