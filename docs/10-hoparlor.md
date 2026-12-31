# 10. Hoparlör

**Sorun:** Bir yeniden başlatmadan sonra ses sustu. Sürücü çalışıyor, ses düzeyi açık görünüyordu.

**Olası neden:** AppleALC'nin 44 numaralı düzeni, codec'e `COEF 0x0F = 0x7774` yazıyor ama `COEF 0x40 = 0x8800` yazmıyor. Linux çekirdeği aynı codec için ikisini de gönderiyor (`ALC294_FIXUP_ASUS_SPK`). Eksik değer önceki oturumdan kalmışsa ses çalışıyor, kalmamışsa çalışmıyor. Düzeltme bir soğuk açılışla aynı ana denk geldiği için neden kesin olarak ayrıştırılmadı.

**Çözüm:** Eksik komut açılışa, iki komut birden uyanışa eklendi. AppleALC'nin programı değişmiyor, yalnızca `Info.plist` içindeki düzen verisi değişiyor:

```
python3 yamalar/applealc-ux333.py AppleALC.kext <hedef klasör>
```

Betik, AppleALC 1.9.8 sürümünden `AppleALC-UX333.kext` üretir.

**Sonuç:** Ses açılışta ve uykudan sonra çalışıyor.

**Sonradan eklendi:** Bu düzeltme, Windows'tan yeniden başlatınca hoparlörün susmasını önlemiyordu. Onun nedeni ve çözümü [21. adımda](21-windows-sonrasi-ses.md).
