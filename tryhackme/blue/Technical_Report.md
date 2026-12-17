# Blue — Technical Report

**Evidence-led Windows vulnerability assessment and defensive case study**

**Author:** Ilya Reish  
**Platform:** TryHackMe — Cyber Security 101 / Exploitation Basics  
**Evidence date:** December 17, 2026 (UTC)  
**Status:** Completed (100%)  
**Classification:** Public portfolio — redacted

> Authorized training environment only. Evidence and observations relate to a single isolated TryHackMe lab target; no third-party systems were assessed.

## 1. Executive summary

The Blue room provided a controlled opportunity to assess a legacy Windows Server host. A network assessment identified exposed Windows networking services and an SMBv1 vulnerability finding associated with Microsoft bulletin MS17-010. Independent outcome evidence subsequently confirmed host access and SYSTEM-level execution. Local credential records were present in the source capture, and a separate offline audit recovered one lab password. The source captures also show access to three challenge markers, and the final TryHackMe screen records 100% completion.

**Assessment risk:** Critical for F-01 in this lab context, based on demonstrated privileged host access. This is a qualitative impact judgment, not a calculated CVSS score; the scanner itself labeled the finding HIGH.

## 2. Scope and constraints

| Item | Scope |
| --- | --- |
| Authorization | Single TryHackMe Blue training VM, provided for the exercise. No outside systems or organization data targeted. |
| Evidence date | December 17, 2026 UTC; supplied screenshots show session and completion evidence. |
| Evidence inputs | 27 archived images; 26 unique byte-for-byte. 18 representative screenshots retained as publication-safe evidence: 10 existing and 8 added. |
| Method | Review of the learner’s supplied evidence, including network assessment, controlled validation outcomes, privilege context, credential-risk results and file-access observations. |
| Limitations | No original packet capture, host event logs, EDR telemetry, patch inventory or independent post-remediation test was provided. Results apply only to this scoped exercise. |

The public report excludes attack configuration, credentials, challenge solutions, identifiers and detailed operational steps. It is a portfolio assessment, not a reproduction guide.

## 3. Assessment methodology and observations

**Service assessment:** The Nmap result reported nine open TCP ports among the 1,000 tested, with 991 closed. The visible service categories include RPC, NetBIOS, SMB and remote desktop/terminal services. This establishes exposure from the lab assessment network; it does not establish public Internet exposure. One unrelated vulnerability check returned an error, another returned a negative result, and a separate service probe timed out. Those results do not establish additional confirmed vulnerabilities. (Evidence 01–04.)

**Vulnerability validation:** The vulnerability output identified an SMBv1 remote-code-execution exposure under MS17-010 and printed CVE-2017-0143. The controlled lab outcome showed a Windows command session was established, with the OS identified as Windows Server 2012 R2 Datacenter, build 9600, x64. The scanner result alone is not proof of compromise; the captured session outcome supports the lab validation. (Evidence 04–07.)

**Privilege assessment:** The session inventory identified a Windows Meterpreter session and the Windows identity was shown as NT AUTHORITY\SYSTEM in more than one context. Process inventory and a subsequent outcome demonstrated the privilege was retained after a change in process context. The evidence establishes SYSTEM access; it does not establish a distinct privilege-escalation vulnerability or persistence. (Evidence 08–11.)

**Credential-risk assessment:** Three local-account credential records were present in the original evidence. The separate offline audit loaded one password hash and showed a recovered plaintext before the assessment completed. Account identifiers, raw credential records, recovered plaintext and the audit configuration are not published. The specific credential weakness was observed in this lab; it does not establish password reuse or compromise of any external account. (Evidence 12–14.)

**Data-access assessment and closure:** Source captures documented file access in system and user areas and retrieval of three room challenge markers. All flags and direct locations are withheld. The TryHackMe completion banner independently shows the room at 100%. No actual business documents, destructive actions, lateral movement or exfiltration were established by the screenshots. (Evidence 15–18.)

## 4. Findings and risk analysis

