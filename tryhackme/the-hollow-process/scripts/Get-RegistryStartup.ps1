# Get-RegistryStartup.ps1
# Purpose: Collect registry autostart entries
# Read-only Kansa forensic collection module
param([Parameter(Mandatory)][string[]]$Paths)
foreach ($path in $paths) {
    if (Test-Path -LiteralPath $path) {
        $key = Get-Item -LiteralPath $path
        foreach ($name in $key.GetValueNames()) {
            [PSCustomObject]@{
                ComputerName = $env:COMPUTERNAME
                RegistryPath = $path
                ValueName = $name
                ValueType = $key.GetValueKind($name).ToString()
                ValueData = ($key.GetValue($name) -join '; ')
            }
        }
    }
}
