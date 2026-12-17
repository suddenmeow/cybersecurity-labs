# Blue — Overview

**Legacy Windows SMB exposure and credential-risk assessment**

**Author:** Ilya Reish  
**Platform:** TryHackMe — Cyber Security 101 / Exploitation Basics  
**Evidence date:** December 17, 2026 (UTC)  
**Status:** Completed (100%)  
**Classification:** Public portfolio — redacted

> Authorized training environment only. Evidence and observations relate to a single isolated TryHackMe lab target; no third-party systems were assessed.

## Executive summary

Completed the TryHackMe Blue room with **100% completion**. The exercise demonstrated the security impact of a vulnerable legacy Windows SMB implementation: a controlled validation resulted in a privileged Windows session, exposure of local credential records, a recoverable lab password, and access to challenge files. The report emphasizes risk validation, detection and mitigation rather than a reproducible attack procedure.

## Lab profile

| Attribute | Details |
| --- | --- |
| Environment | TryHackMe Blue; isolated Windows lab target and AttackBox |
| Target observed | Windows Server 2012 R2 Datacenter, x64; build 9600 |
| Tools observed | Nmap, Metasploit Framework, Meterpreter, John the Ripper |
| Outcome | 100% room completion; three challenge markers observed in source evidence |
| Evidence | 18 numbered, redacted native-resolution PNGs selected from 27 supplied captures (26 unique) |

## Key findings

| Finding | Risk / impact | Evidence |
| --- | --- | --- |
| F-01 · Legacy SMB remote-code-execution exposure | **Critical** — controlled validation confirmed access to the host; SYSTEM-level execution was observed. | 03, 04, 06, 09 |
| F-02 · Unsupported operating-system baseline | **High** — continued use of an obsolete server platform compounds patch-management and support risk. | 06 |
| F-03 · Local credential exposure and weak password | **High** — local credential records were exposed and one lab password was recovered offline. | 12, 14 |
| F-04 · Confidentiality impact | **High impact** — privileged access reached system and user file areas. This is a consequence of F-01, not an independent vulnerability. | 17 |

## Defensive recommendations

- **Immediate:** Remove SMBv1 where dependencies permit; apply applicable security updates and restrict SMB access to authorized network segments. If compromise is suspected in production, isolate the affected host and preserve telemetry.
- **Near term:** Migrate legacy Windows servers to a supported release; enforce strong, unique local admin credentials and rotate potentially exposed secrets.
- **SOC readiness:** Alert on anomalous SMB connections, suspicious privileged process activity, credential-access detections and unexpected outbound connections; correlate endpoint and network records.
- **GRC readiness:** Track legacy workloads in an asset inventory and exception register; verify control owners, remediation deadlines and evidence of closure.

## Selected evidence

Evidence identifiers are stable across both reports, filenames and manifest. The overview intentionally includes six representative figures; the technical report contains all 18, including eight supplementary figures. Original non-sensitive terminal commands and corresponding outputs are retained where appropriate.

### Figure 02 — Saved assessment results

![Evidence 02: Saved assessment results](evidence/02-saved-scan-review.png)

The saved scan result records the host-up status, closed-port count, service inventory, vulnerability finding and completed assessment. The original invocation and target details are withheld.

### Figure 04 — SMB vulnerability finding

![Evidence 04: SMB vulnerability finding](evidence/04-smb-vulnerability.png)

Highlighted SMBv1 vulnerability result associated with MS17-010; the service inventory and diagnostic output provide context for the scan.

### Figure 09 — SYSTEM-level execution context

![Evidence 09: SYSTEM-level execution context](evidence/09-system-privilege.png)

Session inventory, session-opened status, original identity commands, Windows process/channel status and SYSTEM result independently document the execution context. Host and connection identifiers and session-conversion commands are concealed.

### Figure 14 — Weak-password validation result

![Evidence 14: Weak-password validation result](evidence/14-password-risk.png)

Original benign local navigation and listing commands, file metadata, one loaded password hash and completed audit status. The aggregate result indicates one successful recovery; underlying credentials, recovered plaintext and audit invocation remain concealed.

### Figure 15 — Initial filesystem inventory

![Evidence 15: Initial filesystem inventory](evidence/15-filesystem-baseline.png)

Original read-only working-directory checks and directory listing establish access to the Windows system and root directory contexts. Environment-specific filenames, challenge content and unrelated privileged operations are withheld.

### Figure 18 — Room completion

![Evidence 18: Room completion](evidence/18-room-completion.png)

TryHackMe Blue room completion indicator shows 100%.

## Skills demonstrated

- Network and Windows service assessment; vulnerability interpretation and validation.
- Windows privilege-context and process evidence analysis; credential risk evaluation.
- Risk prioritization, remediation planning, SOC detection design and responsible public evidence handling.

## References

- [Microsoft Security Bulletin MS17-010 (Critical)](https://learn.microsoft.com/en-us/security-updates/securitybulletins/2017/ms17-010)
- [Microsoft Learn — Detect, enable, and disable SMBv1, SMBv2, and SMBv3](https://learn.microsoft.com/en-us/windows-server/storage/file-server/troubleshoot/detect-enable-and-disable-smbv1-v2-v3)
- [Microsoft Lifecycle — Windows Server 2012 R2](https://learn.microsoft.com/en-us/lifecycle/products/windows-server-2012-r2)
- [Microsoft Learn — Windows Security event 4688 (process creation)](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4688)
- [Microsoft Sysinternals — Sysmon event telemetry](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon)

---
Public portfolio edition • Redacted evidence • See `evidence_manifest.json` for exported PNG integrity metadata.
