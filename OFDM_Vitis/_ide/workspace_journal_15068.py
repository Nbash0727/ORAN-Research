# 2026-04-11T15:26:06.884622800
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

comp = client.get_component(name="app_ofdm")
comp.build()

comp.build()

platform = client.get_component(name="platform_ofdm")
status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

comp.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

comp.build()

comp.build()

comp.build()

comp = client.get_component(name="app_ofdm")
status = comp.import_files(from_loc="$COMPONENT_LOCATION/../../IS-WIN_Research/IS-WIN_Research/Milestone3", files=["src_backup"], dest_dir_in_cmp = "app_ofdm")

comp = client.get_component(name="app_ofdm")
comp.build()

status = platform.build()

comp.build()

client.delete_component(name="app_ofdm")

client.delete_component(name="componentName")

comp = client.create_app_component(name="app_ofdm",platform = "$COMPONENT_LOCATION/../platform_ofdm/export/platform_ofdm/platform_ofdm.xpfm",domain = "standalone_microblaze_0")

comp = client.get_component(name="app_ofdm")
status = comp.import_files(from_loc="", files=["C:\GRAD\DigitalCom\IS-WIN_Research\IS-WIN_Research\Milestone3\src_backup"])

comp = client.get_component(name="app_ofdm")
comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

vitis.dispose()

