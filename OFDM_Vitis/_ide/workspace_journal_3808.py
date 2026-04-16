# 2026-04-11T12:49:15.865096100
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

vitis.dispose()

