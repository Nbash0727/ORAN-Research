connect
targets -set -filter {name =~ "*Arty*" || name =~ "*xc7a100t*"}
fpga /home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/export/Microblaze_OFDM_4Ant/hw/sdt/Microblaze_OFDM_4Ant.bit
targets -set -filter {name == "MicroBlaze #0"}
rst -system
dow /home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/lwip_tcp_OFDM_server/build/lwip_tcp_OFDM_server.elf
con
exit