| ID / severity | Observation and basis | Potential business impact | Evidence |
| --- | --- | --- | --- |
| F-01 · **Critical** | SMBv1 exposure associated with MS17-010; controlled access followed by SYSTEM-level execution. Missing or ineffective mitigation is strongly indicated, but patch inventory was not captured. | Full host compromise, unauthorized configuration changes, service disruption or a foothold for additional compromise where network reachability permits. | 03, 04, 06, 09 |
| F-02 · **High** | Windows Server 2012 R2 Datacenter, build 9600. Microsoft lists standard extended support ending in October 2023. Legacy dependency and support risk should be assessed; exact update entitlement and installed patch level were not independently checked. | Increasing vulnerability exposure, audit exceptions, unsupported recovery and growing migration cost. | 06 |
| F-03 · **High** | Local credential records accessible at SYSTEM context; one recovered lab password. The evidence supports password weakness but not reuse or external account access. | Credential abuse, unauthorized access via reused passwords, possible expansion of breach scope. | 09, 12, 14 |
| F-04 · **High impact** | Accessible system and user file areas and retrieved training markers. Consequence of F-01, not separately scored vulnerability. | Potential confidentiality loss, regulatory notification exposure, misuse or destruction of sensitive data on a comparable production host. | 17, 18 |

**Root cause and contributing conditions:** The observed remote-execution vulnerability and the legacy SMB implementation are the principal exposure. Network access to the SMB service, obsolete OS lifecycle and a weak local credential amplified the potential impact. The evidence does not prove an organization-wide firewall or patching failure, or absence of EDR.

## 5. SOC detection and investigation opportunities

The following are proposed detection and investigation opportunities. The lab screenshots do not include these telemetry sources, so no alert, logging configuration, detection coverage or detection latency was verified. Validate event collection and supported sensor versions before relying on them.

| Detection opportunity | Suggested telemetry and investigation | Defensive action |
| --- | --- | --- |
| Unexpected SMB activity | Network IDS, firewall and flow records; baseline permitted SMB destinations and sources. Correlate abnormal access to vulnerable or legacy hosts. | Investigate source and destination context; restrict unauthorized reachability. |
| Unexpected privileged processes | Windows Security 4688 where process creation auditing is enabled; EDR or compatible Sysmon process telemetry. Pay attention to unexpected privileged process ancestry, process identity and execution context. | Correlate with legitimate administration or change records; isolate if malicious activity is suspected. |
| Suspicious outbound connections or process changes | EDR and configured network/process telemetry. Compare unusual outbound connections and process manipulation with the endpoint baseline. | Investigate correlated process and network alerts, preserving evidence. |
| Credential-access behavior | Endpoint protection credential-access alerts and access to protected credential stores. Review subsequent unusual authentications using available identity and host logs. | Contain affected hosts and rotate suspected exposed passwords; investigate for credential reuse. |
| Unusual data access | File/object-access audit events if auditing is configured; EDR file activity and centralized logs. Review access to sensitive directories outside approved workflow. | Determine affected data and assess possible disclosure; apply incident-response policy. |

A useful correlation strategy is to join host identity, time windows, network events and process telemetry. Monitor SMBv1 dependency usage during migration; Microsoft documents the SMBServer/Audit channel and event 3000 for clients attempting SMBv1 connections when the relevant auditing is enabled. An audit event indicates legacy use, not proof of exploitation.

## 6. Prioritized corrective action plan

| Priority / owner | Action | Acceptance criteria |
| --- | --- | --- |
| P0 · Infrastructure / security | Contain a comparable compromised host if needed; remove or isolate vulnerable SMBv1 services and deploy applicable patches or replacement controls. Restrict service access using segmentation and host/network firewalls. | Approved SMB clients only; legacy protocol absent or formally isolated; authorized validation no longer reports the known exposure. |
| P1 · Infrastructure / change management | Migrate Windows Server 2012 R2 to a supported OS. Inventory dependencies, plan downtime and test SMBv2/3 compatibility before retiring legacy components. | Migration complete; supported patch level recorded; business service acceptance and rollback plans approved. |
| P1 · Identity / endpoint security | Rotate potentially exposed lab-equivalent production secrets, enforce strong unique passwords, manage local administrator credentials and minimize excessive privileges. | Credential rotation recorded; unique managed local-admin passwords verified; privileged access reviewed. |
| P1 · SOC / incident response | Ensure endpoint and network monitoring cover legacy exposures, privileged execution and credential-access alerts; create triage and escalation playbooks. | Representative benign detection tests generate expected telemetry; incident response and escalation verified. |
| P2 · Risk / compliance | Maintain asset inventory, remediation SLAs and documented exceptions with accountable owner and expiration; review residual risk. | Evidence of closure or formally approved risk acceptance; follow-up assessment scheduled. |

