# 9. NVIDIA MX150'yi kalıcı kapatma

[`SSDT-UX333`](../acpi/SSDT-UX333.dsl) önceki klavye ışığı yamalarının yerine geçiyor ve kartı da yönetiyor. Hepsi yalnızca macOS'ta etkin, Windows'ta kart normal çalışıyor.

- **Açılışta:** `DGPO._INI`, macOS PCI aygıtlarını taramadan önce kartın elektriğini kesiyor.
- **Uyanışta:** Ürün yazılımı kartı geri açtığı için `EC0W` içinde yeniden kapatılıyor.
- **Geri açılmasın:** macOS, uyanıştan hemen sonra `PC05._ON` üzerinden kartı açan `HGON` yöntemini çağırıyor. Bu yöntem `XGON` olarak yeniden adlandırıldı ve macOS'ta etkisiz kaldı. Yeniden adlandırma yalnızca `SgRpSsdt` tablosuna uygulanmalı, çünkü aynı baytlar `OptTabl` tablosunda da geçiyor.
- **Bekleme:** `_WAK` sırasında tek çekirdek çalıştığı için `Sleep` yerine kısa `Stall` beklemeleri kullanıldı.
- **Klavye ışığı:** Her macOS açılışında tam parlak, uykudan sonra son seçilen kademede.

Yama, diske yazılmadan önce ACPICA'nın `acpiexec` aracıyla sınandı: açılış, uyanış, kart zaten kapalıyken uyanış ve Windows yolu.

**Sonuç:** Uyku ve uyanıştan sonra ortalama **4,17 W**, ortanca 3,96 W ([csv](../olcumler/04-kart-kalici-kapali.csv)). Kart açıkken 7,43 – 7,84 W idi. Windows'ta kart sorunsuz.
