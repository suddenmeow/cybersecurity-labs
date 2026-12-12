# Ransomware Incident Response & Cryptographic Key Recovery

**Technical Report**  
Ilya Reish | DarkMatter · TryHackMe | December 11–12, 2026 (December 12 UTC)

**Status:** Completed | **Recovery:** 2/2 documents | **Room:** 100%

## 1. Scope and evidence collection

Objective: restore the two files affected by the simulated DarkInjector ransomware incident using the artifacts left in the isolated DarkMatter VM. Initial terminal observation: 2026-12-12 03:43:06 UTC; user ubuntu, host tryhackme.

The desktop contained school_report.docx.enc and student_grades.docx.enc, both displayed as approximately 49 KB and owned by root. SHA-256 hashes were recorded before decryption. The file utility returned unusual heuristic identifications (ASCII text and MGR bitmap); these do not identify the encryption algorithm or establish compromise scope.

Evidence handling: hashes are recorded in the screenshots; original ciphertext copies and a forensic image were not collected in the documented workflow.

![Evidence 01: Initial desktop: two encrypted documents and a ransomware note. The separate color-management authentication prompt is unrelated per the room brief.](screenshots/01_ransomware_notification.webp)

*Evidence 01. Initial desktop: two encrypted documents and a ransomware note. The separate color-management authentication prompt is unrelated per the room brief.*

![Evidence 02: Initial file inventory, UTC timestamp and SHA-256 hashes of both encrypted documents. File-type signatures are heuristic, not proof of the encryption algorithm.](screenshots/02_encrypted_file_inventory.webp)

*Evidence 02. Initial file inventory, UTC timestamp and SHA-256 hashes of both encrypted documents. File-type signatures are heuristic, not proof of the encryption algorithm.*

![Evidence 03: TryHackMe scenario and authorized recovery objective. Source: TryHackMe DarkMatter room brief.](screenshots/03_room_scope.webp)

*Evidence 03. TryHackMe scenario and authorized recovery objective. Source: TryHackMe DarkMatter room brief.*

## 2. Artifact discovery and hypothesis

Observation: /tmp contained public_key.txt (50 bytes) and encrypted_aes_key.bin (16 bytes), both root-owned and readable by the lab user. The public key exposed modulus n and public exponent e = 65537. Python confirmed n.bit_length() = 128.

Hypothesis: the weak RSA modulus and accessible artifacts may allow private-exponent reconstruction and restoration of encrypted documents. The encrypted AES key filename supports a hybrid-encryption interpretation; the AES mode, padding and key-unwrapping implementation were not independently inspected.

![Evidence 04: Discovery of public_key.txt (50 bytes) and encrypted_aes_key.bin (16 bytes) under /tmp; public exponent 65537. Challenge modulus masked.](screenshots/04_debug_artifacts.webp)

*Evidence 04. Discovery of public_key.txt (50 bytes) and encrypted_aes_key.bin (16 bytes) under /tmp; public exponent 65537. Challenge modulus masked.*

![Evidence 05: Python 3.12.3 confirms a 128-bit RSA modulus; challenge-specific value masked.](screenshots/05_rsa_modulus_analysis.webp)

*Evidence 05. Python 3.12.3 confirms a 128-bit RSA modulus; challenge-specific value masked.*

![Evidence 08: Dedicated analysis directory created and recovery script prepared; challenge modulus masked.](screenshots/08_script_setup.webp)

*Evidence 08. Dedicated analysis directory created and recovery script prepared; challenge modulus masked.*

## 3. Cryptographic analysis and validation

Method: the custom Python script uses integer square roots and bounded Fermat factorization. For a² − n = b², the factors are p = a − b and q = a + b. Given the lab’s prime factors, φ(n) = (p − 1)(q − 1), and d is the modular inverse of e modulo φ(n).

| Validation | Observed result |
| --- | --- |
| RSA modulus length | 128 bits |
| Absolute factor difference | 24 |
| Fermat iterations | 1 |
| Factor product p × q = n | True |
| Modular inverse check | True |
| RSA round-trip for test message 42 | PASSED |
| Recorded script elapsed time | 0.000204 seconds (0.204 ms) |

