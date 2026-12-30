# 14. Apple logosunun boyutu

**Sorun:** `UIScale = 2` hem menüyü hem Apple logosunu büyütüyor. macOS ekranı devralınca logo küçülüyor.

**Çözüm:** `UIScale` 1'e alındı, menü için ayrı bir değişken (`UXScale = 2`) tanımlandı. OpenCanopy'nin bunu okuması için sürücüde tek harf değiştirildi:

```
python3 yamalar/opencanopy-uiscale.py OpenCanopy.efi OpenCanopy-UX333.efi
```

- `UIScale` işaretçi hızını da etkilediği için `PointerSpeedMul = 2` yapıldı.
- OpenCore'un dosya kaydı tamamen kapatıldı. Menü öncesindeki yaklaşık 14 saniyelik bekleme kayboldu.

> OpenCore güncellendiğinde yama, yeni sürümün `OpenCanopy.efi` dosyasına yeniden uygulanmalı.
