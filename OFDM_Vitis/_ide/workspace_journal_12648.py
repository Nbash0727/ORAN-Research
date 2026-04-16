# 2026-04-13T20:00:57.371559600
import vitis

client = vitis.create_client()
client.set_workspace(path="OFDM_Vitis")

vitis.dispose()

