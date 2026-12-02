# Windows DFIR — Technical Investigation Case Study

**Ilya Reish | December 2, 2026 | TryHackMe — The Hollow Process | 100% completed**

[Portfolio overview](../README.md)

This is a public, spoiler-free technical companion to the portfolio overview. The authorized simulated investigation was completed with AI-assisted guidance. Room-specific answers, indicators, target configuration, solution screenshots and exact artifact-to-answer sequences are intentionally omitted while the room remains active.

## 1. Acquisition and integrity

I used a dedicated analysis workstation, Kansa, WinRM and PowerShell to collect endpoint data, keeping initial outputs separate from subsequent custom collections. Fourteen of 15 initial jobs completed. One required dependency was unavailable; the failure was documented rather than repairing the target or treating it as proof of adversary interference.

I hashed 16 original files using SHA-256 before detailed analysis and verified all 16 at the end. No mismatches were observed. This demonstrates content stability between the two checks, not pre-acquisition authenticity. Later custom outputs were not covered by the original manifest. Live collection can change endpoint state and is not equivalent to a write-blocked acquisition.

## 2. Analytical hypotheses and findings

| Investigative question | Method and outcome | Limitation |
|---|---|---|
| Was privileged membership unexpected? | Reviewed account context and group membership; identified a discrepancy warranting investigation. | Group membership alone does not establish account creation or use. |
| Was the executable identity consistent with its name? | Compared process names, executable paths and command-line behavior; tested the resulting identity hypothesis independently. | Names and signatures alone do not establish legitimacy. |
| Was process ancestry consistent with the suspected launch mechanism? | Correlated parent and child identifiers in the collected inventory. | Missing parents and possible PID reuse limit attribution without timestamps and event logs. |
| Could network artifacts be associated with endpoint activity? | Compared structured process and socket records and evaluated DNS anomalies in context. | Listener presence is not proof of reachability or C2; DNS cache alone does not identify the originating process. |
| Were configuration artifacts consistent with recurring execution? | Examined collected configuration evidence and correlated suspicious references across independent sources. | A configured action does not prove it executed successfully. |
| Could historical application artifacts corroborate earlier findings? | Evaluated application references alongside other forensic evidence. | Registry key timestamps and execution counters require careful interpretation. |

These are generalized analytical conclusions rather than a room solution. No persistence was deliberately activated and no suspicious file was launched for validation.

## 3. Adaptive forensic development

The initial executable metadata method returned incomplete version fields, despite returning a signature and file fingerprint. I treated the missing fields as a collection limitation, not evidence of deliberate alteration. A second collector tested the identity hypothesis using SHA-256 comparison against reference files. The matching hash provided strong evidence of on-disk identity with a reference file; it did not establish process-memory integrity or an externally trusted baseline.

A third read-only collector extended the framework's configuration coverage. All three lab collectors completed remotely. The examples below are parameterized reconstructions, not verified exports; they have not been independently runtime-tested on Windows and may need an adapter for Kansa.

### Get-SuspiciousBinary.ps1

[Source file](../scripts/Get-SuspiciousBinary.ps1)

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

[Source file](../scripts/Get-BinaryComparison.ps1)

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

[Source file](../scripts/Get-RegistryStartup.ps1)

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

## 4. Correlation and confidence

I performed a final search across the initial and custom collections to correlate repeated references. Multiple artifact references corroborate observations but do not automatically represent separate execution events. I used MITRE ATT&CK as a classification framework, distinguishing confirmed observations from potential techniques rather than claiming an entire attack chain.

The original evidence files were not exported; detailed screenshots were retained locally. No initial access, attacker attribution, successful command-and-control, exfiltration, complete incident timeline or process hollowing was established. No memory acquisition or live remediation was performed.

## 5. Production response considerations

For a comparable real incident, I would coordinate authorized endpoint containment, acquire volatile memory and relevant logs, examine privileged account changes, validate system binaries against trusted sources, correlate network telemetry, remove unauthorized configurations under change control, and rebuild the endpoint when its integrity cannot be established. I would also preserve chain-of-custody documentation and hunt for related activity across other systems.

![Room completion](../screenshots/completion.png)

## References

- [Kansa](https://github.com/davehull/Kansa)
- [MITRE ATT&CK](https://attack.mitre.org/)
- [TryHackMe Acceptable Use Policy](https://tryhackme.com/legal/acceptable-use-policy)
