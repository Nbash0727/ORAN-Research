# 2026-04-11T14:53:03.413789800
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

comp = client.get_component(name="app_ofdm")
comp.build()

platform = client.get_component(name="platform_ofdm")
domain = platform.get_domain(name="standalone_microblaze_0")

status = domain.set_lib(lib_name="lwip220", path="C:\Xilinx\2025.1\2025.1\Vitis\data\embeddedsw\ThirdParty\sw_services\lwip220_v1_2")

comp.build()

status = platform.build()

comp.build()

vitis.dispose()

