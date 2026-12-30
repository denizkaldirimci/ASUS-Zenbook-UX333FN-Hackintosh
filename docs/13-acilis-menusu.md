# 13. Görsel açılış menüsü

![Açılış menüsünün önizlemesi](img/menu.jpg)

Yazılı menü yerine OpenCanopy ve sade bir simge takımı kullanıldı.

- `PickerMode = External`, `PickerVariant = UX333\Sade`
- `HideAuxiliary = true`: kurtarma ve araçlar gizli, boşluk tuşuyla görünür
- `UIScale = 2`: 13,3 inç ekranda okunur boyut

Simgeler [`tema/tema.swift`](../tema/tema.swift) ile çiziliyor. Hazır simgeler depoda yok, çünkü Apple logosu ve SF Symbols içeriyorlar. Betik, `off/` klasöründe [OcBinaryData](https://github.com/acidanthera/OcBinaryData) simgelerinin PNG hâlini bekler ve sonucu `png/` klasörüne yazar. PNG'leri `.icns` yapmak için OpenCore paketindeki `icnspack` kullanılabilir. Uğraşmak istemeyen `PickerVariant = Auto` ile OcBinaryData'nın hazır simgelerini kullanabilir.

**Kalan sorun:** Apple logosu önce büyük, sonra küçük geliyordu.
