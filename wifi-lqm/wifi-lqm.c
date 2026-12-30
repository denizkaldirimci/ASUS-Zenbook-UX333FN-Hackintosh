// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// wifi-lqm: AirportItlwm 2.3.0, macOS 14.4+ uzerinde Wi-Fi "baglanti kalitesi" degerini bildirmiyor
// (LinkQuality hep -2 = kapali). Bu yuzden apsd (iMessage/FaceTime/bildirimler) Wi-Fi'yi kullanilamaz sayiyor.
// Bu program Wi-Fi bagliyken degeri 100, baglanti kopunca -2 yapar. Olay bekler, islemciyi mesgul etmez.
// Kullanim: wifi-lqm en0 oku | wifi-lqm en0 yaz <-2..100> | wifi-lqm en0 izle
#include <SystemConfiguration/SystemConfiguration.h>
#include <errno.h>
#include <net/if.h>
#include <net/if_media.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <unistd.h>

// xnu-10063.141.1 bsd/sys/sockio.h (ozel tanimlar)
#define LQM_OKU _IOWR('i', 138, struct ifreq)
#define LQM_YAZ _IOWR('i', 214, struct ifreq)
#define KAPALI (-2)
#define IYI 100

static const char *ad;
static int s = -1;
static CFRunLoopTimerRef yineleme;

static void hazirla(struct ifreq *r) { memset(r, 0, sizeof *r); strlcpy(r->ifr_name, ad, sizeof r->ifr_name); }
static int oku(int *v) {
    struct ifreq r; hazirla(&r);
    if (ioctl(s, LQM_OKU, &r) < 0) return -1;
    memcpy(v, &r.ifr_ifru, sizeof *v); return 0;
}
static int yaz(int v) {
    struct ifreq r; hazirla(&r);
    memcpy(&r.ifr_ifru, &v, sizeof v);
    return ioctl(s, LQM_YAZ, &r);
}
static int bagli(void) {
    struct ifmediareq m; memset(&m, 0, sizeof m); strlcpy(m.ifm_name, ad, sizeof m.ifm_name);
    if (ioctl(s, SIOCGIFMEDIA, &m) < 0) return 0;
    return (m.ifm_status & IFM_AVALID) && (m.ifm_status & IFM_ACTIVE);
}
static void uygula(void) {
    int v, hedef = bagli() ? IYI : KAPALI;
    if (oku(&v) < 0 || v == hedef) return;
    if (yaz(hedef) < 0) fprintf(stderr, "wifi-lqm: %s yazilamadi: %s\n", ad, strerror(errno));
}
// Olaylar pes pese gelir; yarim saniye sonra tek sefer uygula (surucuyle karsilikli yazmayi da sinirlar)
static void zaman(CFRunLoopTimerRef t, void *i) { uygula(); }
static void olay(SCDynamicStoreRef st, CFArrayRef k, void *i) {
    CFRunLoopTimerSetNextFireDate(yineleme, CFAbsoluteTimeGetCurrent() + 0.5);
}
int main(int c, char **a) {
    if (c < 3) { fprintf(stderr, "kullanim: wifi-lqm en0 oku | yaz <deger> | izle\n"); return 2; }
    ad = a[1];
    if ((s = socket(AF_INET, SOCK_DGRAM, 0)) < 0) { perror("socket"); return 1; }
    if (!strcmp(a[2], "oku")) {
        int v; if (oku(&v) < 0) { perror("oku"); return 1; }
        printf("%s bagli=%d kalite=%d\n", ad, bagli(), v); return 0;
    }
    if (!strcmp(a[2], "yaz") && c > 3) {
        if (yaz(atoi(a[3])) < 0) { perror("yaz"); return 1; }
        return 0;
    }
    if (strcmp(a[2], "izle")) return 2;
    if (geteuid()) { fprintf(stderr, "wifi-lqm: yonetici yetkisi gerekli\n"); return 1; }
    SCDynamicStoreRef st = SCDynamicStoreCreate(NULL, CFSTR("wifi-lqm"), olay, NULL);
    CFStringRef k[2] = {
        CFStringCreateWithFormat(NULL, NULL, CFSTR("State:/Network/Interface/%s/Link"), ad),
        CFStringCreateWithFormat(NULL, NULL, CFSTR("State:/Network/Interface/%s/LinkQuality"), ad)};
    CFArrayRef l = CFArrayCreate(NULL, (const void **)k, 2, &kCFTypeArrayCallBacks);
    if (!st || !SCDynamicStoreSetNotificationKeys(st, l, NULL)) { fprintf(stderr, "wifi-lqm: olay kaydi olmadi\n"); return 1; }
    yineleme = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent() + 0.5, 1e10, 0, 0, zaman, NULL);
    CFRunLoopAddTimer(CFRunLoopGetCurrent(), yineleme, kCFRunLoopDefaultMode);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), SCDynamicStoreCreateRunLoopSource(NULL, st, 0), kCFRunLoopDefaultMode);
    CFRunLoopRun();
    return 1;
}
