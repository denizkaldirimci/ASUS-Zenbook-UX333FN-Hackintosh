# 8. NVIDIA MX150: ölçüm ve elle kapatma denemesi

**Sorun:** macOS, MX150'yi kullanamıyor ama kart açık kalıp pil harcıyor.

Kalıcı bir değişiklikten önce geçici bir yama denendi. `SSDT-KBLT`, klavye ışığı tuşu 3'ten 0'a geçerken kartı bir kez kapatıyor ve kartın durumunu çekirdek kaydına yazıyor (`acpi_level=0x2`). Açılışta hiçbir şeyi değiştirmiyor.

**Ölçüm** (boşta, ekran yarı parlaklıkta, klavye ışığı kapalı, şarj aleti takılı değil, her ölçüm 10 dakika):

| Durum | Ortalama | Ortanca | Dosya |
|---|---|---|---|
| Kart açık | 7,84 W | 7,91 W | [csv](../olcumler/01-kart-acik.csv) |
| Kart açık, uykudan sonra | 7,43 W | 7,42 W | [csv](../olcumler/02-kart-acik-uykudan-sonra.csv) |
| Kart elle kapatıldı | 4,44 W | 4,42 W | [csv](../olcumler/03-kart-elle-kapali.csv) |

Ortalamalar ilk 8 örnek (2 dakika) atlanarak hesaplandı. Ölçüm betiği: [`pil-olc.sh`](../araclar/pil-olc.sh)

**Öğrenilen:** Kartı kapatmak yaklaşık 3 W kazandırıyor, ama ürün yazılımı her uyanışta kartı yeniden açıyor.
