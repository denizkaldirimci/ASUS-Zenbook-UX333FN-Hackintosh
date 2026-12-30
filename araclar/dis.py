# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
import sys,os,struct,subprocess,re,tempfile
# Kullanim: dis.py <kext kimligi> <sembol...>  |  dis.py <kext kimligi> -l <desen>
sys.path.insert(0,os.path.dirname(os.path.abspath(sys.argv[0]))); from kc import load
P='/System/Library/KernelCollections/BootKernelExtensions.kc'
ents,segs,ks,sy=load(P,sys.argv[1]); _,_,_,kn=load(P,'com.apple.kernel')
allv=sorted(set(sy.values())); inv={v:k for k,v in kn.items()}; inv.update({v:k for k,v in sy.items()})
f=open(P,'rb')
def rd(va,k):
    for n,v,sz,off,fs in segs:
        if v<=va<v+sz: f.seek(off+va-v); return f.read(k)
def cstr(va):
    b=rd(va,96)
    if not b: return ''
    b=b.split(b'\0')[0]
    return b.decode() if len(b)>1 and all(32<=c<127 or c in(9,10) for c in b) else ''
if sys.argv[2]=='-l':
    for k,v in sorted(sy.items(),key=lambda x:x[1]):
        if re.search(sys.argv[3],k): print(hex(v),k)
    sys.exit()
for name in sys.argv[2:]:
    a=sy[name]; e=next((v for v in allv if v>a),a+4096); b=rd(a,min(e-a,6000))
    d=tempfile.mkdtemp(); open(d+'/a.s','w').write('.globl _f\n_f:\n.byte '+','.join(map(str,b))+'\n')
    subprocess.check_call(['clang','-arch','x86_64','-c',d+'/a.s','-o',d+'/a.o'])
    print('=====',name,hex(a),len(b))
    L=[]
    for l in subprocess.check_output(['otool','-tV',d+'/a.o']).decode().splitlines()[2:]:
        m=re.match(r'([0-9a-f]{16})\s+(.*)',l)
        if m: L.append((int(m[1],16),m[2].replace('\t',' ')))
    for i,(o,t) in enumerate(L):
        nx=L[i+1][0] if i+1<len(L) else len(b)
        c=re.search(r'\b(callq|jmp|j\w+)\s+(0x[0-9a-f]+)',t)
        if c:
            tv=int(c[2],16); tv=tv-(1<<64) if tv>>63 else tv; t+='   ; '+(inv.get(a+tv) or hex(tv))
        r=re.search(r'(-?0x[0-9a-f]+)\(%rip\)',t)
        if r:
            ta=a+nx+int(r[1],16); t+='   ; -> '+(inv.get(ta) or repr(cstr(ta)) or hex(ta))
        print('%5x  %s'%(o,t))
