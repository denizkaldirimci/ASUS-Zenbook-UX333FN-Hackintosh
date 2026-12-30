#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Gerekli: Xcode komut satiri araclari (xcode-select --install)
cd "${0:A:h}" && clang -O2 -Wall -target x86_64-apple-macos14.0 wifi-lqm.c -framework CoreFoundation -framework SystemConfiguration -o wifi-lqm && echo "hazir: wifi-lqm"
