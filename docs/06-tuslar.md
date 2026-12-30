# 6. Parlaklık ve klavye ışığı tuşları, SIP

- **Ekran parlaklığı tuşları:** `BrightnessKeys` eklendi.
- **Klavye ışığı tuşu:** macOS'ta ASUS'un tuş olaylarını işleyen bir sürücü yok. Gömülü denetleyicinin `_Q0C` ve `_Q0D` olayları `XQ0C` / `XQ0D` olarak yeniden adlandırıldı. `SSDT-KBL`, macOS'ta ışığı doğrudan `SLKB` yöntemiyle değiştiriyor: 0 → 1 → 2 → 3 → 0.
- **SIP:** Kurulumda NVRAM'de kalan `csr-active-config` değeri her açılışta silinip yerine `00000000` yazılıyor, SIP tam açık.

**Kalan sorun:** Uykudan sonra klavye ışığı kapalı geliyordu, sonraki adımda düzeltildi.
