// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// GECICI DENEME (SSDT-KBL2'nin yerine gecer): klavye isigi + NVIDIA'yi elle kapatma.
// Isik tusu 3 -> 0 gecisinde NVIDIA'yi bir kez kapatir; her basista ve uyanista durumu cekirdek kaydina yazar.
// Acilista hicbir sey kapatilmaz. Yeniden adlandirmalar KBL2 ile ayni: _Q0C, _Q0D, EC0W.
DefinitionBlock ("", "SSDT", 2, "ACDT", "KBLTEST", 0x00000000)
{
    External (_SB_.KBLV, FieldUnitObj)
    External (_SB_.PCI0, DeviceObj)
    External (_SB_.PCI0.DVID, FieldUnitObj)
    External (_SB_.PCI0.L23E, FieldUnitObj)
    External (_SB_.PCI0.LASX, FieldUnitObj)
    External (_SB_.PCI0.LNKS, FieldUnitObj)
    External (_SB_.PCI0.SGPI, MethodObj)    // 4 Arguments
    External (_SB_.PCI0.RP05.D0ST, FieldUnitObj)
    External (_SB_.PCI0.RP05.PC05._STA, IntObj)
    External (_SB_.PCI0.RP05.PEGP._OFF, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPCB.EC0_, DeviceObj)
    External (_SB_.PCI0.LPCB.EC0_.SLKB, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XC0W, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XQ0C, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XQ0D, MethodObj)    // 0 Arguments
    External (HRA0, FieldUnitObj)
    External (HRE0, FieldUnitObj)
    External (HRG0, FieldUnitObj)
    External (PWA0, FieldUnitObj)
    External (PWE0, FieldUnitObj)
    External (PWG0, FieldUnitObj)
    External (SGGP, FieldUnitObj)

    Scope (\_SB.PCI0.LPCB.EC0)
    {
        Name (KBSV, Zero)  // son secilen isik kademesi
        Name (DGDN, Zero)  // bu uyanmadan beri kapatma denendi mi

        // Bitler: 0 guc hatti, 4 reset hatti, 8 baglanti etkin, 12-15 LNKS, 16 L23E, 20 PC05, 24-25 RP05 D durumu, 28 SGGP, 32-47 kart kimligi
        Method (DGLG, 1, Serialized)
        {
            Local0 = \_SB.PCI0.SGPI (SGGP, PWE0, PWG0, PWA0)
            Local0 |= (\_SB.PCI0.SGPI (SGGP, HRE0, HRG0, HRA0) << 0x04)
            Local0 |= (\_SB.PCI0.LASX << 0x08)
            Local0 |= (\_SB.PCI0.LNKS << 0x0C)
            Local0 |= (\_SB.PCI0.L23E << 0x10)
            Local0 |= (\_SB.PCI0.RP05.PC05._STA << 0x14)
            Local0 |= (\_SB.PCI0.RP05.D0ST << 0x18)
            Local0 |= ((SGGP & 0x0F) << 0x1C)
            Local0 |= (\_SB.PCI0.DVID << 0x20)
            Concatenate (Arg0, Local0, Local1)
            Debug = Local1
        }

        Method (_Q0C, 0, NotSerialized)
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

        Method (_Q0D, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Local0 = ((\_SB.KBLV + One) & 0x03)
                KBSV = Local0
                SLKB ((Local0 | 0x80))
                If (((Local0 == Zero) && (DGDN == Zero)))
                {
                    DGDN = One
                    DGLG ("DGPU kapatmadan once ")
                    \_SB.PCI0.RP05.PEGP._OFF ()
                    DGLG ("DGPU kapattiktan sonra ")
                }
                Else
                {
                    DGLG ("DGPU durum ")
                }
            }
            Else
            {
                XQ0D ()
            }
        }

        Method (EC0W, 1, NotSerialized)
        {
            XC0W (Arg0)
            If (_OSI ("Darwin"))
            {
                If ((KBSV != Zero))
                {
                    SLKB ((KBSV | 0x80))
                }

                DGDN = Zero
                DGLG ("DGPU uyaninca ")
            }
        }
    }
}
