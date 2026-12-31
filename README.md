# ASUS ZenBook UX333FN Hackintosh

ASUS ZenBook UX333FN için macOS Sonoma + Windows kurulumu. OpenCore ayarları, bu modele özel yamalar ve kurulumun her adımının açıklaması burada.

*English: OpenCore setup for the ASUS ZenBook UX333FN (i7-8565U, UHD 620, MX150) running macOS Sonoma 14.8 alongside Windows. It contains model-specific ACPI patches, a USB port map, a camera fix, speaker and headphone jack fixes, and an Apple push service fix for Intel Wi-Fi. Documentation is in Turkish; third-party drivers are linked, not included.*

![Açılış menüsünün önizlemesi](docs/img/menu.jpg)

## Donanım

| | |
|---|---|
| İşlemci | Intel Core i7-8565U |
| Ekran kartı | Intel UHD 620, NVIDIA MX150 (macOS'ta kapalı) |
| Bellek / disk | 8 GB / Kingston SNV2S500G NVMe |
| Ekran | 1920×1080 |
| Ses | Realtek ALC294 |
| Wi-Fi / Bluetooth | Intel (Bluetooth 8087:0aaa) |
| Kamera | 13d3:56cb |
| BIOS | 309 |
| macOS | Sonoma 14.8.10 |
| OpenCore | 1.0.8 RELEASE, SMBIOS `MacBookPro15,2` |

## Durum

| Özellik | Durum |
|---|---|
| UHD 620 hızlandırma (Metal 3, H.264/HEVC) | ✅ |
| Uyku ve uyanma | ✅ |
| Hoparlör, mikrofon, kulaklık çıkışı | ✅ |
| Wi-Fi, Bluetooth | ✅ |
| Kamera | ✅ |
| Touchpad, klavye, parlaklık ve klavye ışığı tuşları | ✅ |
| Pil göstergesi | ✅ |
| USB-A 3.1, USB-A 2.0, USB-C (480 Mbit/s) | ✅ |
| HDMI görüntü | ✅ 1080p 60 Hz |
| Windows ile çift açılış | ✅ |
| Apple bildirim servisi bağlantısı | ✅ [`wifi-lqm`](wifi-lqm) ile |
| iMessage, FaceTime | denenmedi |
| Kulaklık mikrofonu, SD kart, USB-C hızlı hat, HDMI ses | denenmedi |
| NVIDIA MX150 | ❌ macOS desteklemiyor, pil için kapatılıyor |
| AirDrop, Sidecar | ❌ Intel Wi-Fi sürücüsü desteklemiyor |
| Gizli Wi-Fi ağları | ❌ Intel Wi-Fi sürücüsü desteklemiyor |
| DRM'li yayınlar (Apple TV, Safari'de Netflix) | ❌ yalnızca Intel grafikle çalışmıyor |
| macOS 15 ve üstü | ❌ bu Wi-Fi sürücüsüyle yükseltme |

Boştaki pil tüketimi NVIDIA kartı kapatılınca 7,4 – 7,8 W'tan 4,2 W'a indi. Ölçümler: [`olcumler/`](olcumler)

## Adım adım

