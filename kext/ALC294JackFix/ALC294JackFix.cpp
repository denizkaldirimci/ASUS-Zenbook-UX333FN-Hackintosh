// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// Lilu eklentisi: AppleHDA'nin pin yazma islevine tek bir kontrol ekler (bkz. core.inc).
#include <Headers/plugin_start.hpp>
#include <Headers/kern_api.hpp>
#include <Headers/kern_util.hpp>
#include "core.inc"

static const char *kPath[] { "/System/Library/Extensions/AppleHDA.kext/Contents/MacOS/AppleHDA" };
static KernelPatcher::KextInfo gKext { "com.apple.driver.AppleHDA", kPath, 1, {true}, {}, KernelPatcher::KextInfo::Unloaded };

static void onKext(void *, KernelPatcher &patcher, size_t index, mach_vm_address_t address, size_t size) {
    if (index != gKext.loadIndex) return;
    gNodeID = reinterpret_cast<NodeID>(patcher.solveSymbol(index, "__ZN12AppleHDANode6nodeIDEv", address, size));
    if (!gNodeID) {
        SYSLOG("jackfix", "nodeID bulunamadi, degisiklik yapilmadi");
        patcher.clearError();
        return;
    }
    KernelPatcher::RouteRequest request("__ZN12AppleHDANode7runVerbEttPj", hookRunVerb, gRunVerb);
    if (!patcher.routeMultiple(index, &request, 1, address, size)) {
        SYSLOG("jackfix", "runVerb yonlendirilemedi, degisiklik yapilmadi");
        patcher.clearError();
    }
}

static void pluginStart() {
    auto error = lilu.onKextLoad(&gKext, 1, onKext, nullptr);
    if (error != LiluAPI::Error::NoError) SYSLOG("jackfix", "kayit basarisiz %d", error);
}

static const char *bootargOff[] { "-jackfixoff" };
static const char *bootargDebug[] { "-jackfixdbg" };
static const char *bootargBeta[] { "-jackfixbeta" };

PluginConfiguration ADDPR(config) {
    xStringify(PRODUCT_NAME), parseModuleVersion(xStringify(MODULE_VERSION)), LiluAPI::AllowNormal,
    bootargOff, 1, bootargDebug, 1, bootargBeta, 1,
    KernelVersion::Sonoma, KernelVersion::Sonoma,   // yalnizca Sonoma'da dogrulandi
    pluginStart
};
