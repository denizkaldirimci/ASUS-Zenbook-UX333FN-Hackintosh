# 17. HDMI: çıkış türü

**Sorun:** HDMI takılınca görüntü gelmiyor, arayüz takılıyordu.

**Bulgu:** macOS, üçüncü çıkışı (`con2`) DisplayPort sanıyor ve bu yüzden ekranla konuşamıyordu.

**Değişiklik:** `framebuffer-con2-enable = 01000000`, `framebuffer-con2-type = 00080000` (HDMI)

**Sonuç:** Tür düzeldi ama ekranın kimlik bilgisi (EDID) hâlâ okunamıyordu. Devamı [18. adımda](18-hdmi-ddc-hatti.md).
