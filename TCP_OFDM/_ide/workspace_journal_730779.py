# 2026-03-04T09:39:47.819871
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

platform = client.get_component(name="Microblaze_OFDM_4Ant")
status = platform.build()

comp = client.get_component(name="lwip_tcp_OFDM_server")
comp.build()

vitis.dispose()

