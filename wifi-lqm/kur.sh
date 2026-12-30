#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Wi-Fi kalite yardimcisini kurar. Geri almak icin: sudo zsh kaldir.sh
set -e
cd "${0:A:h}"
[[ $EUID -eq 0 ]] || { echo "Basina sudo koyarak calistir."; exit 1 }
W=$(networksetup -listallhardwareports | awk '/Hardware Port: Wi-Fi/{getline; print $2}')
[[ "$W" == en0 ]] || { echo "Wi-Fi en0 degil ($W). Hicbir sey kurulmadi."; exit 1 }
[[ -x wifi-lqm ]] || { echo "Once derle: zsh derle.sh"; exit 1 }
echo "Once : $(./wifi-lqm en0 oku)"
install -d -o root -g wheel -m 755 /Library/PrivilegedHelperTools
install -o root -g wheel -m 755 wifi-lqm /Library/PrivilegedHelperTools/wifi-lqm
launchctl bootout system/local.wifi-lqm 2>/dev/null || true
install -o root -g wheel -m 644 local.wifi-lqm.plist /Library/LaunchDaemons/local.wifi-lqm.plist
sleep 1
launchctl bootstrap system /Library/LaunchDaemons/local.wifi-lqm.plist
sleep 3
echo "Sonra: $(./wifi-lqm en0 oku)"
launchctl print system/local.wifi-lqm | grep -E '^[[:space:]]*state =' || true
