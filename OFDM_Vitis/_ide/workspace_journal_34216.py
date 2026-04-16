# 2026-04-13T20:01:48.906061200
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

vitis.dispose()

