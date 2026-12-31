# 22. Kulaklık çıkışı

**Sorun:** 3,5 mm kablo takılınca dahili hoparlör susuyor, ama kulaklıktan ses gelmiyordu. macOS kabloyu görüyor ve çıkışı değiştiriyordu.

**Neden:** Bu modelde ses çipi, jaktaki mikrofon ayağı (`0x19` pini) açık değilse kulaklığa ses vermiyor. Pinin değeri müzik çalarken denendi:

| `0x19` değeri | Anlamı | Harici hoparlör |
|---|---|---|
| `0x02` | macOS'in açılışta bıraktığı değer | sessiz |
| `0x04` | voltaj (VREF %80) açık, giriş kapalı | sessiz |
| `0x24` | voltaj ve giriş açık | çalışıyor |

`0x24` komutunu AppleALC'nin açılış ayarına eklemek yetmedi. macOS'in ses sürücüsü (AppleHDA) kendi kurulumu sırasında pini yeniden `0x02` yapıyor. Komut yalnızca uykudan uyanınca kalıcı oluyordu.

**Çözüm:** [`ALC294JackFix`](../kext/ALC294JackFix) sürücüsü yazıldı. Bir Lilu eklentisidir ve AppleHDA'nın çipe komut gönderdiği tek işlevi izler. AppleHDA `0x19` pinini ayarlarken girişi ve voltajı açık bırakır, diğer bütün komutları olduğu gibi geçirir.

Güvenlik önlemleri:

- Yalnızca Sonoma'da (Darwin 23) çalışır.
- Aradığı işlevi bulamazsa hiçbir şeyi değiştirmez.
- Pinin numarasıyla birlikte tanımını da (`0x04811030`) karşılaştırır, böylece başka bir ses çipine dokunmaz.
- `-jackfixoff` açılış parametresiyle kapatılabilir.

[`applealc-ux333.py`](../yamalar/applealc-ux333.py) aynı komutu açılışa ve uyanışa da ekliyor.

`config.plist` içinde `ALC294JackFix.kext`, `Lilu.kext` satırından sonra gelmelidir.

**Derlemek için** [MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) ve Lilu'nun [DEBUG paketi](https://github.com/acidanthera/Lilu/releases/tag/1.7.2) gerekir:

```
kext/ALC294JackFix/derle.sh <MacKernelSDK yolu> <Lilu.kext yolu>
```

**Sonuç:** Kulaklık çıkışı açılıştan, uykudan, Windows'tan yeniden başlattıktan ve kabloyu söküp taktıktan sonra çalışıyor. Kablo çıkınca ses dahili hoparlöre dönüyor. Kulaklık mikrofonu denenmedi.
