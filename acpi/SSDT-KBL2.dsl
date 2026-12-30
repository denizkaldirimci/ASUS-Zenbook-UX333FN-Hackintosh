// Copyright 2026 Deniz Kaldırımcı | SPDX-License-Identifier: Apache-2.0
// ASUS UX333FN: klavye isigi tusu + uykudan sonra onceki kademeye donus (SSDT-KBL'nin yerine gecer).
// Gereken yeniden adlandirmalar: _Q0C -> XQ0C, _Q0D -> XQ0D, EC0W (tanim) -> XC0W.
DefinitionBlock ("", "SSDT", 2, "ACDT", "KBLIGHT2", 0x00000000)
{
    External (_SB_.KBLV, FieldUnitObj)
    External (_SB_.PCI0.LPCB.EC0_, DeviceObj)
    External (_SB_.PCI0.LPCB.EC0_.SLKB, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XC0W, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XQ0C, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPCB.EC0_.XQ0D, MethodObj)    // 0 Arguments

    Scope (\_SB.PCI0.LPCB.EC0)
    {
        Name (KBSV, Zero)  // macOS'ta son secilen kademe

        Method (_Q0C, 0, NotSerialized)  // isigi azalt (0'da durur)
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

        Method (_Q0D, 0, NotSerialized)  // isigi degistir: 0 -> 1 -> 2 -> 3 -> 0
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
            }
        }
    }
}
