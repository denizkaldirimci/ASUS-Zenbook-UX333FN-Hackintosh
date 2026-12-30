# 4. Uyku

**Sorun:** Bilgisayar uyur uyumaz geri uyanıyordu.

**Neden:** USB (XHC, XDCI), ses (HDAS), Wi-Fi/Bluetooth (CNVW) ve ağ (GLAN) aygıtları aynı uyandırma hattını, GPE `0x6D`'yi paylaşıyor.

**Çözüm:** DSDT'deki `GPRW` yöntemi `XPRW` olarak yeniden adlandırıldı. [`SSDT-GPRW`](../acpi/SSDT-GPRW.dsl), macOS'ta bu hat için "uyandırma yok" yanıtı veriyor. Diğer sistemlerde üreticinin yöntemi aynen çalışıyor. Yama Dortania'nın `SSDT-GPRW` dosyasından uyarlandı, yöntem RehabMan'e ait.

**Sonuç:** Uyku ve uyanma çalışıyor. Pille geçen bir gecede şarj %83'ten %79'a indi.

**Yan etki:** USB fare veya klavye bilgisayarı uyandırmaz.
