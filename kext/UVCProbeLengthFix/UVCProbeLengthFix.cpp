// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
#include <libkern/version.h>
#include <pexpert/pexpert.h>
#include <IOKit/IOLib.h>
#include <IOKit/IOBufferMemoryDescriptor.h>
#include <IOKit/usb/IOUSBHostDevice.h>
#include "core.inc"

// IOUSBHostFamily'nin gercek islevleri: tablo konumlari bunlarla karsilastirilmadan hicbir sey degistirilmez.
extern "C" IOReturn realAsync(IOUSBHostDevice *, IOService *, StandardUSB::DeviceRequest &, IOMemoryDescriptor *, IOUSBHostCompletion *, uint32_t)
    __asm__("__ZN15IOUSBHostDevice13deviceRequestEP9IOServiceRN11StandardUSB13DeviceRequestEP18IOMemoryDescriptorP19IOUSBHostCompletionj");
extern "C" IOReturn realSync(IOUSBHostDevice *, IOService *, StandardUSB::DeviceRequest &, IOMemoryDescriptor *, uint32_t &, uint32_t)
    __asm__("__ZN15IOUSBHostDevice13deviceRequestEP9IOServiceRN11StandardUSB13DeviceRequestEP18IOMemoryDescriptorRjj");

enum { kHeader = 2, kSlotAsync = 0xb30 / 8, kSlotSync = 0xb40 / 8, kEntries = 0xd08 / 8 };
static void *gTable[kEntries];   // serbest birakilmaz: baska bir is parcacigi hala okuyor olabilir

class UVCProbeLengthFix : public IOService {
    OSDeclareDefaultStructors(UVCProbeLengthFix)
    IOUSBHostDevice *device;
    void **original;
public:
    bool start(IOService *provider) override;
    void stop(IOService *provider) override;
};
OSDefineMetaClassAndStructors(UVCProbeLengthFix, IOService)

bool UVCProbeLengthFix::start(IOService *provider) {
    uint32_t off = 0;
    if (PE_parse_boot_argn("-uvclenoff", &off, sizeof(off))) return false;
    if (version_major != 23) return false;                       // yalnizca Sonoma'da dogrulandi
    device = OSDynamicCast(IOUSBHostDevice, provider);
    if (!device || strcmp(device->getMetaClass()->getClassName(), "IOUSBHostDevice") != 0) return false;
    void **vt = *reinterpret_cast<void ***>(device);
    if (vt[kSlotAsync] != reinterpret_cast<void *>(realAsync) || vt[kSlotSync] != reinterpret_cast<void *>(realSync)) {
        IOLog("UVCProbeLengthFix: beklenen islevler bulunamadi, degisiklik yapilmadi\n");
        return false;
    }
    if (!IOService::start(provider)) return false;
    gOrigAsync = realAsync;
    gOrigSync = realSync;
    memcpy(gTable, vt - kHeader, sizeof(gTable));
    gTable[kHeader + kSlotAsync] = reinterpret_cast<void *>(hookAsync);
    gTable[kHeader + kSlotSync] = reinterpret_cast<void *>(hookSync);
    original = vt;
    __atomic_store_n(reinterpret_cast<void ***>(device), &gTable[kHeader], __ATOMIC_SEQ_CST);   // yalnizca bu nesne
    setProperty("ProbeLengthFix", "active");
    IOLog("UVCProbeLengthFix: etkin\n");
    return true;
}

void UVCProbeLengthFix::stop(IOService *provider) {
    if (device && original) {
        void **mine = &gTable[kHeader];
        __atomic_compare_exchange_n(reinterpret_cast<void ***>(device), &mine, original, false, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
        original = nullptr;
    }
    IOService::stop(provider);
}
