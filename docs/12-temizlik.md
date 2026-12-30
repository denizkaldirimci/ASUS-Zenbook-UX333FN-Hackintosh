# 12. Temizlik ve uyku ayarı

Sorun ararken eklenen her şey kaldırıldı:

- `boot-args`: yalnızca `-wegnoegpu -vi2c-force-polling` kaldı. Açılışta yazılar yerine Apple logosu geliyor.
- OpenCore dosya kaydı ve `AppleDebug` kapatıldı.

macOS'ta bir kez çalıştırılan ayar (derin uyku kapalı, normal uyku açık):

```
sudo pmset -a hibernatemode 0 standby 0
```

Geri almak için: `sudo pmset -a hibernatemode 3 standby 1`

> SMBIOS kimliği değişince bu ayar sıfırlanır. [19. adımdan](19-mac-kimligi.md) sonra yeniden çalıştır.
