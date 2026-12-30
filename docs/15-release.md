# 15. RELEASE sürümü ve sade EFI

Menüden önce görünen yazılar DEBUG sürümünden geliyordu ve ayarla kapatılamıyordu. Bütün OpenCore dosyaları 1.0.8 RELEASE ile değiştirildi, kullanılmayan sürücüler (`itlwm` dahil) ve eski ACPI yamaları çıkarıldı.

**Sonuç:** Açılış tamamen görsel. EFI klasörü yaklaşık 72 MB'tan 55 MB'a indi.

## USB bellek hakkında öğrenilenler

- macOS kapanırken FAT bölümü her zaman düzgün ayrılmıyor. Yeniden başlatmadan önce belleği `diskutil unmount` ile ayır.
- Kopyaladıktan hemen sonra yapılan karşılaştırma önbellekten okuyabilir. Önce ayır, yeniden bağla, sonra karşılaştır.
- Açılış belleği arızalanabilir. İkinci bir yedek bulundur.
