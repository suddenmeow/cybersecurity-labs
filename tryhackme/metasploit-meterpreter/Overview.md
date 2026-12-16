# Metasploit: Meterpreter — Overview

**Ilya Reish** · [Overview.html](Overview.html) · [Technical Report](Technical_Report.md)

Authorized TryHackMe training VM only; 100% completion. December 15, 2026 (ET) / December 16 (UTC). No CVE, production impact, actual lateral movement, persistence, HTTP exposure or log alerts were demonstrated. Public screenshots are original-dimension, lossless PNGs with targeted opaque redactions; no raw evidence included.

## Executive summary

Authenticated SMB remote execution established SYSTEM access to a Windows Server 2019 domain controller. Host and domain discovery, process migration, nine credential records, one recovered password and two sensitive-file reads demonstrated the potential impact of privileged account compromise.

## Findings

| Finding | Severity | Evidence | Potential impact | Control |
| --- | --- | --- | --- | --- |
| F-01 — Privileged remote execution on a domain controller | Critical | E02–E05 | Loss of control of the identity tier; potential domain-wide impact. | Limit domain-controller administrative access to approved hosts; segment SMB; use tiered privileged accounts and enforce least privilege. |
| F-02 — Credential material exposed | Critical | E08–E09 | Potential account impersonation and compromise of domain authentication. | Enable LSA protection where supported, strengthen endpoint defenses, audit credential-store access and initiate domain-compromise response if observed in production. |
| F-03 — Weak password recovered | High | E10 | Account takeover and possible credential reuse. | Block compromised passwords; require long, unique passwords; use MFA for supported authentication flows and rotate exposed credentials. |
| F-04 — Plaintext credential stored on disk | High | E11 | Potential compromise of an external or internal account if the secret remains valid. | Remove and rotate the exposed secret; use managed secrets storage, least privilege and secret scanning. |
| F-05 — Sensitive data located in an IIS web root | High | E12 | Potential unintended disclosure through a web server or privileged file access. | Keep confidential files outside web roots; review deployment artifacts, access permissions and IIS configuration. |

## Key evidence

### E02 — Authenticated remote execution

The console records successful SMB authentication, a PowerShell-targeted execution attempt and an opened Meterpreter session. The service-start timeout did not prevent session establishment.

[![E02 — Authenticated remote execution](evidence/02-authenticated-session.png)](evidence/02-authenticated-session.png)

*Full frame, 1023 × 919 px; targeted redactions.*

### E04 — Privilege and session validation

The active session is listed as NT AUTHORITY\SYSTEM. This confirms effective SYSTEM privileges; no separate privilege-escalation step was observed.

[![E04 — Privilege and session validation](evidence/04-session-privileges.png)](evidence/04-session-privileges.png)

*Full frame, 1022 × 919 px; targeted redactions.*

### E05 — Domain controller discovery

Domain enumeration returns a domain FQDN, NetBIOS name and a domain controller associated with the target. Identifiers are masked to avoid disclosing room answers.

[![E05 — Domain controller discovery](evidence/05-domain-discovery.png)](evidence/05-domain-discovery.png)

*Full frame, 1022 × 923 px; targeted redactions.*

### E08 — Process discovery and migration

The process listing identifies the 64-bit LSASS process; the console reports successful migration into that process. The screenshot does not establish the specific injection primitive or a persistence mechanism.

[![E08 — Process discovery and migration](evidence/08-process-migration.png)](evidence/08-process-migration.png)

*Full frame, 1393 × 1263 px; no redaction needed.*

### E09 — Credential exposure

Nine account records were returned, including privileged, domain and machine-account entries. All credential material and lab-specific account identifiers are masked; row labels preserve the observed account types.

[![E09 — Credential exposure](evidence/09-credential-exposure.png)](evidence/09-credential-exposure.png)

*Full frame, 1396 × 1265 px; targeted redactions.*

### E10 — Password strength validation

A public lookup service reported one matching NTLM value and recovered a plaintext result. Both the submitted hash and the recovered value are masked. No production credentials were used or should be uploaded to such services.

[![E10 — Password strength validation](evidence/10-password-audit.png)](evidence/10-password-audit.png)

*Full frame, 2048 × 671 px; targeted redactions.*

### E11 — Unsecured credential storage

The console found a text file in an installed-application directory and displayed an embedded plaintext credential. Challenge-specific paths and content are masked.

[![E11 — Unsecured credential storage](evidence/11-plaintext-secret.png)](evidence/11-plaintext-secret.png)

*Full frame, 1398 × 1265 px; targeted redactions.*

### E12 — Sensitive web-root data

Another text file was located in an IIS web-root directory and read locally. HTTP reachability, internet exposure and subsequent access were not tested.

[![E12 — Sensitive web-root data](evidence/12-webroot-data.png)](evidence/12-webroot-data.png)

*Full frame, 1398 × 1262 px; targeted redactions.*

### E13 — Room completion

The room interface displays 100% completion. The profile avatar is masked; completion is independently supported by this screenshot.

[![E13 — Room completion](evidence/13-room-completion.png)](evidence/13-room-completion.png)

*Full frame, 1142 × 474 px; targeted redactions.*

## References

- [TryHackMe — Metasploit: Meterpreter](https://tryhackme.com/room/meterpreter)
- [MITRE ATT&CK — Enterprise techniques](https://attack.mitre.org/techniques/)
- [MITRE ATT&CK — SMB/Windows Admin Shares](https://attack.mitre.org/techniques/T1021/002/)
- [MITRE ATT&CK — Service Execution](https://attack.mitre.org/techniques/T1569/002/)
- [MITRE ATT&CK — Process Injection](https://attack.mitre.org/techniques/T1055/)
- [MITRE ATT&CK — OS Credential Dumping](https://attack.mitre.org/techniques/T1003/)
- [MITRE ATT&CK — Credentials In Files](https://attack.mitre.org/techniques/T1552/001/)
- [Microsoft Learn — Sysmon events](https://learn.microsoft.com/en-us/windows/security/operating-system-security/sysmon/sysmon-events)
- [Microsoft Learn — Active Directory events to monitor](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/plan/Appendix-L--Events-to-Monitor)
- [Microsoft Learn — Event 4663 (object access)](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4663)

