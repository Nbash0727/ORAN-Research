# 2026-03-04T09:29:23.757539
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

client.delete_component(name="lwip_tcp_OFDM_server")

client.delete_component(name="Microblaze_OFDM_4Ant")

platform = client.create_platform_component(name = "Microblaze_OFDM_4Ant",hw_design = "$COMPONENT_LOCATION/../Microblaze_OFDM_4Ant.xsa",os = "standalone",cpu = "microblaze_0",domain_name = "standalone_microblaze_0",generate_dtb = True)

platform = client.get_component(name="Microblaze_OFDM_4Ant")
domain = platform.get_domain(name="standalone_microblaze_0")

vitis.dispose()

