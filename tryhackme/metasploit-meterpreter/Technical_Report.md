# Metasploit: Meterpreter — Technical Report

**Ilya Reish** · [Technical_Report.html](Technical_Report.html) · [Overview](Overview.md)

Authorized TryHackMe training VM only; 100% completion. December 15, 2026 (ET) / December 16 (UTC). No CVE, production impact, actual lateral movement, persistence, HTTP exposure or log alerts were demonstrated. Public screenshots are original-dimension, lossless PNGs with targeted opaque redactions; no raw evidence included.

## Technical summary

Authenticated SMB remote execution established SYSTEM access to a Windows Server 2019 domain controller. Host and domain discovery, process migration, nine credential records, one recovered password and two sensitive-file reads demonstrated the potential impact of privileged account compromise.

The service-start timeout was followed by a successful session. The Windows shell rejected a Unix-style command and a misspelled directory lookup. The output indicates SYSTEM privileges before migration; no separate escalation is demonstrated. Exact credential-store source and injection mechanism were not independently verified.

## Findings

| ID | Severity | Finding | Evidence | Observation | Impact | Control |
| --- | --- | --- | --- | --- | --- | --- |
| F-01 | Critical | Privileged remote execution on a domain controller | E02–E05 | Valid credentials enabled authenticated remote execution and a SYSTEM session on a domain controller. The lab does not establish the source of the supplied credentials or a specific CVE. | Loss of control of the identity tier; potential domain-wide impact. | Limit domain-controller administrative access to approved hosts; segment SMB; use tiered privileged accounts and enforce least privilege. |
| F-02 | Critical | Credential material exposed | E08–E09 | Process migration into LSASS was reported successful; credential records for nine accounts, including KRBTGT, were returned. The exact credential store or extraction mechanism is not independently verified. | Potential account impersonation and compromise of domain authentication. | Enable LSA protection where supported, strengthen endpoint defenses, audit credential-store access and initiate domain-compromise response if observed in production. |
| F-03 | High | Weak password recovered | E10 | One NTLM value matched a plaintext password in a precomputed lookup. This is evidence for one account, not a domain-wide password audit. | Account takeover and possible credential reuse. | Block compromised passwords; require long, unique passwords; use MFA for supported authentication flows and rotate exposed credentials. |
| F-04 | High | Plaintext credential stored on disk | E11 | A text file inside an application directory contained a plaintext credential. | Potential compromise of an external or internal account if the secret remains valid. | Remove and rotate the exposed secret; use managed secrets storage, least privilege and secret scanning. |
| F-05 | High | Sensitive data located in an IIS web root | E12 | A text file in a web-root directory contained sensitive lab data. Local read was demonstrated; HTTP access was not tested. | Potential unintended disclosure through a web server or privileged file access. | Keep confidential files outside web roots; review deployment artifacts, access permissions and IIS configuration. |

## MITRE ATT&CK

| Technique | Name | Evidence | Rationale |
| --- | --- | --- | --- |
| T1078 | Valid Accounts | E02 | Successful use of supplied valid credentials; source of the credentials not assessed. |
| T1021.002 | SMB/Windows Admin Shares | E02 | Authenticated SMB remote execution; exact administrative share access was not logged independently. |
| T1569.002 | Service Execution | E02 | PsExec-style execution with service-related console messages. |
| T1059.001 / T1059.003 | PowerShell / Windows Command Shell | E02, E06 | PowerShell target selected; native Windows command shell demonstrated. |
| T1082 | System Information Discovery | E03 | Operating system and architecture identified. |
| T1018 | Remote System Discovery | E05 | Domain controller identity returned by domain enumeration. |
| T1057 | Process Discovery | E08 | Process list and LSASS identification. |
| T1055 | Process Injection | E08 | Successful migration reported; specific sub-technique not established. |
| T1003 | OS Credential Dumping | E09 | Account credential hashes returned; exact backing store not verified. |
| T1110.002 | Password Cracking | E10 | Observed precomputed hash-to-password lookup; no online guessing observed. |
| T1083 | File and Directory Discovery | E06–E07, E11–E12 | Directory listings and targeted file searches. |
| T1552.001 | Credentials In Files | E11 | Plaintext credential located in a text file. |
| T1005 | Data from Local System | E12 | Local reading of sensitive text data. |

