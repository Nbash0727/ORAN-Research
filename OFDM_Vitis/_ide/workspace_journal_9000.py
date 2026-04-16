# 2026-04-11T11:30:32.374587300
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

advanced_options = client.create_advanced_options_dict(dt_overlay="0")

platform = client.create_platform_component(name = "platform_ofdm",hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa",os = "standalone",cpu = "microblaze_0",domain_name = "standalone_microblaze_0",generate_dtb = False,advanced_options = advanced_options,compiler = "gcc")

platform = client.get_component(name="platform_ofdm")
status = platform.build()

comp = client.create_app_component(name="app_ofdm",platform = "$COMPONENT_LOCATION/../platform_ofdm/export/platform_ofdm/platform_ofdm.xpfm",domain = "standalone_microblaze_0")

comp = client.get_component(name="app_ofdm")
status = comp.import_files(from_loc="", files=["C:\GRAD\HPC\IS-WIN_Research\IS-WIN_Research\Milestone3\TCP_OFDM\lwip_tcp_OFDM_server\src"])

comp = client.get_component(name="app_ofdm")
comp.build()

vitis.dispose()

