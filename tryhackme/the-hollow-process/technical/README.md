# Windows DFIR Case Study: Investigating Multi-Mechanism Persistence Using Kansa and PowerShell

**Ilya Reish | December 2, 2026 | TryHackMe — The Hollow Process | 100% completed**

[Technical HTML report](technical-report.html) · [Portfolio overview](../README.md)

*Detailed technical case study — contains room-specific findings and evidence. Authorized simulated incident, conducted with AI-assisted guidance. Readers should review TryHackMe's content-sharing rules.*

## Executive summary

I performed remote Windows forensic acquisition, offline artifact analysis and custom collector development. The investigation identified an unexpected administrator, six SYSTEM-level suspicious processes, a TCP listener, a suspicious DNS entry and five persistence configurations across four categories. A custom SHA-256 comparison resolved the binary identity after metadata collection returned incomplete results. All 16 original files passed final integrity verification.

| Metric | Result |
|---|---:|
| Questions completed | 10/10 |
| Initial jobs completed | 14/15 |
| Process / DNS / task records | 102 / 40 / 278 |
| WMI consumers / UserAssist / service recovery records | 4 / 30 / 65 |
| Custom collectors / registry values | 3 / 28 |
| IOC-matching CSV lines / files | 16 / 9 |
| Original files integrity-verified | 16/16 |

## 1. Acquisition and preservation

DefenseBox (10.66.109.81) collected artifacts from Windows Server 2019 Datacenter (10.66.164.195; CHANGE-MY-HOSTN). WinRM TrustedHosts was restricted to the target; TCP 5985 connectivity was verified. Kansa acquired account, process, network, DNS, scheduled task, WMI, service and application-history artifacts. Fourteen of 15 jobs completed; Get-WMIRecentApps failed because `root\CCM\SoftwareMeteringAgent` was unavailable. This was documented as a coverage gap, not evidence of interference. The original collection (`Output_20261202055310`) was hashed before analysis; custom outputs were kept separate. Live collection generates endpoint activity and is not equivalent to write-blocked acquisition.

![Winrm connectivity](screenshots/02_winrm_connectivity.png)

*Figure 01. Winrm connectivity.*

![Kansa modules](screenshots/03_kansa_modules.png)

*Figure 02. Kansa modules.*

![Kansa execution](screenshots/04_kansa_execution.png)

*Figure 03. Kansa execution.*

![Kansa error log](screenshots/04a_kansa_error_log.png)

*Figure 04. Kansa error log.*

![Kansa output](screenshots/05_kansa_output.png)

*Figure 05. Kansa output.*

![Evidence hashes](screenshots/06_evidence_hashes.png)

*Figure 06. Evidence hashes.*

## 2. Account and process investigation

**IR-001 — Unexpected administrator.** LocalAdmins listed Administrator, ServiceUser and `svc-monitor`. The latter resembles a monitoring account and had local administrative membership. Creation, use and creator remain unverified; security event logs would be needed to investigate attribution.

![Unauthorized admin](screenshots/07_unauthorized_admin.png)

*Figure 07. Unauthorized admin.*

