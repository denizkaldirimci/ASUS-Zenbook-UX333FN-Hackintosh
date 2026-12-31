#!/usr/bin/env python3
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
"""AppleALC 1.9.8'in ALC294 / layout 44 ayarina UX333FN hoparloru icin eksik komutlari ekler.

Kullanim: python3 applealc-ux333.py <AppleALC.kext> <hedef klasor>
Sonuc   : <hedef klasor>/AppleALC-UX333.kext   (kaynak kext degismez)

Eklenen (codec 0x20):
  COEF 0x40 = 0x8800   acilista ve uyanista   Linux cekirdegindeki ALC294_FIXUP_ASUS_SPK
  COEF 0x0f = 0x7774   uyanista (acilista zaten var)   Linux cekirdegindeki ALC294_FIXUP_ASUS_SPK
  COEF 0x66 = 0x1881   acilista ve uyanista   Windows'tan kalan 0x1899 dahili hoparloru susturuyor (docs/21)
ve 0x19 pini = 0x24, acilista ve uyanista: kulaklik cikisi icin (docs/22, asil duzeltme ALC294JackFix.kext)
"""
import os, plistlib, shutil, sys

CODEC, LAYOUT = 0x10EC0294, 44
COEF40 = bytes.fromhex('0205004002048800')
COEF0F = bytes.fromhex('0205000f02047774')
COEF66 = bytes.fromhex('0205006602041881')
PIN19 = bytes.fromhex('01970724')

def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    kaynak, hedef = sys.argv[1].rstrip('/'), os.path.join(sys.argv[2], 'AppleALC-UX333.kext')
    if os.path.exists(hedef):
        sys.exit(f'{hedef} zaten var, uzerine yazilmadi')
    with open(os.path.join(kaynak, 'Contents/Info.plist'), 'rb') as f:
        p = plistlib.load(f)
    bulunan = [e for e in p['IOKitPersonalities']['as.vit9696.AppleALC']['HDAConfigDefault']
               if e.get('CodecID') == CODEC and e.get('LayoutID') == LAYOUT]
    if len(bulunan) != 1:
        sys.exit(f'ALC294 layout {LAYOUT} beklenen sekilde bulunamadi ({len(bulunan)} kayit)')
    e = bulunan[0]
    if COEF40 in e['ConfigData'] or e['ConfigData'].count(COEF0F) != 1:
        sys.exit('ConfigData beklenen icerikte degil; bu AppleALC surumu icin yamayi gozden gecir')
    e['ConfigData'] = e['ConfigData'].replace(COEF0F, COEF40 + COEF0F) + COEF66 + PIN19
    e['WakeConfigData'] = e['WakeConfigData'] + COEF40 + COEF0F + COEF66 + PIN19
    shutil.copytree(kaynak, hedef)
    with open(os.path.join(hedef, 'Contents/Info.plist'), 'wb') as f:
        plistlib.dump(p, f, sort_keys=False)
    print('hazir:', hedef)

main()