**Retest strategy:** Validate patch status and protocol configuration from authorized inventory sources, confirm network reachability is restricted to approved flows, re-run an approved vulnerability assessment, and verify detection logging with safe tests. Retesting and control deployment were outside the documented lab scope; no remediation is claimed to have been implemented.

## 7. Evidence handling and integrity

All 27 supplied images were reviewed for relevance, and the archive contains 26 unique byte-level captures. The expanded publication-ready set contains 18 figures: the ten original published figures plus eight supplementary captures. The figures are numbered 01–18 in assessment-phase and source-capture order; the final figure records room completion. One exact duplicate and eight other unique screenshots were omitted because they duplicate retained observations or are dominated by operational or sensitive detail.

Screenshots remain at their original pixel dimensions and were flattened into PNG files; opaque pixel replacement removes IP addresses, hostnames, sensitive prompt content, account information, credential material, challenge flags, direct file locations and operational instructions where present. Generic Windows security principals, non-sensitive outcome text, and selected original benign command prompts (console launch, local scan-file review, identity checks, process and directory listings) are retained. Targeted masks are explicitly labeled; where feasible, commands and corresponding non-sensitive outputs are kept together as in the established portfolio evidence register. No unredacted screenshot or original source archive is included.

The SHA-256 digest in the manifest is computed over each final redacted PNG and supports integrity verification of the public artifact. It is not a chain-of-custody hash of the original capture. Figure identifiers correspond exactly to zero-padded filenames and manifest entries.

## 8. Evidence register

The evidence is presented in chronological assessment-phase order. Figure 18 documents room completion.

### Figure 01 — Network assessment progress

![Evidence 01: Network assessment progress](evidence/01-scan-progress.png)

Original scan status documents assessment progress, completion of the service assessment and nine detected services. Invocation parameters and target identifiers are withheld.

### Figure 02 — Saved assessment results

![Evidence 02: Saved assessment results](evidence/02-saved-scan-review.png)

The saved scan result records the host-up status, closed-port count, service inventory, vulnerability finding and completed assessment. The original invocation and target details are withheld.

### Figure 03 — Windows service inventory

![Evidence 03: Windows service inventory](evidence/03-service-inventory.png)

Service inventory and local scan-results review, including the original open-port table, diagnostic results, and the SMBv1 finding.

### Figure 04 — SMB vulnerability finding

![Evidence 04: SMB vulnerability finding](evidence/04-smb-vulnerability.png)

Highlighted SMBv1 vulnerability result associated with MS17-010; the service inventory and diagnostic output provide context for the scan.

### Figure 05 — Metasploit framework baseline

![Evidence 05: Metasploit framework baseline](evidence/05-framework-baseline.png)

The framework console banner and original console-launch command document the authorized lab tooling, without operational exploit configuration.

### Figure 06 — Controlled validation outcome

![Evidence 06: Controlled validation outcome](evidence/06-controlled-access.png)

Controlled validation output confirms the Windows Server 2012 R2 identification, a positive vulnerability check, and the opening of a Windows command session. The generic Windows prompt is visible; connection and execution configuration are withheld.

### Figure 07 — Windows session outcome

![Evidence 07: Windows session outcome](evidence/07-windows-session-status.png)

The original command-session status, Windows version banner, and session inventory corroborate the controlled access result. Network endpoints, session control and module details are withheld.

### Figure 08 — Additional session inventory

![Evidence 08: Additional session inventory](evidence/08-session-inventory.png)

A second captured inventory includes both Windows session types and confirms the SYSTEM security principal. Connection details, host identifiers and operational commands are withheld.

### Figure 09 — SYSTEM-level execution context

