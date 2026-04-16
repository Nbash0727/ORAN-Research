# 2026-03-02T10:58:34.629721
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

platform = client.get_component(name="Microblaze_OFDM_TCP")
status = platform.update_hw(hw_design = "$COMPONENT_LOCATION/../Microblaze_Echo_Server_wrapper.xsa")

status = platform.build()

status = platform.build()

comp = client.get_component(name="lwip_tcp_OFDM_server")
comp.build()

status = platform.build()

comp.build()

status = comp.clean()

status = platform.build()

comp.build()

domain = platform.get_domain(name="standalone_microblaze_0")

status = domain.regenerate()

status = platform.build()

status = platform.build()

comp.build()

status = platform.build()

comp.build()

vitis.dispose()

