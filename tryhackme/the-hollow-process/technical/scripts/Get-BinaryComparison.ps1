# Get-BinaryComparison.ps1
# Purpose: Identify a renamed Windows executable through SHA256 hash comparison.
$suspiciousPath = 'C:\Windows\Temp\svchost32.exe'
$suspiciousHash = (Get-FileHash -LiteralPath $suspiciousPath -Algorithm SHA256).Hash
$paths = @(
    $suspiciousPath,
    'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe',
    'C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe',
    'C:\Windows\System32\svchost.exe',
    'C:\Windows\SysWOW64\svchost.exe'
)
foreach ($path in $paths) {
    if (Test-Path -LiteralPath $path) {
        $file = Get-Item -LiteralPath $path
        $hash = Get-FileHash -LiteralPath $path -Algorithm SHA256
        [PSCustomObject]@{
            FileName = $file.Name
            FullPath = $file.FullName
            FileSize = $file.Length
            SHA256 = $hash.Hash
            MatchesSuspect = ($hash.Hash -eq $suspiciousHash)
        }
    }
}
