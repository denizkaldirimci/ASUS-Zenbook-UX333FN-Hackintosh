// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// ASUS ZenBook UX333FN: yalnizca macOS'ta etkili ek islevler (SSDT-KBL2'nin yerine gecer)
//   1) Klavye isigi: acilista tam parlak, tusla kademe degistirme, uykudan sonra ayni kademeye donus
//   2) NVIDIA MX150'yi acilista ve her uyanista kapatma (olcum: 7,6 W -> 4,4 W)
//
// Gereken yeniden adlandirmalar (config.plist > ACPI > Patch), hepsi tanimlar icin:
//   DSDT           : _Q0C -> XQ0C, _Q0D -> XQ0D, EC0W -> XC0W
//   SSDT "SgRpSsdt": HGON -> XGON  (OemTableId zorunlu: ayni baytlar "OptTabl" tablosunda bir cagrida da geciyor)
//
// Neden HGON etkisiz: macOS, _WAK biter bitmez (updateWakeDevices) ve portu ilk kez calistirirken PC05._ON'u
// cagirir. Bu HGON ile karti geri acar; HGON'da LNKS < 7 iken sonsuz bekleme dongusu de var.
DefinitionBlock ("", "SSDT", 2, "ACDT", "UX333FN", 0x00000000)
{
    External (_SB_.KBLV, FieldUnitObj)
    External (_SB_.PCI0, DeviceObj)
    External (_SB_.PCI0.CCHK, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.DVID, FieldUnitObj)
    External (_SB_.PCI0.L23E, FieldUnitObj)
    External (_SB_.PCI0.LASX, FieldUnitObj)
    External (_SB_.PCI0.LNKS, FieldUnitObj)
    External (_SB_.PCI0.SGPI, MethodObj)    // 4 Arguments
    External (_SB_.PCI0.SGPO, MethodObj)    // 4 Arguments
    External (_SB_.PCI0.XGON, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.RP05.D0ST, FieldUnitObj)
    External (_SB_.PCI0.RP05.PC05._STA, IntObj)
    External (_SB_.PCI0.LPCB.EC0_, DeviceObj)
    External (_SB_.PCI0.LPCB.EC0_.SLKB, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPCB.EC0_.WEBC, MethodObj)    // 3 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XC0W, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XQ0C, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XQ0D, MethodObj)    // 0 Arguments
    External (DLHR, FieldUnitObj)
    External (HRA0, FieldUnitObj)
    External (HRE0, FieldUnitObj)
    External (HRG0, FieldUnitObj)
    External (PWA0, FieldUnitObj)
    External (PWE0, FieldUnitObj)
    External (PWG0, FieldUnitObj)
    External (SGGP, FieldUnitObj)

    Scope (\_SB.PCI0)
    {
        // Karti acan yontem: macOS'ta hicbir sey yapmaz, diger sistemlerde ureticininkini calistirir
        Method (HGON, 0, Serialized)
        {
            If (_OSI ("Darwin"))
            {
                Return (Zero)
            }

            Return (XGON ())
        }

        // Arg0 milisaniye mesgul bekleme (Sleep degil: _WAK icinde tek islemci calisirken de guvenli)
        Method (DGWT, 1, Serialized)
        {
            Local0 = (Arg0 * 0x0A)
            While ((Local0 > Zero))
            {
                Stall (0x64)
                Local0--
            }
        }

        // Ureticinin HGOF yontemindeki adimlar; EC bildirimi DGEC icinde
        Method (DGOF, 0, Serialized)
        {
            If ((SGGP != One))
            {
                Return (Zero)
            }

            If ((CCHK (Zero) == Zero))
            {
                Return (Zero)       // zaten kapali
            }

            L23E = One              // baglantiyi duzgunce kapat
            DGWT (0x10)
            Local0 = Zero
            While ((L23E && (Local0 < 0x05)))
            {
                DGWT (0x10)
                Local0++
            }

            SGPO (HRE0, HRG0, HRA0, One)    // reset'te tut
            Local1 = DLHR
            If ((Local1 > 0xC8))
            {
                Local1 = 0xC8
            }

            DGWT (Local1)
            SGPO (PWE0, PWG0, PWA0, Zero)   // elektrigi kes
            Return (One)
        }

        // Durumu cekirdek kaydina yazar; yalnizca acpi_level=0x2 varken gorunur.
        // Bitler: 0 guc, 4 reset, 8 baglanti, 12-15 LNKS, 16 L23E, 20 PC05, 24-25 RP05 D durumu, 28 SGGP, 32-47 kart kimligi
        Method (DGLG, 1, Serialized)
        {
            If ((SGGP != One))
            {
                Return (Zero)
            }

            Local0 = SGPI (SGGP, PWE0, PWG0, PWA0)
            Local0 |= (SGPI (SGGP, HRE0, HRG0, HRA0) << 0x04)
            Local0 |= (LASX << 0x08)
            Local0 |= (LNKS << 0x0C)
            Local0 |= (L23E << 0x10)
            Local0 |= (\_SB.PCI0.RP05.PC05._STA << 0x14)
            Local0 |= (\_SB.PCI0.RP05.D0ST << 0x18)
            Local0 |= ((SGGP & 0x0F) << 0x1C)
            Local0 |= (DVID << 0x20)
            Concatenate (Arg0, Local0, Local1)
            Debug = Local1
            Return (One)
        }
    }

    // Acilis: _INI, macOS PCI aygitlarini taramadan once calisir
    Scope (\_SB)
    {
        Device (DGPO)
        {
            Name (_HID, "DGPU1000")  // _HID: Hardware ID
            Method (_STA, 0, NotSerialized)  // _STA: Status
            {
                If (_OSI ("Darwin"))
                {
                    Return (0x0F)
                }

                Return (Zero)
            }

            Method (_INI, 0, NotSerialized)  // _INI: Initialize
            {
                If (_OSI ("Darwin"))
                {
                    \_SB.PCI0.DGLG ("DGPU acilista once ")
                    \_SB.PCI0.LPCB.EC0.DGEC ()
                    \_SB.PCI0.DGLG ("DGPU acilista sonra ")
                    \_SB.PCI0.LPCB.EC0.KBSV = 0x03
                    \_SB.PCI0.LPCB.EC0.SLKB (0x83)  // klavye isigi her acilista tam parlak (kullanicinin tercihi)
                }
            }
        }
    }

    Scope (\_SB.PCI0.LPCB.EC0)
    {
        Name (KBSV, Zero)  // son secilen isik kademesi

        // Kart aciksa kapatir ve EC'ye "kart kapali" bildirir (ureticinin HGOF'undaki son adim).
        // Bu modelde EC'ye 0x381/0x382 portlarindan erisilir; EC surucusu gerekmez, acilista da calisir.
        Method (DGEC, 0, Serialized)
        {
            If ((SGGP != One))
            {
                Return (Zero)
            }

            \_SB.PCI0.DGOF ()
            If ((\_SB.PCI0.SGPI (SGGP, PWE0, PWG0, PWA0) == Zero))
            {
                WEBC (0x08, Zero, Zero)
            }

            Return (One)
        }

        Method (_Q0C, 0, NotSerialized)  // _Qxx: EC Query, isigi azalt (0'da durur)
        {
            If (_OSI ("Darwin"))
            {
                Local0 = (\_SB.KBLV & 0x03)
                If ((Local0 > Zero))
                {
                    Local0--
                }

                KBSV = Local0
                SLKB ((Local0 | 0x80))
            }
            Else
            {
                XQ0C ()
            }
        }

        Method (_Q0D, 0, NotSerialized)  // _Qxx: EC Query, isigi degistir: 0 -> 1 -> 2 -> 3 -> 0
        {
            If (_OSI ("Darwin"))
            {
                Local0 = ((\_SB.KBLV + One) & 0x03)
                KBSV = Local0
                SLKB ((Local0 | 0x80))
            }
            Else
            {
                XQ0D ()
            }
        }

        Method (EC0W, 1, NotSerialized)  // _WAK icinden cagrilir
        {
            XC0W (Arg0)
            If (_OSI ("Darwin"))
            {
                If ((KBSV != Zero))
                {
                    SLKB ((KBSV | 0x80))
                }

                DGEC ()     // urun yazilimi uyanista karti yeniden acar
                \_SB.PCI0.DGLG ("DGPU uyaninca ")
            }
        }
    }
}
