# Kaynaklar ve teşekkürler

Aşağıdaki projelerin dosyaları bu depoda **yer almaz**. Resmî sayfalarından, belirtilen sürümde indirilir. Her projenin hakları kendi geliştiricilerine aittir.

## Kullanılan bileşenler

| Bileşen | Sürüm | Geliştirici | Lisans |
|---|---|---|---|
| [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8): OpenCore, OpenRuntime, OpenHfsPlus, OpenCanopy, ResetNvramEntry, OpenShell | 1.0.8 RELEASE | Acidanthera | BSD 3-Clause |
| `SSDT-PLUG`, `SSDT-EC-USBX`, `SSDT-AWAC-DISABLE` (OpenCore paketinde `Docs/AcpiSamples/Binaries`) | 1.0.8 | Acidanthera | BSD 3-Clause (paketin lisansı) |
| `SSDT-PNLF` (aynı klasörde) | 1.0.8 | RehabMan, Acidanthera | GPL 2.0 |
| [Lilu](https://github.com/acidanthera/Lilu/releases/tag/1.7.2) | 1.7.2 | Acidanthera | BSD 3-Clause |
| [VirtualSMC](https://github.com/acidanthera/VirtualSMC/releases/tag/1.3.8), SMCProcessor, SMCBatteryManager | 1.3.8 | Acidanthera | BSD 3-Clause |
| [WhateverGreen](https://github.com/acidanthera/WhateverGreen/releases/tag/1.7.1) | 1.7.1 | Acidanthera | BSD 3-Clause |
| [AppleALC](https://github.com/acidanthera/AppleALC/releases/tag/1.9.8) (düzen verisi yamalı: [10](docs/10-hoparlor.md), [21](docs/21-windows-sonrasi-ses.md), [22](docs/22-kulaklik.md)) | 1.9.8 | Acidanthera | BSD 3-Clause |
| [BrightnessKeys](https://github.com/acidanthera/BrightnessKeys/releases/tag/1.0.3) | 1.0.3 | Acidanthera | BSD 3-Clause |
| [CpuTscSync](https://github.com/acidanthera/CpuTscSync/releases/tag/1.1.2) | 1.1.2 | lvs1974, Acidanthera | BSD 3-Clause |
| [NVMeFix](https://github.com/acidanthera/NVMeFix/releases/tag/1.1.3) | 1.1.3 | Acidanthera | BSD 3-Clause ve ekleri ([metin](https://github.com/acidanthera/NVMeFix/blob/master/LICENSE.txt)) |
| [VoodooPS2](https://github.com/acidanthera/VoodooPS2/releases/tag/2.3.7) | 2.3.7 | Acidanthera ve katkıda bulunanlar | APSL 2.0 ([metin](https://github.com/acidanthera/VoodooPS2/blob/master/LICENSE.md)) |
| [BlueToolFixup](https://github.com/acidanthera/BrcmPatchRAM/releases/tag/2.7.2) (BrcmPatchRAM paketinde) | 2.7.2 | Acidanthera | GPL 2.0 |
| [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C/releases/tag/v2.9.1), VoodooI2CHID | 2.9.1 | VoodooI2C ekibi | GPL 3.0 |
| [AirportItlwm](https://github.com/OpenIntelWireless/itlwm/releases/tag/v2.3.0) (Sonoma14.4 paketi) | 2.3.0 | OpenIntelWireless | GPL 2.0 |
| [IntelBluetoothFirmware](https://github.com/OpenIntelWireless/IntelBluetoothFirmware/releases/tag/v2.4.0), IntelBTPatcher | 2.4.0 | OpenIntelWireless | GPL 3.0 |
| [USBToolBox kext](https://github.com/USBToolBox/kext/releases/tag/1.2.0) | 1.2.0 | Dhinak G ve USBToolBox ekibi | depoda lisans belirtilmemiş |
| [OcBinaryData](https://github.com/acidanthera/OcBinaryData) (menü yazı tipi ve simgeleri) | – | Acidanthera | depoda lisans belirtilmemiş |

## Bu depoda uyarlanmış olarak bulunanlar

- **`config.plist`**, OpenCorePkg'nin örnek ayar dosyasından türetildi. BSD 3-Clause, lisans metni: [lisanslar/OpenCorePkg.txt](lisanslar/OpenCorePkg.txt)
- **`SSDT-GPRW`**, Dortania'nın [OpenCore Post-Install](https://dortania.github.io/OpenCore-Post-Install/usb/misc/instant-wake.html) kılavuzundaki `SSDT-GPRW` yamasından uyarlandı. Bu modelde kullanılmayan `0x0D` bölümü çıkarıldı. Yöntemin aslı RehabMan'in [OS-X-Clover-Laptop-Config](https://github.com/RehabMan/OS-X-Clover-Laptop-Config) çalışmasıdır. GPL 2.0, lisans metni: [lisanslar/GPL-2.0.txt](lisanslar/GPL-2.0.txt)
- **`ALC294JackFix.kext`**, Lilu'nun eklenti başlangıç dosyası (`plugin_start.cpp`) ile derlendi. BSD 3-Clause, vit9696 ve Acidanthera, lisans metni: [lisanslar/Lilu.txt](lisanslar/Lilu.txt)

## Yararlanılan kılavuz ve çalışmalar

- [OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide/), [Getting Started With ACPI](https://dortania.github.io/Getting-Started-With-ACPI/) ve [OpenCore Post-Install](https://dortania.github.io/OpenCore-Post-Install/usb/misc/instant-wake.html), Dortania: kurulum ve `GPRW` uyku yöntemi
- [OS-X-Clover-Laptop-Config](https://github.com/RehabMan/OS-X-Clover-Laptop-Config), RehabMan: dizüstü ACPI yamalarının temeli
- [Linux çekirdeği](https://github.com/torvalds/linux): ALC294 hoparlör değerleri (`ALC294_FIXUP_ASUS_SPK`) ve HDMI hat tablosu (`gmbus_pins_cnp`)
- [AppleALC](https://github.com/acidanthera/AppleALC): kulaklık çıkışını açan `0x19` pin değeri (15 ve 24 numaralı ALC294 düzenleri)
- [itlwm #1056](https://github.com/OpenIntelWireless/itlwm/pull/1056), DexterSLamb: Wi-Fi kalitesi ile bildirim servisi arasındaki ilişkinin bulunması
- [xnu](https://github.com/apple-oss-distributions/xnu), Apple: `wifi-lqm` yardımcısının kullandığı ağ arabirimi tanımları
- [Hackintosh-Asus-Zenbook-UX433FA](https://github.com/ardacakir/Hackintosh-Asus-Zenbook-UX433FA), ardacakir: kardeş modelin HDMI ayarları

## Araçlar

- [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK), Acidanthera (APSL 2.0): kamera ve kulaklık sürücülerini derlemek için
- [Lilu](https://github.com/acidanthera/Lilu) DEBUG paketi, Acidanthera (BSD 3-Clause): kulaklık sürücüsünü derlemek için
- [ACPICA](https://github.com/acpica/acpica) (`iasl`, `acpiexec`): ACPI yamalarını derlemek ve sınamak için
- OpenCorePkg içindeki `ocvalidate`, `macserial`, `icnspack`
- AppleALC içindeki `alc-verb`

Bir atıf eksik ya da yanlışsa lütfen Issues bölümünden bildir, düzeltilir.
