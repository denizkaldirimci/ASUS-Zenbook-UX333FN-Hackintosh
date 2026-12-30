// RehabMan (OS-X-Clover-Laptop-Config) ve Dortania SSDT-GPRW yamalarindan uyarlandi | SPDX-License-Identifier: GPL-2.0-only
// ASUS UX333FN: macOS'ta 0x6D GPE'sini paylasan aygitlarin (XHC, XDCI, HDAS, CNVW, GLAN)
// aninda uyandirmasini engeller. DSDT'de GPRW -> XPRW yeniden adlandirmasi gerektirir.
// macOS disinda orijinal davranis aynen korunur.
DefinitionBlock ("", "SSDT", 2, "ACDT", "GPRW", 0x00000000)
{
    External (XPRW, MethodObj)    // 2 Arguments

    Method (GPRW, 2, NotSerialized)
    {
        If (_OSI ("Darwin"))
        {
            If ((0x6D == Arg0))
            {
                Return (Package (0x02)
                {
                    0x6D, 
                    Zero
                })
            }
        }

        Return (XPRW (Arg0, Arg1))
    }
}
