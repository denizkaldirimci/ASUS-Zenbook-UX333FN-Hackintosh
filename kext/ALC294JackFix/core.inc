// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// ZenBook UX333FN'de 3,5 mm cikis, 0x19 pini "giris acik + VREF %80" (0x24) degilse ses vermiyor.
// AppleHDA bu pini acilista kapatiyor (0x02). Burada yalnizca bu pine yapilan yazma duzeltilir, digerleri aynen gecer.
typedef IOReturn (*RunVerb)(void *node, UInt16 verb, UInt16 param, UInt32 *result);
typedef UInt16 (*NodeID)(void *node);
static RunVerb gRunVerb;
static NodeID gNodeID;

enum : UInt32 { kGetConfigDefault = 0xF1C, kSetPinControl = 0x707, kMicPin = 0x19, kMicPinConfig = 0x04811030, kVrefMask = 0x07, kInVref80 = 0x24 };

static IOReturn hookRunVerb(void *node, UInt16 verb, UInt16 param, UInt32 *result) {
    if (verb == kSetPinControl && node && gNodeID(node) == kMicPin) {
        UInt32 config = 0;   // baska bir ses cipinin 0x19'u olmasin diye pin tanimi da karsilastirilir
        if (gRunVerb(node, kGetConfigDefault, 0, &config) == kIOReturnSuccess && config == kMicPinConfig)
            param = static_cast<UInt16>((param & ~kVrefMask) | kInVref80);
    }
    return gRunVerb(node, verb, param, result);
}
