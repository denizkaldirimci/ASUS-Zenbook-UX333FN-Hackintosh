# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
import struct,sys
# Cekirdek koleksiyonundaki (KC) bir kext'in segment ve sembollerini okur
def load(path,want):
    f=open(path,'rb'); h=f.read(32); n,z=struct.unpack('<II',h[16:24]); lc=f.read(z); o=0; ents={}; segs=[]
    for _ in range(n):
        c,s=struct.unpack_from('<II',lc,o)
        if c==0x80000035:
            va,fo,so=struct.unpack_from('<QQI',lc,o+8); ents[lc[o+so:o+s].split(b'\0')[0].decode()]=(va,fo)
        if c==0x19: segs.append((lc[o+8:o+24].split(b'\0')[0].decode(),)+struct.unpack_from('<QQQQ',lc,o+24))
        o+=s
    if want is None: return ents,segs,None,None
    va,fo=ents[want]; f.seek(fo); h=f.read(32); n,z=struct.unpack('<II',h[16:24]); lc=f.read(z); o=0; ks=[]; syms={}
    for _ in range(n):
        c,s=struct.unpack_from('<II',lc,o)
        if c==0x19: ks.append((lc[o+8:o+24].split(b'\0')[0].decode(),)+struct.unpack_from('<QQQQ',lc,o+24))
        if c==2:
            so,ns,sto,sts=struct.unpack_from('<IIII',lc,o+8); f.seek(so); sy=f.read(ns*16); f.seek(sto); st=f.read(sts)
            for i in range(ns):
                x,t,se,d,v=struct.unpack_from('<IBBHQ',sy,i*16)
                if v and (t&0x0e)==0x0e: syms[st[x:st.index(b'\0',x)].decode()]=v
        o+=s
    return ents,segs,ks,syms
