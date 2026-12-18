# Light — Technical Report

**Ilya Reish | TryHackMe | December 17, 2026 (local date) | 100% completed**

> Authorized training only. Evidence and observations concern an isolated lab; no third-party systems were assessed.

## 1. Executive summary

The Light exercise demonstrated a database application security failure that allowed user-controlled input to affect the underlying query and expose privileged credential-bearing records. Observations include a baseline lookup revealing a secret-like value, parser errors, inconsistent input rejection, unexpected database response values, database structure exposure, and successful room completion. No external systems were targeted.

Qualitative assessment: High for F-01 and F-02 because sensitive data access was demonstrated in the isolated training application. This is a contextual risk judgment rather than a calculated CVSS score; no actual privileged account login or production impact was demonstrated.

## 2. Scope and constraints

| Item | Scope |
| --- | --- |
| Authorization | Single TryHackMe Light training environment and provided AttackBox; no outside system assessed. |
| Evidence date | December 17, 2026 (user local date); VM timestamps display December 18 UTC. |
| Evidence inputs | Six supplied WEBP screenshots; six native-resolution PNG derivatives. No database file, source code, packet capture, server audit trail or raw tool log supplied. |
| Methods evidenced | Service interaction, limited network service assessment, controlled input-handling validation, database response review and completion verification. |
| Constraints | No use of recovered credentials, privilege escalation, persistence, data alteration or host compromise is evidenced. |

## 3. Assessment methodology and observations

### Investigative hypotheses

| Hypothesis | Result | Evidence |
| --- | --- | --- |
| H-01 · Input handling permits database behavior rather than treating all input as data. | Supported by parser diagnostics and unexpected returned database values. | 02, 04 |
| H-02 · Privileged credential-bearing records are accessible via the ordinary application interaction. | Supported by sensitive returned record data; underlying access-control implementation was not inspected. | 05 |
| H-03 · Network scan inventory fully represents application exposure. | Not established; the direct application session and the limited scan cover different observed behaviors. | 01–03 |

### 3.1 Scope, baseline and service context

The room briefing establishes the assigned service and an isolated lab. The initial client session returned a secret-like value for the supplied starter account; subsequent unexpected input resulted in a SQL parser error. The network service assessment recorded the Linux host as reachable and identified OpenSSH 8.2p1 on TCP 22, with 999 other scanned TCP ports closed. The specific database application session is visible separately. The scan should not be treated as a comprehensive inventory or as proof of a contradiction with the room briefing. Evidence: 01–03.

### 3.2 Input-handling validation and backend disclosure

Controlled interaction generated parser errors, explicit rejection responses, unexpected numeric output and a reported SQLite version of 3.31.1. Taken together, the responses indicate a failure to keep user input separate from database-query logic. Keyword-based rejection did not enforce a reliable security boundary. The underlying implementation was not supplied, so concatenation or another unsafe query-construction mechanism is a likely root cause rather than a confirmed source-code finding. Evidence: 02, 04.

### 3.3 Privileged data exposure and completion

The final session exposed database-structure information and credential-bearing privileged records, as well as the challenge marker. This establishes confidentiality impact within the training environment. Exact query inputs, schema identifiers, usernames, credentials and challenge values are excluded from report prose and concealed in the portfolio images. The source record does not demonstrate credential reuse, administrative login, modification or destruction of data, or lateral movement. Figure 06 independently confirms room completion. Evidence: 05–06.

## 4. Findings and risk analysis

| Finding | Risk / impact | Evidence |
| --- | --- | --- |
| F-01 · Unsafe SQL query handling (CWE-89) | High — input affected the database operation; privileged credential-bearing records were disclosed. | 02, 04, 05 |
| F-02 · Credential disclosure through application responses | High — account-related secret values and privileged records appeared in responses; actual storage mechanism and account usability are unverified. | 02, 05 |
| F-03 · Ineffective filtering and verbose database errors | Medium — rejection behavior was inconsistent and detailed parser errors disclosed internal information. Supporting condition; not an independent compromise. | 02, 04 |

The core weakness maps to MITRE CWE-89: externally influenced input is interpreted as part of an SQL command rather than remaining a data value. The application also returned credential-like values and exposed detailed error information. In a production context, comparable behavior can threaten confidentiality and potentially integrity or availability, depending on the accessible operations. Only confidentiality impact is demonstrated here.

## 5. SOC detection and investigation opportunities

| Signal / source | Defensive use | Qualification |
| --- | --- | --- |
| Application diagnostics | Monitor unusual SQL parsing errors, unexpected result types or cardinality, and repeated invalid input handling. Correlate with session and service identifiers. | No actual server logs were supplied; these are proposed detections. |
| Application access and query auditing | Alert when an ordinary lookup accesses privileged datasets or returns unexpected record categories. | Record query class or fingerprint, not secrets or raw sensitive values. SQLite auditing may require application instrumentation. |
| Network service telemetry | Correlate unexpected connection patterns to database-facing services with app failures, and validate service inventory against intended exposure. | Traffic alone does not establish SQL injection or disclosure. |
| Incident triage | If credible disclosure is detected, preserve relevant records, investigate access scope, rotate potentially exposed secrets and determine notification obligations through established procedures. | A rotation or real incident response was not performed in the lab. |

