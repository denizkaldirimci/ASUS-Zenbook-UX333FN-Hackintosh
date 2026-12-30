#!/usr/bin/env python3
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
"""OpenCanopy'nin menu boyutunu UIScale yerine UXScale degiskeninden okumasini saglar (tek harf).

Kullanim: python3 opencanopy-uiscale.py <OpenCanopy.efi> <OpenCanopy-UX333.efi>

Neden: UIScale=2 menuyu buyutur ama Apple logosunu da once buyuk, sonra kucuk gosterir. Menuye ayri bir
degisken verince menu buyuk kalir, macOS logosu bastan normal boyutta gelir. OpenCore her guncellendiginde
ayni surumun OpenCanopy.efi dosyasina yeniden uygulanmalidir.
"""
import os, sys

ESKI, YENI = 'UIScale\0'.encode('utf-16-le'), 'UXScale\0'.encode('utf-16-le')

if len(sys.argv) != 3:
    sys.exit(__doc__)
with open(sys.argv[1], 'rb') as f:
    b = f.read()
if b.count(ESKI) != 1:
    sys.exit(f'"UIScale" metni {b.count(ESKI)} kez bulundu, 1 olmaliydi; dosya degistirilmedi')
if os.path.exists(sys.argv[2]):
    sys.exit(f'{sys.argv[2]} zaten var, uzerine yazilmadi')
with open(sys.argv[2], 'wb') as f:
    f.write(b.replace(ESKI, YENI))
print('hazir:', sys.argv[2])
