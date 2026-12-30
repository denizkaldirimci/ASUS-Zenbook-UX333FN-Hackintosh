# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
import struct,sys
b=open(sys.argv[1],'rb').read(); print(b[:20], 'vbt', struct.unpack_from('<H',b,20)[0])
o=struct.unpack_from('<I',b,0x1c)[0]; h=b[o:]; assert h[:16].startswith(b'BIOS_DATA_BLOCK'),h[:16]
ver,hs,bs=struct.unpack_from('<HHH',h,16); print('BDB surum',ver)
P={0:'HDMI-A',1:'HDMI-B',2:'HDMI-C',3:'HDMI-D',4:'LVDS',5:'TV',6:'CRT',7:'DP-B',8:'DP-C',9:'DP-D',10:'DP-A',11:'DP-E',12:'HDMI-E'}
X={0x40:'AUX-A',0x10:'AUX-B',0x20:'AUX-C',0x30:'AUX-D',0x50:'AUX-E',0x60:'AUX-F'}
DDC={0:'-',1:'pin1(DDI B)',2:'pin2(DDI C)',3:'pin4(DDI D)',4:'pin3(DDI F)'}
i=hs
while i<bs:
    t=h[i]; n=struct.unpack_from('<H',h,i+1)[0]; d=h[i+3:i+3+n]; i+=3+n
    if t==1: print('blok1 genel',d.hex())
    if t==2:
        sz=d[4]; print('crt_ddc_pin',d[0],'aygit boyu',sz)
        for k in range(5,len(d)-sz+1,sz):
            c=d[k:k+sz]; hd,ty=struct.unpack_from('<HH',c,0)
            if not ty: continue
            f=c[23]
            print('handle %#x tur %#06x cikis %s ddc_alani=%d -> %s aux=%s lspcon=%d hpd_ters=%d serit_ters=%d hdmi=%d dp=%d tmds=%d seviye_kaydirici=%d max_hiz=%d redriver=%d/%d'%(hd,ty,P.get(c[16],c[16]),c[19],DDC.get(c[19],c[19]),X.get(c[25],hex(c[25])),f>>2&1,f>>4&1,f>>1&1,c[24]&1,c[24]>>1&1,c[24]>>2&1,c[7]&31,c[7]>>5,c[5],c[6]))
            print('   ham',c.hex())
