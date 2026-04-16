# 2026-03-04T09:21:22.947559
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

platform = client.get_component(name="Microblaze_OFDM_4Ant")
domain = platform.get_domain(name="standalone_microblaze_0")

status = domain.set_lib(lib_name="lwip220", path="/tools/Xilinx/2025.1/Vitis/data/embeddedsw/ThirdParty/sw_services/lwip220_v1_2")

vitis.dispose()

