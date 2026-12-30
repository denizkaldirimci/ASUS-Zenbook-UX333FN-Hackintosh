#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Ic diskteki EFI bolumunu SALT OKUNUR baglar, listesini ve yedegini alir, geri ayirir. Diske yazmaz.
# Kullanim: sudo zsh ic-diski-yedekle.sh <bolum, ornek disk0s1> <hedef klasor>
[[ $# -eq 2 ]] || { sed -n "3,4p" "$0"; exit 1 }
D=$1; SAHIP=${SUDO_USER:-$USER}; HEDEF=$2
N=/tmp/ic-efi-$$
BAGLI=$(diskutil info $D | awk -F': *' '/Mount Point/{print $2}')
if [[ -n $BAGLI ]]; then echo "$D zaten bagli ($BAGLI), once ayir."; exit 1; fi
if [[ -e $HEDEF ]]; then echo "$HEDEF zaten var, uzerine yazmiyorum."; exit 1; fi
mkdir -p $N; ayir() { cd /; diskutil unmount $D || echo "UYARI: $D ayrilamadi"; rmdir $N 2>/dev/null }
diskutil mount readOnly -mountPoint $N $D || { rmdir $N; exit 1 }
trap ayir EXIT
mkdir -p $HEDEF
{ date; diskutil info $D; df -k $N; echo; ls -laR $N } > $HEDEF/liste.txt 2>&1
cp -RX $N/ $HEDEF/icerik/ 2>>$HEDEF/liste.txt; diff -r $N $HEDEF/icerik >> $HEDEF/liste.txt 2>&1 && echo "Yedek birebir ayni"
chown -R $SAHIP $HEDEF
df -h $N | tail -1
