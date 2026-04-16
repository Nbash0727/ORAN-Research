# 2026-03-02T13:32:30.816966
import vitis

client = vitis.create_client()
client.set_workspace(path="TCP_OFDM")

vitis.dispose()

