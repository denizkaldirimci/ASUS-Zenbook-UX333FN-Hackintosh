# 7. Kamera ve uykudan sonra klavye ışığı

## Kamera

**Sorun:** 13d3:56cb kimlikli kamera sistemde görünüyor ama görüntü vermiyordu.

**Neden:** Kamera UVC 1.5 kullanıyor ve ayar okumalarına (`VS_PROBE` / `VS_COMMIT`) 48 bayt döndürüyor. macOS en fazla 34 bayt istediği için aktarım "overrun" hatasıyla düşüyor.

**Çözüm:** [`UVCProbeLengthFix`](../kext/UVCProbeLengthFix) sürücüsü yazıldı. Yalnızca bu kameranın bu isteklerini 48 bayta çıkarır, macOS'a istediği kadarını verir.

Güvenlik önlemleri:

- Yalnızca Sonoma'da (Darwin 23) çalışır.
- Değiştireceği işlevleri önce karşılaştırır. Beklediğini bulamazsa hiçbir şeyi değiştirmez.
- Yalnızca kameranın aygıt nesnesini etkiler.
- `-uvclenoff` açılış parametresiyle kapatılabilir.

Derlemek için [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) gerekir: `kext/UVCProbeLengthFix/derle.sh <MacKernelSDK yolu>`

## Klavye ışığı

`SSDT-KBL2`, son seçilen kademeyi hatırlıyor ve uyanışta geri yüklüyor. Bunun için `_WAK` içinden çağrılan `EC0W` yöntemi `XC0W` olarak yeniden adlandırıldı.

**Sonuç:** Kamera uykudan sonra da çalışıyor, klavye ışığı kaldığı kademede geliyor.