Finding: small modulus size and closely spaced primes made this RSA key readily factorable. The recovered private exponent was validated mathematically before use. The test was a textbook RSA round-trip, not a production cryptographic assurance test.

The script was prepared with AI assistance and executed in the lab by the author. The repository copy reproduces the lab algorithm without hardcoded key parameters; comments and a docstring have been cleaned up. It is educational recovery tooling, not a general decryptor.

![Evidence 09: Observed recovery: factorization and inverse verified, factor difference 24, one iteration, round-trip PASSED, elapsed 0.000204 s. Key material masked.](screenshots/09_key_recovery_validation.webp)

*Evidence 09. Observed recovery: factorization and inverse verified, factor difference 24, one iteration, round-trip PASSED, elapsed 0.000204 s. Key material masked.*

![Evidence 06: Recovery script in nano: bounded Fermat factorization and private-exponent calculation.](screenshots/06_recovery_script_part1.webp)

*Evidence 06. Recovery script in nano: bounded Fermat factorization and private-exponent calculation.*

![Evidence 07: Recovery script in nano: modular inverse and known-message round-trip validation.](screenshots/07_recovery_script_part2.webp)

*Evidence 07. Recovery script in nano: modular inverse and known-message round-trip validation.*

<details>
<summary>Recovery script (Python)</summary>

```python
#!/usr/bin/env python3
"""Educational recovery of a deliberately weak RSA key in an authorized lab.
No challenge-specific key material is embedded. Not production cryptography.
"""
from math import isqrt, gcd
from time import perf_counter

n = int(input("RSA modulus (n): "))
e = int(input("Public exponent (e): "))

print(f"\n[+] RSA modulus size: {n.bit_length()} bits")
start = perf_counter()
a = isqrt(n)
if a * a < n:
    a += 1

for iteration in range(1, 1_000_001):
    b_squared = a * a - n
    b = isqrt(b_squared)
    if b * b == b_squared:
        p = a - b
        q = a + b
        if p > 1 and p * q == n:
            break
    a += 1
else:
    raise RuntimeError("Factorization limit reached")

print(f"[+] Factor p: {p}")
print(f"[+] Factor q: {q}")
print(f"[+] Factorization verified: {p * q == n}")
print(f"[+] Factor difference: {abs(p - q)}")
print(f"[+] Iterations: {iteration}")

phi = (p - 1) * (q - 1)
assert gcd(e, phi) == 1

d = pow(e, -1, phi)
print(f"[+] Euler totient: {phi}")
print(f"[+] Private exponent (d): {d}")
print(f"[+] Inverse verified: {(e * d) % phi == 1}")

message = 42
ciphertext = pow(message, e, n)
recovered = pow(ciphertext, d, n)
assert recovered == message
print("[+] RSA round-trip validation: PASSED")
print(f"[+] Elapsed time: {perf_counter() - start:.6f} seconds")
```

</details>

[Script source](scripts/rsa_recovery.py)

## 4. Restoration and post-recovery verification

The recovered private exponent was entered into the lab’s decryption interface, which reported “Files decrypted successfully!” Both restored .docx files appeared at approximately 37 KB and were identified as Microsoft Word 2007+.

| Recovered file | Validation |
| --- | --- |
| school_report.docx | File type recognized; SHA-256 recorded; unzip -t passed |
| student_grades.docx | File type recognized; SHA-256 recorded; unzip -t passed; opened read-only in LibreOffice |

Result: two of two identified documents restored, with no ZIP errors. The recovered grades document contained the challenge flag and the room reached 100% completion. ZIP/CRC checks establish container-level integrity; without original plaintext hashes, bit-for-bit equivalence cannot be established.

![Evidence 10: Lab decryption interface reports successful file decryption. Payment address masked.](screenshots/10_decryption_success.webp)

*Evidence 10. Lab decryption interface reports successful file decryption. Payment address masked.*

