# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# UEFI imajindaki LZMA bolumlerini acar ve $VBT tablolarini bulur (salt okuma)
import sys,lzma,struct,uuid
LZ=uuid.UUID('EE4E5898-3914-4259-9D6E-DC7BD79403CF').bytes_le
out=[]
def tara(b,yol,d=0):
    i=-1
    while (i:=b.find(b'$VBT',i+1))>=0:
        n=struct.unpack_from('<H',b,i+0x18)[0] if i+0x30<len(b) else 0
        if 200<n<20000: out.append((yol,i,b[i:i+n]))
    if d>5: return
    i=-1
    while (i:=b.find(LZ,i+1))>=0:
        of=struct.unpack_from('<H',b,i+16)[0]
        s=i-4+of
        for k in {s,i+20,i+24}:
            try:
                x=lzma.LZMADecompressor(format=lzma.FORMAT_ALONE); c=x.decompress(b[k:])
                if len(c)>64: tara(c,yol+'>%x(%d)'%(i,len(c)),d+1); break
            except lzma.LZMAError: pass
b=open(sys.argv[1],'rb').read(); print(len(b)); tara(b,'')
seen={}
for y,o,v in out:
    if v in seen: continue
    seen[v]=1; print(y,hex(o),len(v),v[:20]); open('vbt_%d.bin'%len(seen),'wb').write(v)