![Evidence 09: SYSTEM-level execution context](evidence/09-system-privilege.png)

Session inventory, session-opened status, original identity commands, Windows process/channel status and SYSTEM result independently document the execution context. Host and connection identifiers and session-conversion commands are concealed.

### Figure 10 — Initial Windows process inventory

![Evidence 10: Initial Windows process inventory](evidence/10-initial-process-inventory.png)

Original identity output and a read-only process listing document the Windows security principal, architecture, multiple service accounts and standard executable paths. Process identifiers and highlighted or environment-specific entries are withheld.

### Figure 11 — Process context and privilege retention

![Evidence 11: Process context and privilege retention](evidence/11-process-context.png)

Original process and identity commands with Windows process inventory, PID/PPID, architecture, identity and standard executable paths. The successful context-change status is retained, but its destination and operational command are withheld.

### Figure 12 — Credential exposure evidence

![Evidence 12: Credential exposure evidence](evidence/12-credential-exposure.png)

Original Windows process inventory and identity verification give context for privileged local credential exposure. Three credential records were present in the source; each account identifier and credential value is redacted.

### Figure 13 — Local evidence-file metadata

![Evidence 13: Local evidence-file metadata](evidence/13-local-file-metadata.png)

Selected benign local listing commands and file metadata show local handling of a sensitive assessment artifact. Account-derived filenames, credential material, collection commands and the underlying terminal details are withheld.

### Figure 14 — Weak-password validation result

![Evidence 14: Weak-password validation result](evidence/14-password-risk.png)

Original benign local navigation and listing commands, file metadata, one loaded password hash and completed audit status. The aggregate result indicates one successful recovery; underlying credentials, recovered plaintext and audit invocation remain concealed.

### Figure 15 — Initial filesystem inventory

![Evidence 15: Initial filesystem inventory](evidence/15-filesystem-baseline.png)

Original read-only working-directory checks and directory listing establish access to the Windows system and root directory contexts. Environment-specific filenames, challenge content and unrelated privileged operations are withheld.

### Figure 16 — Additional file-access evidence

![Evidence 16: Additional file-access evidence](evidence/16-file-search-results.png)

The original directory inventory and aggregate file-search result count provide additional coverage of the file-access observation. The search invocation, challenge names and locations, account-specific paths and marker values are withheld.

### Figure 17 — File-access evidence

![Evidence 17: File-access evidence](evidence/17-file-access.png)

Original read-only listing command and file inventory document system and user area access. The search result count and file metadata remain visible; challenge names, exact locations, flags and retrieval commands are obscured.

### Figure 18 — Room completion

![Evidence 18: Room completion](evidence/18-room-completion.png)

TryHackMe Blue room completion indicator shows 100%.

## 9. Lessons learned

- Distinguish a scanner finding from a controlled validation result, and an independent vulnerability from an observed downstream consequence.
- SYSTEM-level access can amplify confidentiality and credential-exposure risks. A single observation of a weak password does not establish account reuse.
- Vulnerability management needs asset lifecycle, patch status, protocol configuration and network segmentation context; compensating controls must be tested.
- Effective SOC triage integrates network and endpoint telemetry. Evidence hygiene is equally important when documenting security research for a public audience.

## 10. References

Authoritative defensive references for remediation, lifecycle context and telemetry recommendations (reviewed December 17, 2026).

- [Microsoft Security Bulletin MS17-010 (Critical)](https://learn.microsoft.com/en-us/security-updates/securitybulletins/2017/ms17-010)
- [Microsoft Learn — Detect, enable, and disable SMBv1, SMBv2, and SMBv3](https://learn.microsoft.com/en-us/windows-server/storage/file-server/troubleshoot/detect-enable-and-disable-smbv1-v2-v3)
- [Microsoft Lifecycle — Windows Server 2012 R2](https://learn.microsoft.com/en-us/lifecycle/products/windows-server-2012-r2)
- [Microsoft Learn — Windows Security event 4688 (process creation)](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4688)
- [Microsoft Sysinternals — Sysmon event telemetry](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon)

---
Public portfolio edition • Redacted evidence • See `evidence_manifest.json` for exported PNG integrity metadata.
