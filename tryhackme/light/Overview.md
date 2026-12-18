# Light — Overview

**Ilya Reish | TryHackMe | December 17, 2026 (local date) | 100% completed**

> Authorized training only. Evidence and observations concern an isolated lab; no third-party systems were assessed.

## Executive summary

Completed the TryHackMe Light room with 100% completion. The exercise examined a purpose-built database application whose username input was not safely separated from database-query logic. Controlled observations demonstrated unexpected database responses and exposure of privileged credential-bearing records. The report emphasizes application-security risk, defensive validation and corrective controls.

## Lab profile

| Attribute | Details |
| --- | --- |
| Environment | Isolated TryHackMe training VM and AttackBox |
| Application | Light; interactive database service |
| Backend observed | SQLite 3.31.1 reported through the application |
| Tools observed | Netcat, Nmap and interactive application testing |
| Outcome | 100% completion; privileged data disclosure evidenced |
| Evidence | Six numbered native-resolution PNGs; five minimally redacted, one unmasked |

## Key findings

| Finding | Risk / impact | Evidence |
| --- | --- | --- |
| F-01 · Unsafe SQL query handling (CWE-89) | High — input affected the database operation; privileged credential-bearing records were disclosed. | 02, 04, 05 |
| F-02 · Credential disclosure through application responses | High — account-related secret values and privileged records appeared in responses; actual storage mechanism and account usability are unverified. | 02, 05 |
| F-03 · Ineffective filtering and verbose database errors | Medium — rejection behavior was inconsistent and detailed parser errors disclosed internal information. Supporting condition; not an independent compromise. | 02, 04 |

## Defensive recommendations

- Use prepared statements with bound parameters throughout the application. Treat user input as data; validate formats as a complementary control.
- Remove secret-returning functionality from user-facing responses; if credentials are for authentication, use salted adaptive password hashing with a verification workflow.
- Restrict the application’s permitted data access and separate privileged records from ordinary lookup functionality. For SQLite, isolate database files and enforce application/OS-level access boundaries.
- Return generic client-facing errors and retain sanitized structured diagnostics for SOC review.

## Selected evidence

The figures retain their identifiers from the complete technical evidence register. Public-facing derivatives mask lab IP addresses and only the replayable inputs, exposed values and challenge answers that require concealment; original source screenshots remain unchanged.

### Figure 01 — Authorized lab environment

![Evidence 01: Authorized lab environment](evidence/01-lab-scope.png)

TryHackMe briefing establishes the assigned isolated lab and its database application. The virtual machines were active and the exercise supplied a starter account. Lab IP addresses are masked.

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

## Skills demonstrated

- Database and application security assessment
- Controlled validation of unsafe input handling
- Credential-risk and access-boundary analysis
- Service discovery interpretation and evidence correlation
- Risk-based remediation and SOC monitoring recommendations

## References

- [TryHackMe — Light](https://tryhackme.com/room/lightroom) — official training room.
- [MITRE CWE-89 — SQL injection](https://cwe.mitre.org/data/definitions/89.html) — weakness classification.
- [OWASP SQL Injection Prevention Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html) — safe query construction and defense in depth.
- [OWASP Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html) — secure authentication-secret storage.
