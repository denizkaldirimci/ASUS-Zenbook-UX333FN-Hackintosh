# 21. Windows'tan sonra susan hoparlör

**Sorun:** Windows'tan **Yeniden başlat** ile macOS'e geçince dahili hoparlörden ses gelmiyordu. Bilgisayar tamamen kapatılıp açılınca düzeliyordu.

**Neden:** Yeniden başlatma ses çipini sıfırlamıyor, Windows'un yazdığı ayarlar çipte kalıyor. Sessiz ve sesli durumdaki ayarlar karşılaştırıldı, farklı olanlar müzik çalarken tek tek denendi:

| Ayar | Windows'tan kalan | Tam kapatınca | Windows değeri verilince |
|---|---|---|---|
| COEF `0x66` | `0x1899` | `0x1881` | ses hemen kesildi |
| COEF `0x49` | `0x0349` | `0x0049` | ses kesilmedi |
| COEFEX `0x57` / `0x03` | `0x0da3` | `0x80a0` | ses kesilmedi |

`0x66` yeniden `0x1881` yapılınca ses geri geldi.

**Çözüm:** [`applealc-ux333.py`](../yamalar/applealc-ux333.py) artık `COEF 0x66 = 0x1881` komutunu da açılışa ve uyanışa ekliyor.

**Sonuç:** Windows'tan yeniden başlatınca hoparlör çalışıyor. Aynı açılışta `0x49` ve `0x57` hâlâ Windows'un değerlerini taşıyordu, `0x66` ise doğruydu.

## Aynı incelemeyi yapmak

AppleALC'nin [`alc-verb`](https://github.com/acidanthera/AppleALC) aracı, `alcverbs=1` açılış parametresiyle ses çipini okuyup yazabilir. Bir COEF okumak için önce numarası, sonra okuma komutu gönderilir:

```
alc-verb 0x20 0x500 0x66
alc-verb 0x20 0xc00 0
```

`alcverbs=1` açıkken her program ses çipine komut gönderebilir. İnceleme bitince kaldır.
