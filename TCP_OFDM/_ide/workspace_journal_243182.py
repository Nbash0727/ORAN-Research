# 2026-03-02T13:33:37.945922
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

platform = client.get_component(name="Microblaze_OFDM_4Ant")
status = platform.build()

comp = client.get_component(name="lwip_tcp_OFDM_server")
comp.build()

status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_OFDM_wrapper.xsa")

status = platform.build()

comp.build()

vitis.dispose()

