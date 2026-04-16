# 0 "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/lop-config.dts"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp/lop-config.dts"

/dts-v1/;
/ {
        compatible = "system-device-tree-v1,lop";
        lops {
                lop_0 {
                        compatible = "system-device-tree-v1,lop,load";
                        load = "assists/baremetal_validate_comp_xlnx.py";
                };

                lop_1 {
                    compatible = "system-device-tree-v1,lop,assist-v1";
                    node = "/";
                    outdir = "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant/microblaze_0/standalone_microblaze_0/bsp";
                    id = "module,baremetal_validate_comp_xlnx";
                    options = "microblaze_0 /tools/Xilinx/2025.1/Vitis/data/embeddedsw/ThirdParty/sw_services/lwip220_v1_2/src /home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/_ide/.wsdata/.repo.yaml";
                };

        };
    };
