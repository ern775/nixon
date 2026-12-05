DefinitionBlock ("", "SSDT", 2, "CUSTOM", "RTD3FIX", 0x00001000)
{
    External (\_SB.PC00.PEG1, DeviceObj)
    External (\_SB.PC00.PEG1.PXP, PowerResObj)
    External (\_SB.PC00.PEG1.RD3C, IntObj)
    External (\_SB.PC00.PEG1.PEGP, DeviceObj)
    External (\STD3, FieldUnitObj)
    External (\NVDE, FieldUnitObj)
    External (\P1PE, FieldUnitObj)

    Scope (\_SB.PC00.PEG1)
    {
        RD3C = 0x02
        \STD3 = 0x02
        If ((\P1PE != Zero))
        {
            \NVDE = One
        }
    }

    Scope (\_SB.PC00.PEG1.PEGP)
    {
        Method (_PR3, 0, NotSerialized)
        {
            Return (Package (0x01)
            {
                \_SB.PC00.PEG1.PXP
            })
        }
    }
}
