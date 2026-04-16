# 2026-04-14T13:54:38.008894400
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

comp = client.get_component(name="app_ofdm")
comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

comp.build()

platform = client.get_component(name="platform_ofdm")
status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

comp.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../../IS-WIN_Research/TCP_OFDM/Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

status = platform.build()

comp.build()