## SOC detection hypotheses

| ID | Detection | Potential source | Analyst validation |
| --- | --- | --- | --- |
| D-01 | Remote administration anomaly | Security 4624 (network logon), 4672, 4697; System 7045; Sysmon 1/3 | Correlate unusual administrative SMB authentication, service installation and child process creation on a domain controller. Baseline approved administration sources. |
| D-02 | Unexpected outbound session | Sysmon 3 (if enabled), EDR network telemetry, firewall/NDR logs | Investigate an unusual outbound connection from an identity-tier server to an unapproved internal destination. Correlate with process and authentication data; port alone is not proof. |
| D-03 | LSASS access or injection | Sysmon 10 and 8, EDR memory and process telemetry | Identify unusual access to LSASS and correlate with injection-related alerts, suspicious process lineage and network activity. The exact telemetry depends on the injection method and sensor configuration. |
| D-04 | Credential-store access | EDR credential-theft detections, relevant Windows object/directory access auditing | Investigate credential-access alerts after privileged remote execution. Do not assume a particular credential-store operation solely from console output. |
| D-05 | Sensitive file access | Security 4663 with appropriate audit policy and SACL; DLP/EDR file telemetry | Audit access to classified paths and alert on unusual access by privileged or unexpected processes. Review plaintext secrets and web deployment content. |

Proposed detections only; Windows audit policy, SACLs and sensor configuration affect coverage. No independent logs or EDR alerts were collected. In an actual domain compromise, coordinate containment with identity and incident response teams, preserve evidence, scope credential exposure, and follow the approved AD recovery procedure.

## Evidence register

### E01 — Framework initialization

Metasploit console opened and the authenticated Windows SMB remote-execution module selected. The console identifies version 6.5.14-dev.

[![E01 — Framework initialization](evidence/01-metasploit-initialization.png)](evidence/01-metasploit-initialization.png)

*Full frame, 1022 × 918 px; no redaction needed.*

### E02 — Authenticated remote execution

The console records successful SMB authentication, a PowerShell-targeted execution attempt and an opened Meterpreter session. The service-start timeout did not prevent session establishment.

[![E02 — Authenticated remote execution](evidence/02-authenticated-session.png)](evidence/02-authenticated-session.png)

*Full frame, 1023 × 919 px; targeted redactions.*

### E03 — Host discovery

System information identifies Windows Server 2019 (build 17763), an x64 OS and an x86 Meterpreter session. Host and domain identifiers are masked.

[![E03 — Host discovery](evidence/03-system-information.png)](evidence/03-system-information.png)

*Full frame, 1022 × 925 px; targeted redactions.*

### E04 — Privilege and session validation

The active session is listed as NT AUTHORITY\SYSTEM. This confirms effective SYSTEM privileges; no separate privilege-escalation step was observed.

[![E04 — Privilege and session validation](evidence/04-session-privileges.png)](evidence/04-session-privileges.png)

*Full frame, 1022 × 919 px; targeted redactions.*

### E05 — Domain controller discovery

Domain enumeration returns a domain FQDN, NetBIOS name and a domain controller associated with the target. Identifiers are masked to avoid disclosing room answers.

[![E05 — Domain controller discovery](evidence/05-domain-discovery.png)](evidence/05-domain-discovery.png)

*Full frame, 1022 × 923 px; targeted redactions.*

### E06 — Native Windows shell

A Windows command shell was created. A Unix-style working-directory command was rejected by cmd.exe, and native directory listing succeeded.

[![E06 — Native Windows shell](evidence/06-windows-shell.png)](evidence/06-windows-shell.png)

*Full frame, 1020 × 928 px; targeted redactions.*

### E07 — Filesystem discovery

A directory listing revealed a child directory under a share-related location. A misspelled lookup returned File Not Found. This is filesystem evidence, not independent proof of SMB share permissions.

[![E07 — Filesystem discovery](evidence/07-directory-enumeration.png)](evidence/07-directory-enumeration.png)

*Full frame, 1020 × 921 px; targeted redactions.*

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