![Evidence 11: Both restored files identified as Microsoft Word 2007+; SHA-256 hashes recorded and both ZIP tests report no errors.](screenshots/11_document_integrity_validation.webp)

*Evidence 11. Both restored files identified as Microsoft Word 2007+; SHA-256 hashes recorded and both ZIP tests report no errors.*

![Evidence 12: Recovered student grades document opens read-only in LibreOffice Writer. Student records and both flag occurrences masked.](screenshots/12_recovered_document.webp)

*Evidence 12. Recovered student grades document opens read-only in LibreOffice Writer. Student records and both flag occurrences masked.*

![Evidence 13: TryHackMe confirms 100% room completion.](screenshots/13_room_completion.webp)

*Evidence 13. TryHackMe confirms 100% room completion.*

## 5. Root cause and business risk

| Finding | Evidence and implications |
| --- | --- |
| Cryptographic weakness — confirmed | 128-bit modulus and prime difference of 24 allowed immediate factorization. This explains recoverability, not the original compromise. |
| Residual debug artifacts — confirmed | Public RSA parameters and a file named encrypted_aes_key.bin were available under /tmp. Public parameters are not normally confidential; their combination with weak key generation enabled the recovery analysis. |
| Original incident cause — unknown | No process tree, initial-access evidence, persistence artifacts or threat-intelligence attribution was collected. |

The demonstrated impact is loss and recovery of availability for two school documents. Potential production consequences include operational disruption, missed reporting deadlines, restoration costs, and reputational harm. Access to or exfiltration of student records by the attacker was not proven.

## 6. SOC detection and response

| Use case | Telemetry and proposed detection |
| --- | --- |
| Mass encryption | EDR/file audit events: rapid writes, renames or creation of .enc files across multiple documents by the same process. |
| Ransomware artifacts | EDR process and file telemetry: unexpected ransom-note creation, unusual temporary-file artifacts or document changes correlated in time. |
| Incident scope | Correlate process ancestry, user identity, host, timestamps, file paths and hashes across endpoints; investigate network activity and possible exfiltration separately. |

In production: isolate affected systems, preserve volatile and disk evidence where practical, contain the threat, identify the execution chain and scope, and restore only to a clean environment. Tune alert thresholds against legitimate bulk document operations. These are proposed detection and response activities; no live SOC rules or alerts were tested.

## 7. Corrective controls and retest criteria

| Priority / owner | Recommended control | Validation criterion |
| --- | --- | --- |
| P1 / Incident response | Contain affected systems and preserve evidence; identify and eradicate the confirmed threat. | Scope documented; evidence integrity recorded; no recurrence on monitored systems. |
| P1 / IT operations | Maintain immutable or offline backups and tested recovery procedures. | Restore representative documents in isolation and verify known-good hashes and recovery objectives. |
| P2 / Security engineering | Apply least privilege, application allowlisting, endpoint monitoring, patch management and segmentation. | Simulated unauthorized mass file modifications are blocked or generate actionable alerts. |
| P2 / Application security | For legitimate applications, use vetted cryptographic libraries, policy-approved RSA key sizes and secure prime generation; remove unnecessary debug artifacts. | Cryptographic configuration and release reviews reject weak keys and unauthorized sensitive debug output. |

Framework alignment: MITRE ATT&CK T1486 (observed simulated impact); NIST CSF 2.0 DE.CM (monitoring), RS.MI (mitigation), RC.RP (recovery plan execution). Control mapping is illustrative, not an assessment of organizational compliance.

## 8. Limitations and references

Results are specific to the deliberately weak lab key. The script is bounded and is not a general recovery tool for modern RSA or unrelated ransomware. No initial access, malware persistence, exfiltration, production logging, or actual remediation implementation was assessed. All 13 supplied captures are included; crops and opaque masks remove challenge key material, the flag and student data. The original screenshots remain unchanged.

[TryHackMe DarkMatter](https://tryhackme.com/room/hfb1darkmatter) · [MITRE ATT&CK T1486](https://attack.mitre.org/techniques/T1486/) · [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework) · [CISA StopRansomware Guide](https://www.cisa.gov/stopransomware/ransomware-guide)