## 6. Prioritized corrective action plan

| Priority | Corrective control | Verification |
| --- | --- | --- |
| P1 · Immediate | Replace unsafe dynamic query construction with parameter binding. Remove secret values from client-facing lookup responses. | Review data access code and verify that unusual user input remains data and that response schemas never expose authentication secrets. |
| P1 · Immediate | Store authentication passwords using a modern salted adaptive password hash, such as Argon2id. Replace any exposed credentials if this occurs in production. | Validate password verification and confirm plaintext or reversibly stored authentication passwords are absent. |
| P2 · High | Apply least privilege and separate ordinary lookup data from privileged data. SQLite does not provide conventional server-side account grants; use application authorization, database/file separation and OS permissions as appropriate. | Test that ordinary application functionality cannot retrieve privileged records or open unintended database files. |
| P2 · High | Use generic client errors and sanitized structured logging; keep detailed diagnostics restricted. | Verify errors no longer expose query or schema details and logs are access-controlled, useful and secret-free. |
| P3 · Ongoing | Add regression tests, secure code review, dependency lifecycle reviews, and risk-based service exposure checks. | Track remediation ownership, successful tests, and periodic review of permitted data access. |

## 7. Evidence handling and integrity

- Six source WEBP captures were supplied; each is represented by a numbered PNG of the same native dimensions. Figure 06 remains pixel-identical to the decoded source. Figures 01–05 use opaque, targeted redactions of lab IP addresses and IP-derived hostnames. Figures 02–05 also minimally conceal reusable inputs, exposed secrets, challenge answers and detailed echoed syntax while preserving non-sensitive context. No image was cropped or resized.
- The original screenshots remain unchanged. SHA-256 hashes of both original screenshot files and publication derivatives are recorded in the manifest. The screenshot digests do not establish integrity of the underlying database, VM, or logs.
- The report is a guided lab case study, not a production assessment or a formal chain-of-custody record. Sensitive lab values and reproduction details are not included in the public-facing package.

## 8. Evidence register

Figures follow investigative order and use the same identifiers as the Markdown/HTML reports, filenames and evidence manifest. Figure 06 is the completion screenshot.

### Figure 01 — Authorized lab environment

![Evidence 01: Authorized lab environment](evidence/01-lab-scope.png)

TryHackMe briefing establishes the assigned isolated lab and its database application. The virtual machines were active and the exercise supplied a starter account. Lab IP addresses are masked.

### Figure 02 — Initial service observation

![Evidence 02: Initial service observation](evidence/02-initial-service-observation.png)

The service returned credential-like information for the supplied training account and a database parsing error for unexpected input. Lab IP addresses, the account secret, the replayable input and detailed query fragment are masked.

### Figure 03 — Network service assessment

![Evidence 03: Network service assessment](evidence/03-service-assessment.png)

The supplied scan records a reachable Linux host and an SSH service. The database application is evidenced separately by the session already visible above the scan; the displayed scan does not establish that only SSH was accessible. Lab IP addresses and repeated sensitive input and output are masked; service names, ports, and scan results remain visible.

### Figure 04 — Unsafe input handling validation

![Evidence 04: Unsafe input handling validation](evidence/04-input-handling-validation.png)

Contrasting error, rejection and unexpected response behavior demonstrates inadequate input handling. A numeric response and SQLite version remain visible; lab IP addresses, reusable inputs, exact filter details and the starter credential are masked.

### Figure 05 — Privileged record disclosure

![Evidence 05: Privileged record disclosure](evidence/05-privileged-data-disclosure.png)

The session demonstrates backend structure exposure and retrieval of privileged credential-bearing records and a challenge marker. Lab IP addresses, payloads, challenge-specific schema identifiers, credential values and answers are masked; non-sensitive output remains visible.

### Figure 06 — Room completion

![Evidence 06: Room completion](evidence/06-room-completion.png)

The TryHackMe Light room displays 100% completion.

## 9. Lessons learned

- An interactive database application must separate data from SQL logic, not rely on keyword rejection as a primary defense.
- Ordinary application access should never expose credential-bearing privileged records; authorization and safe data-access design are separate from input validation.
- A scan result describes the scope and time of the scan, not every application reachable from an authorized environment.
- Defensive findings are strongest when observed facts, plausible root causes and untested consequences are explicitly separated.

## 10. References

- [TryHackMe — Light](https://tryhackme.com/room/lightroom) — official training room.
- [MITRE CWE-89 — SQL injection](https://cwe.mitre.org/data/definitions/89.html) — weakness classification.
- [OWASP SQL Injection Prevention Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html) — safe query construction and defense in depth.
- [OWASP Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html) — secure authentication-secret storage.
