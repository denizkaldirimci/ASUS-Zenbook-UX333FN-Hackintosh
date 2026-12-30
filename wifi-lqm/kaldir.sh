#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Wi-Fi kalite yardimcisini tamamen kaldirir ve degeri eski haline (-2) getirir.
cd "${0:A:h}"
[[ $EUID -eq 0 ]] || { echo "Basina sudo koyarak calistir."; exit 1 }
launchctl bootout system/local.wifi-lqm 2>/dev/null
rm -f /Library/LaunchDaemons/local.wifi-lqm.plist /Library/PrivilegedHelperTools/wifi-lqm /var/log/wifi-lqm.log
./wifi-lqm en0 yaz -2
echo "Kaldirildi: $(./wifi-lqm en0 oku)"
