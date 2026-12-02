# Get-SuspiciousBinary.ps1
# Purpose: Collect suspicious executable metadata
# Read-only Kansa forensic collection module
param([Parameter(Mandatory)][string]$Path)
if (Test-Path -LiteralPath $path) {
    $file = Get-Item -LiteralPath $path
    $version = $file.VersionInfo
    $signature = Get-AuthenticodeSignature -FilePath $path
    $hash = Get-FileHash -LiteralPath $path -Algorithm SHA256
    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        FileName = $file.Name
        FullPath = $file.FullName
        FileSize = $file.Length
        CreationTimeUtc = $file.CreationTimeUtc
        LastWriteTimeUtc = $file.LastWriteTimeUtc
        OriginalFilename = $version.OriginalFilename
        InternalName = $version.InternalName
        FileDescription = $version.FileDescription
        ProductName = $version.ProductName
        CompanyName = $version.CompanyName
        FileVersion = $version.FileVersion
        SHA256 = $hash.Hash
        SignatureStatus = $signature.Status
        Signer = $signature.SignerCertificate.Subject
    }
} else { Write-Error "Executable not found: $path" }
