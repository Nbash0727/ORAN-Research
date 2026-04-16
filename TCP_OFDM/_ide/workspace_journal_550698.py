# 2026-03-03T11:09:10.202919
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

platform = client.get_component(name="Microblaze_OFDM_4Ant")
status = platform.build()

comp = client.get_component(name="lwip_tcp_OFDM_server")
comp.build()

status = platform.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_OFDM_4Ant.xsa")

status = platform.build()

status = platform.build()

comp.build()

status = platform.build()

comp.build()

status = platform.build()

comp.build()

status = platform.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

status = platform.build()

comp.build()

status = platform.build()

status = platform.build()

comp.build()

status = comp.clean()

status = platform.build()

status = platform.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

status = platform.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

status = platform.update_desc(desc="")

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_OFDM_4Ant.xsa")

status = platform.build()

comp.build()

status = comp.clean()

status = platform.build()

comp.build()

vitis.dispose()

