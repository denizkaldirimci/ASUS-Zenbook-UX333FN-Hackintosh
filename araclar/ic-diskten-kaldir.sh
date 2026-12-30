#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Ic diskteki OpenCore klasorunu (EFI/OC) siler. Windows dosyalarina dokunmaz.
# Kullanim: sudo zsh ic-diskten-kaldir.sh <bolum, ornek disk0s1> <Partition UUID>
[[ $# -eq 2 ]] || { sed -n "3,4p" "$0"; exit 1 }
D=$1; BEKLENEN=$2; N=$(mktemp -d /tmp/ic-efi.XXXXXX)
[[ $EUID -eq 0 || -n $DENEME ]] || { echo "Basina sudo koyarak calistir."; rmdir $N; exit 1 }
[[ "$(diskutil info $D | awk '/Partition UUID/{print $NF}')" == $BEKLENEN ]] || { echo "$D beklenen bolum degil"; rmdir $N; exit 1 }
diskutil mount -mountPoint $N $D >/dev/null || { rmdir $N; exit 1 }
rm -rf $N/EFI/OC $N/EFI/OC.yeni; ls $N/EFI; sync; diskutil unmount $D; rmdir $N 2>/dev/null
