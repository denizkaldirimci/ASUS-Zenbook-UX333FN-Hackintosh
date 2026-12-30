# 3. AirportItlwm'e geçiş

`itlwm` kapatıldı, `AirportItlwm` açıldı. Böylece macOS'un kendi Wi-Fi menüsü çalışıyor, HeliPort'a gerek kalmıyor.

İki paket birlikte eklendi, çekirdek sürümüne göre biri yüklenir:

| Paket | macOS | MinKernel – MaxKernel |
|---|---|---|
| `AirportItlwm_14.0` | 14.0 – 14.3 | 23.0.0 – 23.3.99 |
| `AirportItlwm_14.4` | 14.4 ve üstü | 23.4.0 – 23.99.99 |

**Sonuç:** Bu, sonraki bütün adımların üzerine kurulduğu ilk çalışan sistem. Eksikleri: uykudan hemen uyanma, ses, parlaklık ve klavye ışığı tuşları, kamera, HDMI, yüksek pil tüketimi.

Bu paketler yalnızca Sonoma içindir. **macOS 15 ve üstüne yükseltme.**
