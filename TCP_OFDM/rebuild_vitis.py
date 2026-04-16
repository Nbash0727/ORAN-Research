import vitis
import shutil
import os

# ============================================================
# CONFIGURATION
# ============================================================
workspace   = "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM"
xsa_path    = "/home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant.xsa"
platform    = "Microblaze_OFDM_4Ant"
app_name    = "lwip_tcp_OFDM_server"
# Sources live OUTSIDE the workspace so they survive the nuke
app_src     = "/home/drew/Documents/IS-WIN_Research/Milestone3/src_backup"
workspace_src = f"{workspace}/{app_name}/src"
os_name     = "standalone"
proc        = "microblaze_0"

# ============================================================
# 0. Backup sources FIRST before touching anything
# ============================================================
if os.path.exists(workspace_src):
    print(f"Backing up sources from {workspace_src} to {app_src} ...")
    if os.path.exists(app_src):
        shutil.rmtree(app_src)
    shutil.copytree(workspace_src, app_src)
    print("Backup complete.")
elif not os.path.exists(app_src):
    print(f"ERROR: No sources found at {workspace_src} or {app_src}")
    print("Place your source files at {app_src} and rerun.")
    vitis.dispose()
    exit(1)
else:
    print(f"Using existing backup at {app_src}")

# ============================================================
# 1. Open workspace
# ============================================================
client = vitis.create_client()
client.set_workspace(workspace)
print(f"Workspace set to {workspace}")

# ============================================================
# 2. Nuke old platform and app
# ============================================================
print("Cleaning old platform and application...")
try:
    client.delete_component(name=app_name)
except:
    pass
try:
    client.delete_component(name=platform)
except:
    pass

for d in [f"{workspace}/{platform}", f"{workspace}/{app_name}"]:
    if os.path.exists(d):
        shutil.rmtree(d)
        print(f"Deleted {d}")

# ============================================================
# 3. Rebuild platform from new XSA
# ============================================================
print(f"Creating platform from {xsa_path} ...")
platform_comp = client.create_platform_component(
    name       = platform,
    hw_design  = xsa_path,
    os         = os_name,
    cpu        = proc
)

# Allow the server to process the new component metadata
import time
time.sleep(2)

domain_name = f"{os_name}_{proc}"
domain = platform_comp.get_domain(name=domain_name)

print(f"Configuring libraries for {domain_name}...")

# Use a try-except block for set_lib to handle libraries that are already present
for lib in ["lwip220", "xiltimer"]:
    try:
        print(f"Ensuring {lib} is enabled...")
        domain.set_lib(lib_name=lib)
    except Exception:
        print(f"Note: {lib} already enabled or managed by system.")

# Configure xiltimer using explicit keyword arguments
print("Setting xiltimer parameters...")
domain.set_config(option="lib", lib_name="xiltimer", param="XILTIMER_en_interval_timer", value="true")

# Configure lwip220 parameters
print("Setting lwip220 parameters...")
configs = {
    "lwip220_dhcp": "true",
    "lwip220_lwip_dhcp_does_acd_check": "true",
    "lwip220_mem_size": "524288",
    "lwip220_memp_n_pbuf": "1024",
    "lwip220_memp_n_tcp_seg": "1024",
    "lwip220_n_rx_descriptors": "512",
    "lwip220_n_tx_descriptors": "512",
    "lwip220_pbuf_pool_size": "16384",
    "lwip220_tcp_snd_buf": "65535",
    "lwip220_tcp_wnd": "65535",
    "lwip220_temac_phy_link_speed": "CONFIG_LINKSPEED100"
}

for param, value in configs.items():
    domain.set_config(option="lib", lib_name="lwip220", param=param, value=value)

print("Building platform...")
platform_comp.build()

# ============================================================
# 4. Rebuild application from backed-up sources
# ============================================================
print(f"Creating application {app_name} ...")
app_comp = client.create_app_component(
    name        = app_name,
    platform    = f"{workspace}/{platform}/export/{platform}/{platform}.xpfm",
    domain      = f"{os_name}_{proc}",
    template    = "empty_application"
)

app_src_dest = f"{workspace}/{app_name}/src"
if os.path.exists(app_src_dest):
    shutil.rmtree(app_src_dest)

shutil.copytree(app_src, app_src_dest)
print(f"Sources restored from backup to {app_src_dest}")

app_comp.build()
print("Application built successfully.")
print(f"Done. ELF at: {workspace}/{app_name}/build/{app_name}.elf")

# ============================================================
# 5. Program Board (Bitstream + ELF)
# ============================================================
import subprocess

elf_path  = f"{workspace}/{app_name}/build/{app_name}.elf"
# Vitis exports the bitstream here after platform build:
bit_path  = f"{workspace}/{platform}/export/{platform}/hw/sdt/{platform}.bit"

xsdb_script = f"""\
connect
targets -set -filter {{name =~ "*Arty*" || name =~ "*xc7a100t*"}}
fpga {bit_path}
targets -set -filter {{name == "MicroBlaze #0"}}
rst -system
dow {elf_path}
con
exit
"""

script_path = f"{workspace}/program_board.tcl"
with open(script_path, "w") as f:
    f.write(xsdb_script)

print(f"Running XSDB script: {script_path}")
result = subprocess.run(
    ["xsdb", script_path],
    capture_output=True,
    text=True
)

print("XSDB stdout:", result.stdout)
if result.returncode != 0:
    print("XSDB stderr:", result.stderr)
    print("Board programming failed.")
else:
    print("Board successfully programmed and running!")

vitis.dispose()