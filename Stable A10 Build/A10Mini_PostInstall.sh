#!/bin/bash

mkdir -p /storage/.config /etc/modprobe.d

# 1. Fix RetroArch D-Pad (b11-b14) & strip phantom analog axes
cat << 'EOF' > /storage/.config/a10_ra_joypad.sh
#!/bin/bash
CFG="/tmp/joypads/GO-Super Gamepad.cfg"
if [ -f "$CFG" ]; then
    sed -i 's/^input_a_btn = .*/input_a_btn = "0"/' "$CFG"
    sed -i 's/^input_b_btn = .*/input_b_btn = "1"/' "$CFG"
    sed -i 's/^input_up_btn = .*/input_up_btn = "11"/' "$CFG"
    sed -i 's/^input_down_btn = .*/input_down_btn = "12"/' "$CFG"
    sed -i 's/^input_left_btn = .*/input_left_btn = "13"/' "$CFG"
    sed -i 's/^input_right_btn = .*/input_right_btn = "14"/' "$CFG"
    sed -i 's/^input_select_btn = .*/input_select_btn = "8"/' "$CFG"
    sed -i 's/^input_start_btn = .*/input_start_btn = "9"/' "$CFG"
    sed -i 's/^input_enable_hotkey_btn = .*/input_enable_hotkey_btn = "10"/' "$CFG"
    sed -i 's/^input_menu_toggle_btn = .*/input_menu_toggle_btn = "2"/' "$CFG"

    sed -i '/_axis = /d' "$CFG"
    sed -i '/input_l3_btn/d' "$CFG"
    sed -i '/input_r3_btn/d' "$CFG"
    sed -i 's/^input_state_slot_increase_btn = .*/input_state_slot_increase_btn = "12"/' "$CFG"
    sed -i 's/^input_state_slot_decrease_btn = .*/input_state_slot_decrease_btn = "11"/' "$CFG"
fi
EOF
chmod +x /storage/.config/a10_ra_joypad.sh
/storage/.config/a10_ra_joypad.sh

RA_CFG="/storage/.config/retroarch/retroarch.cfg"
if [ -f "$RA_CFG" ]; then
    sed -i 's/^input_player1_analog_dpad_mode = .*/input_player1_analog_dpad_mode = "0"/' "$RA_CFG"
fi

touch /storage/.config/autostart.sh
chmod +x /storage/.config/autostart.sh
if ! grep -q "a10_ra_joypad.sh" /storage/.config/autostart.sh; then
    echo "/storage/.config/a10_ra_joypad.sh &" >> /storage/.config/autostart.sh
fi

# 2. Initialize Arch R pacman keyring (fixes OTA updates) & enable SSH permanently
pacman-key --init >/dev/null 2>&1
pacman-key --populate archr >/dev/null 2>&1
systemctl enable --now sshd >/dev/null 2>&1

# 3. Protect Arch-R's custom mod_ArchR.txt from PortMaster self-updates
cat << 'EOF' > /storage/.config/mod_ArchR.txt.bak
#!/bin/bash
#
# SPDX-License-Identifier: MIT
#

## Modular - ArchR
PORT_32BIT="${PORT_32BIT:-"N"}"

case "$0" in
*/westonwrap*.sh)
    export -n CFW_NAME
    CFW_NAME=ROCKNIX
    if pgrep -f "[p]ugwash .*fifo_control" >/dev/null 2>&1; then
        [ -p /dev/shm/portmaster/pm_input ] &&
            timeout 2 sh -c 'echo exit >/dev/shm/portmaster/pm_input' 2>/dev/null
        sleep 0.5
        pkill -9 -f "[p]ugwash .*fifo_control" >/dev/null 2>&1
        rm -f /dev/shm/portmaster/pm_input /dev/shm/portmaster/pm_done
    fi
    ;;
esac

if [ -f "/usr/lib/libluajit-5.1.so.2" ] && grep -qs 'runtime="solarus-' "$0" 2>/dev/null; then
    export LD_PRELOAD="/usr/lib/libluajit-5.1.so.2${LD_PRELOAD:+:$LD_PRELOAD}"
fi

if [[ "$PORT_32BIT" == "Y" ]]; then
    export SPA_PLUGIN_DIR="/usr/lib32/spa-0.2"
    export PIPEWIRE_MODULE_DIR="/usr/lib32/pipewire-0.3/"
fi

export LIBGL_DRIVERS_PATH=/usr/lib32/dri:/usr/lib/dri

# Use for Godot 2
GODOT2_OPTS="-r ${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} -f"

# Use for Godot 3+
GODOT_OPTS="--resolution ${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} -f"

pm_platform_helper() {
    if [ -e "$PM_PIPE" ]; then
        PortMasterDialogExit
    fi

    if [ -e "/usr/bin/portmaster_sway_fullscreen.sh" ]; then
        /usr/bin/portmaster_sway_fullscreen.sh "$(basename "$1")"
    fi
}
EOF

if [ -d "/storage/roms/ports/PortMaster" ]; then
    cp -f "/storage/.config/mod_ArchR.txt.bak" "/storage/roms/ports/PortMaster/mod_ArchR.txt"
fi

if ! grep -q "mod_ArchR.txt.bak" /storage/.config/autostart.sh; then
    cat << 'EOF' >> /storage/.config/autostart.sh
if [ -f "/storage/.config/mod_ArchR.txt.bak" ] && [ -d "/storage/roms/ports/PortMaster" ]; then
    cp -f "/storage/.config/mod_ArchR.txt.bak" "/storage/roms/ports/PortMaster/mod_ArchR.txt"
fi
EOF
fi

# 4. Persist RTL8188FTV Wi-Fi power-save disable across /etc resets
cat << 'EOF' > /storage/.config/rtl8188fu.conf
options rtl8188fu rtw_power_mgnt=0 rtw_enusbss=0
options 8188fu rtw_power_mgnt=0 rtw_enusbss=0
EOF
cp -f /storage/.config/rtl8188fu.conf /etc/modprobe.d/rtl8188fu.conf

if ! grep -q "rtl8188fu.conf" /storage/.config/autostart.sh; then
    cat << 'EOF' >> /storage/.config/autostart.sh
if [ -f "/storage/.config/rtl8188fu.conf" ]; then
    mkdir -p /etc/modprobe.d
    cp -f "/storage/.config/rtl8188fu.conf" "/etc/modprobe.d/rtl8188fu.conf"
fi
EOF
fi

exit 0
