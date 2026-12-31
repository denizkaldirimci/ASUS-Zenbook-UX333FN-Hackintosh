#!/bin/bash
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Kullanim: derle.sh <MacKernelSDK yolu> <Lilu.kext yolu (DEBUG paketi)>
set -e; SDK=$(cd "$1"; pwd); R=$(cd "$2/Contents/Resources"; pwd); cd "$(dirname "$0")"; N=ALC294JackFix; T=$(mktemp -d); K=../../EFI/OC/Kexts/$N.kext
F="-target x86_64-apple-macos11.0 -mkernel -fno-builtin -fno-common -O2 -Wall -nostdinc -isystem $SDK/Headers -isystem $R -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT -fno-stack-protector -fvisibility=hidden -DPRODUCT_NAME=$N -DMODULE_VERSION=1.0.0"
C="$F -std=c++17 -fapple-kext -fno-exceptions -fno-rtti -Wno-inconsistent-missing-override"
clang++ $C -c $N.cpp -o $T/a.o
clang++ $C -c "$R/Library/plugin_start.cpp" -o $T/p.o
clang $F -c info.c -o $T/b.o
rm -rf $K; mkdir -p $K/Contents/MacOS; cp Info.plist $K/Contents/
clang++ -target x86_64-apple-macos11.0 -nostdlib -Xlinker -kext -Xlinker -export_dynamic -L"$SDK/Library/x86_64" $T/a.o $T/p.o $T/b.o -lkmod -o $K/Contents/MacOS/$N
strip -S $K/Contents/MacOS/$N; rm -rf $T
