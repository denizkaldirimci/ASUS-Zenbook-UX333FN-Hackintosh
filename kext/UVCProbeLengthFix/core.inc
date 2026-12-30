// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// UVC 1.5 kamera (13d3:56cb) PROBE/COMMIT okumalarina her zaman 48 bayt dondurur; macOS en fazla 34 ister
// ve USB "overrun" hatasi alir. Burada istek 48 bayta cikarilir, istenen kadari cagirana kopyalanir.
static const uint16_t kFullLength = 48;

typedef IOReturn (*AsyncFn)(IOUSBHostDevice *, IOService *, StandardUSB::DeviceRequest &, IOMemoryDescriptor *, IOUSBHostCompletion *, uint32_t);
typedef IOReturn (*SyncFn)(IOUSBHostDevice *, IOService *, StandardUSB::DeviceRequest &, IOMemoryDescriptor *, uint32_t &, uint32_t);
static AsyncFn gOrigAsync;
static SyncFn gOrigSync;

static bool needsFix(const StandardUSB::DeviceRequest &r, IOMemoryDescriptor *md) {
    if (!md || r.bmRequestType != 0xA1) return false;                       // sinif istegi, arayuz, okuma
    if (r.bRequest != 0x81 && r.bRequest != 0x82 && r.bRequest != 0x83 && r.bRequest != 0x87) return false; // GET_CUR/MIN/MAX/DEF
    if (r.wValue != 0x0100 && r.wValue != 0x0200) return false;             // VS_PROBE / VS_COMMIT
    if (r.wIndex != 1 && r.wIndex != 3) return false;                       // bu kameranin VideoStreaming arayuzleri
    return r.wLength >= 26 && r.wLength < kFullLength && md->getLength() >= r.wLength;
}

static IOBufferMemoryDescriptor *makeBuffer() {
    IOBufferMemoryDescriptor *b = IOBufferMemoryDescriptor::inTaskWithOptions(kernel_task, kIODirectionIn, kFullLength, 64);
    if (b) bzero(b->getBytesNoCopy(), kFullLength);
    return b;
}

static IOReturn copyBack(IOBufferMemoryDescriptor *b, IOMemoryDescriptor *md, uint32_t got, uint16_t want, uint32_t &done) {
    uint32_t n = got < want ? got : want;
    done = 0;
    if (n && md->writeBytes(0, b->getBytesNoCopy(), n) != n) return kIOReturnDMAError;
    done = n;
    return kIOReturnSuccess;
}

static IOReturn hookSync(IOUSBHostDevice *self, IOService *client, StandardUSB::DeviceRequest &req, IOMemoryDescriptor *md, uint32_t &done, uint32_t timeout) {
    if (!needsFix(req, md)) return gOrigSync(self, client, req, md, done, timeout);
    IOBufferMemoryDescriptor *b = makeBuffer();
    if (!b) return kIOReturnNoMemory;
    IOReturn ret = md->prepare();
    if (ret == kIOReturnSuccess) {
        StandardUSB::DeviceRequest full = req;
        full.wLength = kFullLength;
        uint32_t got = 0;
        done = 0;
        ret = gOrigSync(self, client, full, b, got, timeout);
        if (ret == kIOReturnSuccess) ret = copyBack(b, md, got, req.wLength, done);
        md->complete();
    }
    b->release();
    return ret;
}

struct AsyncContext {
    IOBufferMemoryDescriptor *buffer;
    IOMemoryDescriptor *target;
    IOUSBHostCompletion original;
    uint16_t want;
};

static void asyncDone(void *owner, void *, IOReturn status, uint32_t got) {
    AsyncContext *c = static_cast<AsyncContext *>(owner);
    IOUSBHostCompletion original = c->original;
    uint32_t done = 0;
    if (status == kIOReturnSuccess) status = copyBack(c->buffer, c->target, got, c->want, done);
    c->target->complete();
    c->target->release();
    c->buffer->release();
    IOFree(c, sizeof(*c));
    original.action(original.owner, original.parameter, status, done);
}

static IOReturn hookAsync(IOUSBHostDevice *self, IOService *client, StandardUSB::DeviceRequest &req, IOMemoryDescriptor *md, IOUSBHostCompletion *completion, uint32_t timeout) {
    if (!completion || !completion->action || !needsFix(req, md)) return gOrigAsync(self, client, req, md, completion, timeout);
    AsyncContext *c = static_cast<AsyncContext *>(IOMalloc(sizeof(AsyncContext)));
    if (!c) return kIOReturnNoMemory;
    c->buffer = makeBuffer();
    if (!c->buffer) { IOFree(c, sizeof(*c)); return kIOReturnNoMemory; }
    c->target = md;
    c->original = *completion;
    c->want = req.wLength;
    IOReturn ret = md->prepare();
    if (ret != kIOReturnSuccess) { c->buffer->release(); IOFree(c, sizeof(*c)); return ret; }
    md->retain();
    StandardUSB::DeviceRequest full = req;
    full.wLength = kFullLength;
    IOUSBHostCompletion mine;
    mine.owner = c; mine.action = asyncDone; mine.parameter = nullptr;
    ret = gOrigAsync(self, client, full, c->buffer, &mine, timeout);
    if (ret != kIOReturnSuccess) {      // istek siraya girmedi, asyncDone cagrilmayacak
        md->complete(); md->release();
        c->buffer->release(); IOFree(c, sizeof(*c));
    }
    return ret;
}
