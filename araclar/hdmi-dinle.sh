#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# HDMI sinyalini dinler: sinyal gelince "Glass", kopunca "Basso", ekran taninca "Hero" sesi calar. Hicbir ayari degistirmez.
# Kullanim: zsh hdmi-dinle.sh [saniye]   (ekran taninip 20 sn sabit kalinca ya da sure bitince kapanir)
SURE=${1:-900}; G=/System/Library/Sounds; SON=""; TANI=0; BAS=$SECONDS
ekran() { ioreg -rw0 -c IODisplayConnect -d1 | grep -c 'class IODisplayConnect' }
cal() { afplay $G/$1.aiff >/dev/null 2>&1 & }
coproc /usr/bin/log stream --style compact --predicate 'process == "kernel" AND sender BEGINSWITH "AppleIntelCFL" AND (eventMessage CONTAINS "[Hot_Plug] HPD is" OR eventMessage CONTAINS "Hot plug on port2" OR eventMessage CONTAINS "unplugged from port2" OR eventMessage CONTAINS "EDID read failed for FB2")' 2>/dev/null
P=$!; trap 'kill $P 2>/dev/null' EXIT
echo "basladi $(date +%T) ekran=$(ekran)"
while (( SECONDS - BAS < SURE )); do
  if read -t 1 -p L; then
    case $L in
      *"HPD is high"*) Y=var;; *"HPD is low"*|*"unplugged from port2"*) Y=yok;; *"EDID read failed"*) echo "$(date +%T) sinyal var ama kimlik okunamadi"; continue;; *) continue;;
    esac
    [[ $Y != $SON ]] && { echo "$(date +%T) sinyal $Y"; SON=$Y; [[ $Y == var ]] && cal Glass || cal Basso }
  fi
  N=$(ekran)
  if (( N > 1 )); then
    (( TANI == 0 )) && { TANI=$SECONDS; echo "$(date +%T) EKRAN TANINDI"; cal Hero }
    (( SECONDS - TANI >= 20 )) && { echo "$(date +%T) 20 sn sabit"; exit 0 }
  else (( TANI )) && echo "$(date +%T) ekran koptu"; TANI=0; fi
done
echo "sure bitti $(date +%T) ekran=$(ekran)"
