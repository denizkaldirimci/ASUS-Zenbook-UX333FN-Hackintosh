# 16. Bildirimler ve Wi-Fi bağlantı kalitesi

**Sorun:** İnternet çalışıyor ama `apsd` (Apple'ın bildirim servisi) hiç bağlanmıyordu. iMessage, FaceTime ve anlık bildirimler bu servise bağlı.

**Neden:** AirportItlwm 2.3.0, macOS 14.4 ve sonrasında bağlantı kalitesini bildirmiyor. Değer hep `-2` kalıyor ve macOS Wi-Fi'ı bu servis için kullanılamaz sayıyor. Sürücü için önerilmiş bir düzeltme var ama henüz yayımlanmış bir sürümde yok: [itlwm #1056](https://github.com/OpenIntelWireless/itlwm/pull/1056)

**Çözüm:** Sürücüye dokunmayan küçük bir yardımcı: [`wifi-lqm`](../wifi-lqm). Wi-Fi bağlıyken kaliteyi 100, kopunca `-2` yapıyor. Olay beklediği için işlemciyi meşgul etmiyor.

```
cd wifi-lqm
zsh derle.sh
sudo zsh kur.sh       # kaldırmak için: sudo zsh kaldir.sh
./wifi-lqm en0 oku    # beklenen: bagli=1 kalite=100
```

**Sonuç:** Değer 100 olduktan 2 saniye sonra `apsd` ilk kez bağlandı. Yeniden başlatmalardan sonra da kendiliğinden çalışıyor. iMessage ve FaceTime ile giriş yapılarak denenmedi.

- Yardımcı macOS içinde durur, EFI'da değil. macOS yeniden kurulursa yeniden kurulmalı.
- itlwm düzeltmeyi yayımlayınca kaldır.
