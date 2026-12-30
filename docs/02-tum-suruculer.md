# 2. Sürücülerin tamamı, Wi-Fi için itlwm

İlk açılış başarılı olunca kapalı duran sürücüler açıldı: `SMCProcessor`, `SMCBatteryManager`, `AppleALC`, `NVMeFix`, `VoodooI2C` + `VoodooI2CHID`, `IntelBluetoothFirmware` + `IntelBTPatcher` + `BlueToolFixup`.

Wi-Fi için önce `itlwm` kullanıldı. Çalışır, ama macOS onu kablolu ağ gibi görür ve ağ seçmek için ayrıca HeliPort uygulaması gerekir.

`SecureBootModel`, `Default` yerine `Disabled` yapıldı.