| # | Adım | # | Adım |
|---|---|---|---|
| 1 | [İlk açılış](docs/01-ilk-acilis.md) | 12 | [Temizlik](docs/12-temizlik.md) |
| 2 | [Tüm sürücüler](docs/02-tum-suruculer.md) | 13 | [Açılış menüsü](docs/13-acilis-menusu.md) |
| 3 | [AirportItlwm](docs/03-airportitlwm.md) | 14 | [Logo boyutu](docs/14-logo-boyutu.md) |
| 4 | [Uyku](docs/04-uyku.md) | 15 | [RELEASE sürümü](docs/15-release.md) |
| 5 | [Ses düzeni, Bluetooth](docs/05-ses-duzeni-bluetooth.md) | 16 | [Wi-Fi kalitesi, bildirimler](docs/16-wifi-kalite.md) |
| 6 | [Tuşlar, SIP](docs/06-tuslar.md) | 17 | [HDMI: çıkış türü](docs/17-hdmi-cikis-turu.md) |
| 7 | [Kamera](docs/07-kamera.md) | 18 | [HDMI: DDC hattı](docs/18-hdmi-ddc-hatti.md) |
| 8 | [NVIDIA: ölçüm ve deneme](docs/08-nvidia-deneme.md) | 19 | [Mac kimliği](docs/19-mac-kimligi.md) |
| 9 | [NVIDIA: kalıcı kapatma](docs/09-nvidia-kalici.md) | 20 | [İç diske taşıma](docs/20-ic-diske-tasima.md) |
| 10 | [Hoparlör](docs/10-hoparlor.md) | 21 | [Windows'tan sonra ses](docs/21-windows-sonrasi-ses.md) |
| 11 | [USB haritası](docs/11-usb-haritasi.md) | 22 | [Kulaklık çıkışı](docs/22-kulaklik.md) |

`EFI/OC/config.plist` dosyasının geçmişi, her adımda hangi ayarın değiştiğini gösterir.

## Kullanım

Bu depo tek başına çalışan bir EFI değildir. Başkalarının sürücüleri burada yok, resmî sayfalarından indirilir.

1. [KAYNAKLAR.md](KAYNAKLAR.md) içindeki bileşenleri belirtilen sürümde indir ve `EFI` klasörüne yerleştir.
2. İki yamayı uygula: [`applealc-ux333.py`](yamalar/applealc-ux333.py) ve [`opencanopy-uiscale.py`](yamalar/opencanopy-uiscale.py).
3. [Kendi Mac kimliğini üret](docs/19-mac-kimligi.md). Depodaki değerler örnektir, onlarla kullanma.
4. Ayarı OpenCore paketindeki `ocvalidate` ile denetle.
5. Önce USB bellekten dene. Çalıştığından emin olunca [iç diske taşı](docs/20-ic-diske-tasima.md).
6. macOS açılınca [`wifi-lqm`](docs/16-wifi-kalite.md) ve [`pmset`](docs/12-temizlik.md) adımlarını uygula.

## Klasörler

| Klasör | İçerik |
|---|---|
| `EFI/OC` | `config.plist`, bu modele özel ACPI yamaları, USB haritası, kamera ve kulaklık sürücüleri |
| `acpi` | ACPI yamalarının kaynakları |
| `kext` | Kamera (`UVCProbeLengthFix`) ve kulaklık (`ALC294JackFix`) sürücülerinin kaynağı |
| `wifi-lqm` | Wi-Fi kalite yardımcısı |
| `yamalar` | AppleALC ve OpenCanopy yamaları |
| `tema` | Menü simgelerini çizen betik |
| `araclar` | Kimlik üretme, iç diske taşıma, ölçüm ve inceleme betikleri |
| `olcumler` | Pil ölçümleri |
| `docs` | Her adımın açıklaması |

## Uyarılar

- Yalnızca UX333FN üzerinde denendi. ACPI yamaları ve USB haritası başka modelde sorun çıkarabilir.
- Başlamadan önce verilerini ve EFI bölümünü yedekle. Sorumluluk kullanana aittir.
- Seri numarası, Windows lisans anahtarı veya ACPI dökümü paylaşma. `MSDM` tablosu Windows anahtarını içerir.
- Depoda macOS, Apple'a ait dosya veya ASUS BIOS dosyası yoktur. Apple, macOS'un yalnızca Apple bilgisayarlarda kullanılmasına izin verir.
- Bu proje Apple, ASUS, Intel, NVIDIA veya Microsoft ile bağlantılı değildir.

## Teşekkürler ve lisans

Bu kurulum Acidanthera, Dortania, OpenIntelWireless, VoodooI2C, USBToolBox ve daha birçok geliştiricinin çalışmaları sayesinde mümkün oldu. Tam liste, lisanslar ve bağlantılar: [KAYNAKLAR.md](KAYNAKLAR.md)

**Copyright 2026 Deniz Kaldırımcı.** Bu proje [Apache License 2.0](LICENSE) ile paylaşılıyor. Kullanabilir, değiştirebilir ve paylaşabilirsin. Projeyi veya değiştirilmiş hâlini paylaşırsan:

- telif satırlarını, [LICENSE](LICENSE) metnini ve [NOTICE](NOTICE) dosyasındaki atıfı koru,
- değiştirdiğin dosyalarda değişiklik yaptığını belirt.

Örnek atıf: *ASUS ZenBook UX333FN Hackintosh, Deniz Kaldırımcı, https://github.com/denizkaldirimci/ASUS-ZenBook-UX333FN-Hackintosh, Apache 2.0*

İki dosya bu lisansın dışında: OpenCore'un örnek ayarından türetilen `config.plist` ([BSD 3-Clause](lisanslar/OpenCorePkg.txt)) ve RehabMan ile Dortania'nın çalışmasından uyarlanan `SSDT-GPRW` ([GPL 2.0](lisanslar/GPL-2.0.txt)). Ayrıntılar: [KAYNAKLAR.md](KAYNAKLAR.md)
