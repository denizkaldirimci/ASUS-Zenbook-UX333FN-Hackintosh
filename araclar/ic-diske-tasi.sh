#!/bin/zsh
# Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
# OpenCore'u ic diskin acilis (EFI) bolumune KOPYALAR (EFI/OC). Windows dosyalarina dokunmaz.
# Kullanim: sudo zsh ic-diske-tasi.sh <paket klasoru> <bolum, ornek disk0s1> <Partition UUID>
#   Paket klasorunde EFI/OC ve SHA256.txt bulunmali. SHA256.txt (paket klasorunde):
#     find EFI -type f ! -name ".*" -print0 | sort -z | xargs -0 shasum -a 256 > SHA256.txt
#   Partition UUID: diskutil info disk0s1 | grep "Partition UUID"
# Geri almak: sudo zsh ic-diskten-kaldir.sh <bolum> <Partition UUID>
# Once ic-diski-yedekle.sh ile bolumu yedekle.
[[ $# -eq 3 ]] || { sed -n "3,9p" "$0"; exit 1 }
cd "$1" || exit 1
D=$2; BEKLENEN=$3; PAKET=$PWD; N=$(mktemp -d /tmp/ic-efi.XXXXXX)
dur() { echo "DURDU: $1"; bitir; exit 1 }
bitir() { cd /; mount | grep -q " on /private$N " && { sync; diskutil unmount $D >/dev/null || diskutil unmount force $D >/dev/null }; rmdir $N 2>/dev/null }
bagla() { diskutil mount $=1 -mountPoint $N $D >/dev/null || { echo "DURDU: $D baglanamadi"; rmdir $N; exit 1 } }
win() { (cd $N && find EFI/Microsoft EFI/Boot -type f ! -name '._*' | sort | tr '\n' '\0' | xargs -0 shasum -a 256) }
[[ $EUID -eq 0 || -n $DENEME ]] || { echo "Basina sudo koyarak calistir."; rmdir $N; exit 1 }
[[ "$(diskutil info $D | awk '/Partition UUID/{print $NF}')" == $BEKLENEN ]] || dur "$D beklenen bolum degil"
[[ -z "$(diskutil info $D | awk -F': *' '/Mount Point/{print $2}')" ]] || dur "$D zaten bagli, once ayir"
shasum -a 256 -c SHA256.txt >/dev/null 2>&1 || dur "paket dosyalari bozuk"
bagla ""
[[ -f $N/EFI/Microsoft/Boot/bootmgfw.efi ]] || dur "Windows acilis dosyasi bulunamadi"
[[ ! -e $N/EFI/OC && ! -e $N/EFI/OC.yeni ]] || dur "ic diskte zaten bir OC klasoru var"
BOS=$(df -k $N | awk 'NR==2{print $4}'); GEREK=$(( $(du -sk EFI | cut -f1) + 15000 ))
(( BOS > GEREK )) || dur "yer yetmiyor (bos $BOS KB, gereken $GEREK KB)"
W1=$(win); KOK1=$(ls -A $N); echo "1/4 Windows dosyalari kaydedildi ($(echo $W1 | wc -l | tr -d ' ') dosya)"
geri() { rm -rf $N/EFI/OC.yeni $N/EFI/OC; dur "$1 (eklenenler silindi)" }
COPYFILE_DISABLE=1 cp -RX EFI/OC $N/EFI/OC.yeni || geri "kopyalama hatasi"
find $N/EFI/OC.yeni -name '._*' -delete
diff -r EFI/OC $N/EFI/OC.yeni >/dev/null || geri "kopya farkli"
mv $N/EFI/OC.yeni $N/EFI/OC || geri "adlandirma hatasi"
echo "2/4 OpenCore kopyalandi"
sync; diskutil unmount $D >/dev/null || dur "ayrilamadi"
sleep 2; bagla readOnly
TAM=$(cd $N && shasum -a 256 -c $PAKET/SHA256.txt 2>/dev/null | grep -c ': OK$'); TOPLAM=$(wc -l < SHA256.txt | tr -d ' ')
echo "3/4 Yeniden baglayip okudum: $TAM/$TOPLAM dosya saglam"
W2=$(win); [[ "$W1" == "$W2" ]] && echo "4/4 Windows dosyalari birebir ayni" || echo "UYARI: Windows dosyalarinda fark var"
YENI=$(comm -13 <(echo $KOK1 | sort) <(ls -A $N | sort)); [[ -n $YENI ]] && echo "not: kokte yeni oge: $YENI"
echo "Bos yer: $(df -h $N | awk 'NR==2{print $4}')"
S=0; [[ $TAM == $TOPLAM && "$W1" == "$W2" ]] || S=1
bitir; (( S == 0 )) && echo "TAMAM" || echo "SORUN VAR: yeniden baslatma, ic-diskten-kaldir.sh ile geri al"
exit $S
