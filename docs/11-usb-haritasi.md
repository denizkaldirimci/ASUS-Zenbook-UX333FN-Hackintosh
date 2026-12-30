# 11. USB haritası

`UTBDefault` yerine bu modele özel [`UTBMap-UX333.kext`](../EFI/OC/Kexts/UTBMap-UX333.kext) geldi. Portlar bilgisayarın kendi DSDT'sindeki `_UPC` ve `_PLD` kayıtlarından çıkarıldı.

| Port | Yer | Durum |
|---|---|---|
| HS01 + SS01 | USB-A 3.1 | 5 Gbit/s doğrulandı |
| HS02 | USB-A 2.0 | 480 Mbit/s doğrulandı |
| HS06 + SS03 + SS04 | USB-C | 480 Mbit/s doğrulandı, hızlı hatlar denenmedi |
| HS04 | Kart okuyucu | görünüyor, SD kartla denenmedi |
| HS05 | Kamera | çalışıyor |
| HS10 | Bluetooth | çalışıyor |

SS04, 15 port sınırı yüzünden önceden hiç görünmüyordu. Artık 9 port var ve sınırın altında.

Çalışması için `USBToolBox.kext` de yüklü olmalı.
