#!/bin/bash
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Kullanim: derle.sh <MacKernelSDK yolu>
set -e; cd "$(dirname "$0")"; SDK="$1"; T=$(mktemp -d); K=../../EFI/OC/Kexts/UVCProbeLengthFix.kext
F="-target x86_64-apple-macos11.0 -mkernel -fno-builtin -fno-common -O2 -Wall -nostdinc -isystem $SDK/Headers -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT -fno-stack-protector"
clang++ $F -std=c++17 -fapple-kext -fno-exceptions -fno-rtti -Wno-inconsistent-missing-override -c UVCProbeLengthFix.cpp -o $T/a.o
clang $F -c info.c -o $T/b.o
rm -rf $K; mkdir -p $K/Contents/MacOS; cp Info.plist $K/Contents/
clang++ -target x86_64-apple-macos11.0 -nostdlib -Xlinker -kext -Xlinker -export_dynamic -L$SDK/Library/x86_64 $T/a.o $T/b.o -lkmod -o $K/Contents/MacOS/UVCProbeLengthFix
