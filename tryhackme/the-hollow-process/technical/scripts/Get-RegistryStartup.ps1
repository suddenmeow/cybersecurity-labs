# Get-RegistryStartup.ps1
# Purpose: Collect registry autostart entries
# Read-only Kansa forensic collection module
$paths = @(
    'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce'
)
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
