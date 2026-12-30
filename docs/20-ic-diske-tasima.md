# 20. OpenCore'u iç diske taşıma

USB belleğe bağlı kalmamak için OpenCore, Windows'un da kullandığı EFI bölümüne kopyalandı. Bölüm yalnızca 104,9 MB olduğu için gereksiz `AirportItlwm_14.0` çıkarıldı, klasör 41,5 MB oldu. Windows'un dosyalarına dokunulmadı.

1. Bölümü yedekle:
   ```
   sudo zsh araclar/ic-diski-yedekle.sh disk0s1 ~/ic-disk-EFI-yedek
   ```
2. Hazır `EFI/OC` klasörünü ve `SHA256.txt` listesini içeren paketi kopyala. Kullanım, betiğin başında yazıyor:
   ```
   sudo zsh araclar/ic-diske-tasi.sh <paket klasörü> disk0s1 <Partition UUID>
   ```
   Betik doğru bölüm olduğunu, boş yeri ve Windows dosyalarını denetler. Kopyadan sonra bölümü yeniden bağlayıp her dosyayı karşılaştırır.
3. BIOS'ta (F2, gerekirse F7) **Boot > Add New Boot Option** ile `\EFI\OC\OpenCore.efi` yolunu ekle.
4. USB belleği çıkar, açılışta Esc ile OpenCore'u seç.
5. Sorunsuz açılırsa OpenCore'u **Boot Option #1** yap. **Windows Boot Manager** ikinci sırada kalsın.

**Geri almak:** `sudo zsh araclar/ic-diskten-kaldir.sh disk0s1 <Partition UUID>`

**Sonuç:** Bilgisayar USB bellek takılı değilken açılıyor, Windows menüden sorunsuz başlıyor. USB bellek kurtarma için saklanıyor.

**Windows saati:** Windows, macOS'tan sonra saati geri gösterebilir. Yönetici Komut İstemi'nde bir kez:

```
reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
```
