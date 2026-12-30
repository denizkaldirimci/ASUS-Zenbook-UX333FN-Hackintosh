# 18. HDMI: DDC hattı

**Neden:** Ekranın kimliği DDC hattından okunur. macOS bu çıkış için 4 numaralı hattı deniyordu, bu bilgisayarda doğru hat 2.

Doğru değer iki kaynaktan bulundu:

- ASUS BIOS 309'un içindeki video tablosu (VBT): HDMI, DDI C üzerinde ve DDC pin 2. BIOS'ta başka harici ekran çıkışı tanımlı değil. Tabloyu okuyan betikler: [`vbtbul.py`](../araclar/vbtbul.py), [`vbtoku.py`](../araclar/vbtoku.py)
- Linux i915 sürücüsünün aynı yonga seti için hat tablosu (`gmbus_pins_cnp`)

**Değişiklik:** `framebuffer-con2-busid = 02000000`

**Sonuç:** Samsung S24R35x monitörde 1920×1080, 60 Hz görüntü var.

**Not:** Denemelerin uzamasının bir nedeni de bu bilgisayarın HDMI yuvasındaki temassızlıktı. Aynı kablo başka bir bilgisayarda sorunsuzdu. Ayarla uğraşmadan önce kabloyu ve yuvayı Windows'ta dene. Sinyali sesle bildiren betik: [`hdmi-dinle.sh`](../araclar/hdmi-dinle.sh)

HDMI üzerinden ses denenmedi.
