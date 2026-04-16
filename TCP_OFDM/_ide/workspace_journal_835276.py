# 2026-03-04T10:10:28.489418
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

client.delete_component(name="lwip_tcp_OFDM_server")

client.delete_component(name="Microblaze_OFDM_4Ant")

platform = client.create_platform_component(name = "Microblaze_OFDM_4Ant",hw_design = "$COMPONENT_LOCATION/../Microblaze_OFDM_4Ant.xsa",os = "standalone",cpu = "microblaze_0",domain_name = "standalone_microblaze_0",generate_dtb = True)

platform = client.get_component(name="Microblaze_OFDM_4Ant")
domain = platform.get_domain(name="standalone_microblaze_0")

domain = platform.get_domain(name="standalone_microblaze_0")

status = domain.set_lib(lib_name="lwip220")

status = domain.set_lib(lib_name="xiltimer")

status = domain.set_config(option = "lib", param = "XILTIMER_en_interval_timer", value = "true", lib_name="xiltimer")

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

status = domain.set_config(option = "lib", param = "lwip220_temac_phy_link_speed", value = "CONFIG_LINKSPEED100", lib_name="lwip220")

status = platform.build()

comp = client.create_app_component(name="lwip_tcp_OFDM_server",platform = "$COMPONENT_LOCATION/../Microblaze_OFDM_4Ant/export/Microblaze_OFDM_4Ant/Microblaze_OFDM_4Ant.xpfm",domain = "standalone_microblaze_0",template = "empty_application")

comp = client.get_component(name="lwip_tcp_OFDM_server")
comp.build()

vitis.dispose()

