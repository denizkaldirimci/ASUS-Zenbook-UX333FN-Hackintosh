# 19. Mac kimliği

Apple ID ile giriş yapmadan önce bilgisayara, gerçek bir Mac'e ait olmayan kendi kimliği verildi. İlk kurulumda üretilen numara gerçek bir MacBook Pro'ya ait çıktığı için değiştirildi.

```
python3 araclar/kimlik.py uret <OpenCore paketi>/Utilities/macserial/macserial
```

1. `KONTROL-ET.txt` içindeki numaraları checkcoverage.apple.com adresinde sırayla dene.
2. "Geçersiz" diyen ilk satırı kullan. Bir Mac modeli gösteren satırı kullanma.
3. Seçtiğin satırı ayara yaz:

```
python3 araclar/kimlik.py uygula <satır> EFI/OC/config.plist config-kisisel.plist
```

`config-kisisel.plist` dosyasını kendi EFI klasörüne `config.plist` adıyla koy.

- **Bu numaraları kimseyle paylaşma ve GitHub'a yükleme.** Depodaki değerler örnektir.
- Kimlik değişince bazı ayarlar sıfırlanır. `pmset` ayarını yeniden yap ([12. adım](12-temizlik.md)), touchpad tercihlerini kontrol et.
