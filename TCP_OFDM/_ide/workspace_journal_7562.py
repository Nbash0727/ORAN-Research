# 2026-02-16T11:41:55.933476
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

advanced_options = client.create_advanced_options_dict(dt_overlay="0")

platform = client.create_platform_component(name = "Microblaze_OFDM_TCP",hw_design = "$COMPONENT_LOCATION/../Microblaze_OFDM_wrapper.xsa",os = "standalone",cpu = "microblaze_0",domain_name = "standalone_microblaze_0",generate_dtb = False,advanced_options = advanced_options,compiler = "gcc")

platform = client.get_component(name="Microblaze_OFDM_TCP")
domain = platform.get_domain(name="standalone_microblaze_0")

status = domain.set_lib(lib_name="lwip220", path="/tools/Xilinx/2025.1/Vitis/data/embeddedsw/ThirdParty/sw_services/lwip220_v1_2")

status = domain.regenerate()

status = platform.build()

status = domain.set_config(option = "lib", param = "lwip220_dhcp", value = "true", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_lwip_dhcp_does_acd_check", value = "true", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_mem_size", value = "524288", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_memp_n_pbuf", value = "1024", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_memp_n_tcp_seg", value = "1024", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_n_rx_descriptors", value = "512", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_n_tx_descriptors", value = "512", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_pbuf_pool_size", value = "16384", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_tcp_snd_buf", value = "65535", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "lwip220_tcp_wnd", value = "65535", lib_name="lwip220")

status = domain.set_config(option = "lib", param = "XILTIMER_en_interval_timer", value = "true", lib_name="xiltimer")

status = domain.regenerate()

status = platform.build()

comp = client.create_app_component(name="lwip_tcp_OFDM_server",platform = "$COMPONENT_LOCATION/../Microblaze_OFDM_TCP/export/Microblaze_OFDM_TCP/Microblaze_OFDM_TCP.xpfm",domain = "standalone_microblaze_0",template = "lwip_tcp_perf_server")

status = platform.build()

comp = client.get_component(name="lwip_tcp_OFDM_server")
comp.build()

status = platform.build()

comp.build()

status = domain.set_config(option = "lib", param = "lwip220_temac_phy_link_speed", value = "CONFIG_LINKSPEED100", lib_name="lwip220")

status = domain.regenerate()

status = platform.build()

status = platform.build()

comp.build()

vitis.dispose()

