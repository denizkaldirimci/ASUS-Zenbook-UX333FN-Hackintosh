#!/bin/bash
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# Pilde gecen sureyi olcer: fis cekilince 10 dk kayit alir. Kullanim: pil-olc.sh <etiket>
D="$(cd "$(dirname "$0")" && pwd)"; O="$D/$1-$(date +%Y%m%d-%H%M).csv"
caffeinate -di -w $$ &
echo "saat,pilde,mA,mV,W,mAh,yuk" > "$O"
start=$(date +%s); n=0
while [ $(( $(date +%s) - start )) -lt 2700 ]; do
  s=$(ioreg -rn AppleSmartBattery -w0)
  g(){ echo "$s" | sed -nE "s/^ *\"$1\" = (.*)$/\1/p" | head -1; }
  e=$(g ExternalConnected); a=$(g InstantAmperage); v=$(g Voltage); c=$(g AppleRawCurrentCapacity)
  l=$(sysctl -n vm.loadavg | awk '{print $2}')
  if [ "$e" = "No" ]; then
    # isaretsiz 64 bit gosterimini isaretliye cevir
    a=$(perl -e 'my $a=shift; $a = -(~$a+1) if $a > 9223372036854775807; $a=~s/^18446744073709551616$/0/; print $a' "$a")
    w=$(perl -e 'printf "%.2f", abs($ARGV[0])*$ARGV[1]/1e6' -- "$a" "$v")
    echo "$(date +%H:%M:%S),1,$a,$v,$w,$c,$l" >> "$O"; n=$((n+1)); [ $n -ge 40 ] && break
  elif [ $n -gt 0 ]; then break; fi
  sleep 15
done
echo "$O"; awk -F, 'NR>9{w[++k]=$5; s+=$5; l+=$7} END{if(k){n=asort_(w,k); printf "ornek=%d ortalama=%.2f W medyan=%.2f W yuk=%.2f\n",k,s/k,w[int((k+1)/2)],l/k} else print "yeterli ornek yok"} function asort_(a,n, i,j,t){for(i=2;i<=n;i++){t=a[i];for(j=i-1;j>0&&a[j]>t;j--)a[j+1]=a[j];a[j+1]=t}return n}' "$O"
