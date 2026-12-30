# 1. İlk açılış: en az sürücüyle

**Amaç:** macOS Sonoma'yı USB bellekten kurup açmak. Sorun çıkarsa nedeni kolay bulunsun diye önce yalnızca zorunlu sürücüler açıldı.

- OpenCore 1.0.8 (DEBUG), SMBIOS `MacBookPro15,2`
- ACPI: `SSDT-PLUG`, `SSDT-EC-USBX`, `SSDT-AWAC-DISABLE`, `SSDT-PNLF` (hepsi OpenCore paketindeki örnekler)
- UHD 620: `AAPL,ig-platform-id = 00009B3E`, `device-id = 9B3E0000`, ayrıca `framebuffer-stolenmem` ve `framebuffer-fbmem` yamaları
- `-wegnoegpu`: macOS'un desteklemediği NVIDIA MX150 yok sayılır
- `AppleXcpmCfgLock` açık, yani BIOS'ta CFG Lock'u değiştirmek gerekmedi

Ses, Wi-Fi, Bluetooth, pil göstergesi ve I2C touchpad sürücüleri `config.plist` içinde duruyor ama kapalı.

> Depodaki `config.plist` seri numarası yerine örnek değerler taşır. Kendi değerlerini üretmek için [19. adıma](19-mac-kimligi.md) bak.