**IR-002 — Executable masquerading.** Six of 102 process records were `svchost32.exe`, running from `C:\Windows\Temp\` as `NT AUTHORITY\SYSTEM`, referencing `C:\Scripts\Beacon.ps1` with PowerShell-style arguments for hidden-window execution and disabled profile loading. The name and location differ from the legitimate System32 service host. This supported the hypothesis of a renamed PowerShell binary.

| PID | Parent PID |
|---:|---:|
| 1880 | 1528 |
| 5064 | 1948 |
| 3944 | 4716 |
| 1256 | 1592 |
| 2516 | 1136 |
| 4624 | 2684 |

Only parent PID 1528 was found: System32 `svchost.exe` hosting the Schedule service. This supports scheduled execution of PID 1880, but creation-time comparison and task logs are needed to rule out PID reuse and identify a specific task. The other parents may have exited before collection.

![Process inventory](screenshots/08_process_inventory.png)

*Figure 08. Process inventory.*

![Suspicious process](screenshots/08_suspicious_process.png)

*Figure 09. Suspicious process.*

![Process masquerading](screenshots/08a_process_masquerading.png)

*Figure 10. Process masquerading.*

![Parent process analysis](screenshots/08b_parent_process_analysis.png)

*Figure 11. Parent process analysis.*

## 3. Network and DNS correlation

**IR-003 — Listener.** Netstat and ProcsWMI correlation identified PID 1880 listening on TCP 8531 at `0.0.0.0`. The port is commonly associated with WSUS HTTPS, but the owning executable was suspicious. Binding to all IPv4 interfaces does not establish external reachability or successful C2.

![Network listener](screenshots/09_network_listener.png)

*Figure 12. Network listener.*

![Network pid correlation](screenshots/09a_network_pid_correlation.png)

*Figure 13. Network pid correlation.*

**IR-004 — DNS anomaly.** The domain `winupdate-metrics-relay[.]net` resembled Windows Update infrastructure. Its A record pointed to `203.0.113.50`; the corresponding PTR and A records had a remaining TTL of 602,920 seconds. The AAAA query returned status 9501 (no records). TEST-NET-3 (RFC 5737) indicates simulated infrastructure. The responsible process and any actual connection remain unverified.

![Suspicious dns](screenshots/10_suspicious_dns.png)

*Figure 14. Suspicious dns.*

![Dns record details](screenshots/10a_dns_record_details.png)

*Figure 15. Dns record details.*

## 4. Persistence findings

| Finding | Evidence and interpretation |
|---|---|
| IR-005 — Scheduled tasks | Two enabled SYSTEM tasks: `SystemHealthMonitor` (running, startup, Temp executable and Beacon script); `WindowsUpdateHealthCheck` (ready, daily 03:00, `C:\ProgramData\WinUpdate\svchost32.exe`). Corroborates Task Scheduler ancestry, not a proven task-to-PID link. |
| IR-006 — WMI subscription | `SystemHealthEventFilter`, `SystemHealthEventConsumer` and their binding in ROOT\subscription. The WQL filter monitors changes to `Win32_PerfFormattedData_PerfOS_System` every 60 seconds (polling). The consumer contains apparent watchdog logic. It invokes the same process name it checks for, so the relaunch logic may not work as intended. Polling does not guarantee execution. |
| IR-007 — Registry | Custom collection of 28 values identified a modified `Userinit` REG_SZ under `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon`: `C:\Windows\system32\userinit.exe,,C:\Windows\Temp\svchost32.exe`. Shell remained `explorer.exe`. Consistent with attempted logon persistence. |
| IR-008 — Service recovery | `WinDefragSvc` first failure action RUN PROCESS after 5 seconds; reset period 86,400 seconds. Recovery command references the Temp executable and Beacon script. Trigger is qualifying service failure, not necessarily a crash of the suspicious process. |

Five suspicious configurations span four categories. Their presence is verified; successful activation of each mechanism was not tested.

### Scheduled tasks
![Scheduled tasks](screenshots/11_scheduled_tasks.png)

*Figure 16. Scheduled tasks.*

![Scheduled task details](screenshots/12_scheduled_task_details.png)

*Figure 17. Scheduled task details.*

### WMI subscription
![Wmi event consumer](screenshots/13_wmi_event_consumer.png)

*Figure 18. Wmi event consumer.*

![Wmi event filter](screenshots/14a_wmi_event_filter.png)

*Figure 19. Wmi event filter.*

![Wmi subscription binding](screenshots/14b_wmi_subscription_binding.png)

*Figure 20. Wmi subscription binding.*

### Registry
![Registry collector script](screenshots/18_registry_collector_script.png)

*Figure 21. Registry collector script.*

![Registry collector execution](screenshots/19_registry_collector_execution.png)

*Figure 22. Registry collector execution.*

![Winlogon persistence](screenshots/20_winlogon_persistence.png)

*Figure 23. Winlogon persistence.*

### Service recovery
![Service recovery](screenshots/22_service_recovery.png)

*Figure 24. Service recovery.*

## 5. Adaptive binary identification and custom collectors

The first collector returned a valid Microsoft Windows signature, SHA-256 and size of 448,000 bytes; OriginalFilename and other version fields were blank. Missing metadata did not establish deliberate removal. To test the renamed-PowerShell hypothesis independently, I collected hashes for four reference binaries.

| Compared file | Size (bytes) | SHA-256 match |
|---|---:|---|
| Suspicious binary | 448,000 | Baseline |
| System32 PowerShell | 448,000 | Yes |
| SysWOW64 PowerShell | 431,104 | No |
| System32 svchost | 51,696 | No |
| SysWOW64 svchost | 45,448 | No |

The exact SHA-256 match establishes strong evidence of on-disk identity with native Windows PowerShell. This is consistent with abuse of a signed legitimate utility under a deceptive filename, not proof of process hollowing or memory integrity. The target reference was not validated against an external trusted baseline.

![Binary metadata script](screenshots/15_binary_metadata_script.png)

*Figure 25. Binary metadata script.*

![Binary collector execution](screenshots/16_binary_collector_execution.png)

*Figure 26. Binary collector execution.*

![Original binary metadata](screenshots/17_original_binary_metadata.png)

*Figure 27. Original binary metadata.*

![Binary comparison script](screenshots/17a_binary_comparison_script.png)

*Figure 28. Binary comparison script.*

![Binary hash comparison](screenshots/17b_binary_hash_comparison.png)

*Figure 29. Binary hash comparison.*

The three read-only collectors executed successfully in the lab; the source below reconstructs their functionality from the conversation, not verified byte-for-byte exports. Reconstructed versions have not been independently runtime-tested on Windows. They do not launch suspect files or write registry values.

### Get-SuspiciousBinary.ps1

[Source file](scripts/Get-SuspiciousBinary.ps1)

```powershell
# Get-SuspiciousBinary.ps1
# Purpose: Collect suspicious executable metadata
# Read-only Kansa forensic collection module
$path = 'C:\Windows\Temp\svchost32.exe'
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
```

### Get-RegistryStartup.ps1

[Source file](scripts/Get-RegistryStartup.ps1)

```powershell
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
```

## 6. Historical execution and cross-artifact hunting

**IR-009 — Secondary path.** The Administrator profile's 30 UserAssist records contained both Temp and ProgramData executable paths. Both relevant records had Count 0. The November 27, 2026 KeyLastWriteTime is a key modification timestamp, not a confirmed per-file execution time. The ProgramData entry corroborates the second scheduled task's path but does not independently prove a successful launch.

![Userassist execution history](screenshots/21_userassist_execution_history.png)

*Figure 30. Userassist execution history.*

Searching the four collection directories for the executable or script yielded 16 matching CSV lines in nine files: ProcsWMI (6), LogUserAssist (2), SchedTasks (2), and one each in Netstat, SvcFail, WMIEvtConsumer, SuspiciousBinary, BinaryComparison and RegistryStartup. These are references, not 16 distinct malicious events.

![Cross artifact correlation](screenshots/23_cross_artifact_correlation.png)

*Figure 31. Cross artifact correlation.*

## 7. Indicator register and MITRE ATT&CK

| Indicator | Context |
|---|---|
| svc-monitor | Unexpected privileged account |
| svchost32.exe | Renamed PowerShell; Temp and ProgramData paths |
| C:\Scripts\Beacon.ps1 | Referenced script; contents not acquired |
| TCP 8531 / PID 1880 | Listener; PID is endpoint-specific |
| winupdate-metrics-relay[.]net / 203.0.113.50 | Simulated DNS indicator |
| SystemHealthMonitor / WindowsUpdateHealthCheck | Scheduled tasks |
| SystemHealthEventFilter / SystemHealthEventConsumer | WMI subscription |
| Userinit / WinDefragSvc | Registry and service recovery configurations |

The matching binary hash also identifies legitimate PowerShell; it is not an unconditional blocking indicator.

| ATT&CK technique | Evidence |
|---|---|
| T1036.003 — Rename Legitimate Utilities | Hash match and deceptive filename |
| T1059.001 — PowerShell | Binary identity and script arguments |
| T1053.005 — Scheduled Task | Two task configurations |
| T1546.003 — WMI Event Subscription | Filter, consumer and binding |
| T1547.004 — Winlogon Helper DLL | Modified Userinit |
| T1543.003 — Windows Service | Suspicious recovery configuration; activation untested |
| T1136.001 — Local Account | Hypothesis only: account creation unverified |

## 8. Integrity, limitations and response recommendations

Final SHA-256 verification returned True for all 16 original files (zero mismatches). This establishes stability since initial hashing, not pre-acquisition authenticity or integrity of later custom collections. Raw CSVs and the manifest were not exported; the retained screenshots cannot reproduce the original acquisition. The investigation did not establish initial access, attacker identity, successful C2, exfiltration, full chronology or process hollowing. No live remediation or deliberate persistence activation was performed.

For a comparable production incident: isolate the host through approved controls; preserve volatile memory, event logs and suspect files; investigate account changes and credential exposure; review network telemetry; validate binaries against trusted references; remove unauthorized persistence under change control; rebuild if integrity cannot be established; and hunt for related behaviors across other endpoints.

![Evidence integrity verification](screenshots/23a_evidence_integrity_verification.png)

*Figure 32. Evidence integrity verification.*

## Conclusion

The investigation demonstrates authorized remote triage, process and network correlation, adaptive PowerShell development, persistence detection, evidence preservation and confidence-aware reporting. The strongest result was resolving binary identity through cryptographic comparison rather than trusting incomplete metadata or a valid signature.

![Room completion](screenshots/24_room_completion.png)

*Figure 33. Room completion.*

## References

[TryHackMe — The Hollow Process](https://tryhackme.com/room/thehollowprocess) · [Kansa](https://github.com/davehull/Kansa) · [MITRE ATT&CK](https://attack.mitre.org/) · [RFC 5737](https://datatracker.ietf.org/doc/html/rfc5737) · [TryHackMe Acceptable Use Policy](https://tryhackme.com/legal/acceptable-use-policy)