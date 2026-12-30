#!/usr/bin/env python3
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
"""Kendi Mac kimligini uretir ve config.plist'e yazar. Depodaki config.plist yalnizca ornek degerler tasir.

  python3 kimlik.py uret <macserial yolu> [Wi-Fi aygiti, varsayilan en0]
      5 aday uretir, kimlik-adaylari.json ve KONTROL-ET.txt dosyalarina yazar (ekrana yazmaz).
      macserial, OpenCore paketindeki Utilities/macserial klasorundedir.
  python3 kimlik.py uygula <satir 1-5> <kaynak config.plist> <hedef config.plist>
      Yalnizca seri numarasi, MLB, UUID ve ROM degerlerini degistirir.

Bu dosyalari ve doldurulmus config.plist'i kimseyle paylasma, depoya ekleme (.gitignore bunlari disarida tutar).
"""
import base64, json, os, plistlib, re, subprocess, sys, uuid

MODEL = 'MacBookPro15,2'
JSON, LISTE = 'kimlik-adaylari.json', 'KONTROL-ET.txt'
ALANLAR = ('SystemSerialNumber', 'MLB', 'SystemUUID', 'ROM')

def gizli_yaz(ad, metin):
    with os.fdopen(os.open(ad, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w') as f:
        f.write(metin)

def uret(macserial, aygit='en0'):
    c = subprocess.run([macserial, '-m', MODEL, '-n', '5'], capture_output=True, text=True, check=True).stdout
    ciftler = [tuple(x.strip() for x in s.split('|')) for s in c.splitlines() if '|' in s]
    m = re.search(r'ether ([0-9a-f:]{17})', subprocess.run(['ifconfig', aygit], capture_output=True, text=True).stdout)
    if len(ciftler) != 5 or not m:
        sys.exit('aday uretilemedi ya da ag aygitinin adresi okunamadi')
    adaylar = [dict(serial=s, mlb=b, uuid=str(uuid.uuid4()).upper(), rom=m[1].replace(':', '')) for s, b in ciftler]
    gizli_yaz(JSON, json.dumps(adaylar, indent=1))
    gizli_yaz(LISTE, 'checkcoverage.apple.com adresinde sirayla dene.\n'
              '"Gecersiz" / "bulunamadi" derse UYGUN. Bir Mac gosterirse UYGUN DEGIL, sonrakine gec.\n\n'
              + ''.join(f'  {i})  {a["serial"]}\n' for i, a in enumerate(adaylar, 1)))
    print(f'5 aday hazir: {LISTE}')

def uygula(satir, kaynak, hedef):
    if not 1 <= int(satir) <= 5:
        sys.exit('satir 1 ile 5 arasinda olmali')
    with open(JSON) as f:
        a = json.load(f)[int(satir) - 1]
    with open(kaynak, encoding='utf-8', newline='') as f:
        t = f.read()
    rom = bytes.fromhex(a['rom'])
    for alan, tur, deger in (('SystemSerialNumber', 'string', a['serial']), ('MLB', 'string', a['mlb']),
                             ('SystemUUID', 'string', a['uuid']), ('ROM', 'data', base64.b64encode(rom).decode())):
        bas = t.index('<key>PlatformInfo</key>')
        t, n = t[:bas], t[bas:]
        n, adet = re.subn(rf'(<key>{alan}</key>\s*<{tur}>)\s*[^<]*?\s*(</{tur}>)', lambda q: q[1] + deger + q[2], n)
        if adet != 1:
            sys.exit(f'{alan} {adet} kez bulundu, 1 olmaliydi; dosya yazilmadi')
        t += n
    once, sonra = plistlib.loads(open(kaynak, 'rb').read()), plistlib.loads(t.encode())
    for p in (once, sonra):
        for alan in ALANLAR:
            p['PlatformInfo']['Generic'].pop(alan)
    if once != sonra:
        sys.exit('beklenmeyen fark olustu; dosya yazilmadi')
    gizli_yaz(hedef, t)
    print(f'hazir: {hedef} (satir {satir})')

if len(sys.argv) in (3, 4) and sys.argv[1] == 'uret':
    uret(*sys.argv[2:])
elif len(sys.argv) == 5 and sys.argv[1] == 'uygula':
    uygula(*sys.argv[2:])
else:
    sys.exit(__doc__)
