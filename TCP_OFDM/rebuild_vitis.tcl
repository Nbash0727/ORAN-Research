# rebuild_vitis.tcl
# Run from terminal: xsct rebuild_vitis.tcl
# Or from XSCT console: source /path/to/rebuild_vitis.tcl

# ============================================================
# CONFIGURATION — edit these paths
# ============================================================
set workspace   /home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM
set xsa_path    /home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/Microblaze_OFDM_4Ant.xsa
set platform    Microblaze_OFDM_4Ant
set app_name    lwip_tcp_OFDM_server
set app_src     /home/drew/Documents/IS-WIN_Research/Milestone3/TCP_OFDM/lwip_tcp_OFDM_server/src
set proc        microblaze_0
set os          standalone

# ============================================================
# 1. Set workspace
# ============================================================
setws $workspace
puts "Workspace set to $workspace"

# ============================================================
# 2. Nuke old platform and app
# ============================================================
puts "Cleaning old platform and application..."
catch {app remove $app_name}
catch {platform remove $platform}

file delete -force $workspace/$platform
file delete -force $workspace/$app_name

# ============================================================
# 3. Rebuild platform from new XSA
# ============================================================
puts "Creating platform from $xsa_path ..."
platform create \
    -name $platform \
    -hw   $xsa_path \
    -proc $proc     \
    -os   $os

platform generate
puts "Platform built successfully."

# ============================================================
# 4. Rebuild application from YOUR sources only
# ============================================================
puts "Creating application $app_name ..."
app create \
    -name     $app_name \
    -platform $platform \
    -domain   standalone_$proc \
    -template {Empty Application}

# Delete the empty placeholder src
file delete -force $workspace/$app_name/src

# Import YOUR custom sources directly
importsources \
    -name $app_name \
    -path $app_src

app build -name $app_name
puts "Application built successfully."
puts "Done. Flash $workspace/$app_name/build/${app_name}.elf"