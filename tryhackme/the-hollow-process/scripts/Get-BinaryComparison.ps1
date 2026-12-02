# Get-BinaryComparison.ps1
# Purpose: Identify a renamed Windows executable through SHA256 hash comparison.
param(
    [Parameter(Mandatory)][string]$SuspiciousPath,
    [Parameter(Mandatory)][string[]]$ReferencePaths
)
$suspiciousHash = (Get-FileHash -LiteralPath $SuspiciousPath -Algorithm SHA256 -ErrorAction Stop).Hash
$paths = @($SuspiciousPath) + $ReferencePaths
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
