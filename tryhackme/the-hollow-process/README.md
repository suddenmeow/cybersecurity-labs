# Windows DFIR: Remote Endpoint Triage and Evidence Correlation

**Ilya Reish | December 2, 2026 | TryHackMe — The Hollow Process | 100% completed**

[Portfolio HTML report](portfolio-report.html) · [Full technical case study](technical/README.md) · [Technical HTML report](technical/technical-report.html)

## Overview

I investigated a simulated Windows endpoint using Kansa, WinRM and PowerShell. The goal was to collect and preserve forensic artifacts, correlate suspicious activity across independent sources, and extend the collection framework when built-in capabilities were insufficient. The exercise was completed in an authorized training environment with AI-assisted guidance. This public edition omits active-room solutions and room-specific indicators.

| Metric | Result |
|---|---:|
| Initial collection jobs completed | 14/15 |
| Custom collectors exercised | 3 |
| Original evidence files verified | 16/16 |
| Hash mismatches | 0 |

![Room completion](screenshots/completion.png)

*Figure 01. Room completion.*

## Investigation and findings

**Acquisition and integrity.** I established authorized remote connectivity, reviewed the configured Kansa modules, acquired endpoint artifacts and created an initial SHA-256 manifest. One collector failed because a required dependency was unavailable; I documented the gap rather than modifying the target.

**Evidence correlation.** I used structured PowerShell CSV analysis to correlate account, process, network, historical application and system configuration records. I assessed process ancestry, compared identifiers across artifacts and distinguished observed execution from configured behavior. No individual process name, signature or port was treated as proof of maliciousness.

**Adaptive binary analysis.** When executable version metadata was unavailable, I developed a SHA-256 comparison collector to test the binary-identity hypothesis against reference files. The method demonstrated how cryptographic comparison can resolve an identification gap that metadata and signature checks alone cannot. On-disk identity does not establish process-memory integrity or the safety of a signed utility.

**Final verification.** All 16 original files matched their initial SHA-256 hashes. This establishes content stability during analysis, not authenticity before acquisition. Later custom outputs were outside the original manifest.

## Custom forensic collectors

The three generalized, read-only examples below are reconstructed from the lab collectors. The lab versions executed successfully; these parameterized versions have not been runtime-tested on Windows or independently verified against original files. They are standalone examples; Kansa integration may require an adapter. Use only on authorized systems.

### Get-SuspiciousBinary.ps1

[Source file](scripts/Get-SuspiciousBinary.ps1)

```powershell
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
```

### Get-BinaryComparison.ps1

[Source file](scripts/Get-BinaryComparison.ps1)

```powershell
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
```

### Get-RegistryStartup.ps1

[Source file](scripts/Get-RegistryStartup.ps1)

```powershell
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
```

## Limitations and professional application

The raw forensic CSVs and original manifest were not exported; retained screenshots support the private case notes. Initial access, attribution, successful command-and-control, exfiltration and a complete incident timeline were not established. No memory acquisition, destructive testing or live remediation was performed.

In a production case, I would preserve volatile data and event logs, validate reference binaries against trusted sources, maintain chain-of-custody records, and coordinate containment and recovery. This case demonstrates remote endpoint triage, PowerShell development, hypothesis testing, cross-artifact threat hunting, evidence integrity and defensible DFIR reporting.

## References

[TryHackMe](https://tryhackme.com/) · [Kansa](https://github.com/davehull/Kansa) · [MITRE ATT&CK](https://attack.mitre.org/) · [TryHackMe Acceptable Use Policy](https://tryhackme.com/legal/acceptable-use-policy)