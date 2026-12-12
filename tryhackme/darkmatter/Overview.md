# Ransomware Incident Response & Cryptographic Key Recovery

**Portfolio Overview**  
Ilya Reish | DarkMatter · TryHackMe | December 11–12, 2026 (December 12 UTC)

**Status:** Completed | **Recovery:** 2/2 documents | **Room:** 100%

## Executive summary

Recovered two ransomware-encrypted school documents in an authorized TryHackMe lab. The assessment identified a 128-bit RSA modulus and exceptionally close prime factors, reconstructed the private exponent with a Python recovery script, and validated successful restoration without ransom payment.

Tools: Ubuntu terminal, Python 3.12.3, SHA-256, file, unzip and LibreOffice Writer.

![Evidence 01: Initial desktop: two encrypted documents and a ransomware note. The separate color-management authentication prompt is unrelated per the room brief.](screenshots/01_ransomware_notification.webp)

*Evidence 01. Initial desktop: two encrypted documents and a ransomware note. The separate color-management authentication prompt is unrelated per the room brief.*

![Evidence 02: Initial file inventory, UTC timestamp and SHA-256 hashes of both encrypted documents. File-type signatures are heuristic, not proof of the encryption algorithm.](screenshots/02_encrypted_file_inventory.webp)

*Evidence 02. Initial file inventory, UTC timestamp and SHA-256 hashes of both encrypted documents. File-type signatures are heuristic, not proof of the encryption algorithm.*

## Technical finding — weak RSA implementation

Root cause of recoverability: a 128-bit RSA modulus with prime factors only 24 apart, combined with accessible debugging artifacts in /tmp. Fermat factorization succeeded in one iteration; the inverse and RSA round-trip checks passed. Recorded execution time was 0.000204 seconds.

The public exponent was 65537; its value was not the weakness. Public-key disclosure is normal for RSA, but the weak modulus made the private exponent recoverable. Initial ransomware access and execution causes remain unknown.

![Evidence 05: Python 3.12.3 confirms a 128-bit RSA modulus; challenge-specific value masked.](screenshots/05_rsa_modulus_analysis.webp)

*Evidence 05. Python 3.12.3 confirms a 128-bit RSA modulus; challenge-specific value masked.*

![Evidence 09: Observed recovery: factorization and inverse verified, factor difference 24, one iteration, round-trip PASSED, elapsed 0.000204 s. Key material masked.](screenshots/09_key_recovery_validation.webp)

*Evidence 09. Observed recovery: factorization and inverse verified, factor difference 24, one iteration, round-trip PASSED, elapsed 0.000204 s. Key material masked.*

## Recovery and business impact

Both documents were restored using the lab’s decryption interface. File-type checks, new SHA-256 hashes and successful ZIP integrity tests supported recovery. The grades document opened in read-only mode.

In a real school, ransomware could interrupt access to educational records, delay operations and create recovery costs. Confidentiality loss or exfiltration was not demonstrated.

![Evidence 10: Lab decryption interface reports successful file decryption. Payment address masked.](screenshots/10_decryption_success.webp)

*Evidence 10. Lab decryption interface reports successful file decryption. Payment address masked.*

![Evidence 11: Both restored files identified as Microsoft Word 2007+; SHA-256 hashes recorded and both ZIP tests report no errors.](screenshots/11_document_integrity_validation.webp)

*Evidence 11. Both restored files identified as Microsoft Word 2007+; SHA-256 hashes recorded and both ZIP tests report no errors.*

## Detection and corrective controls

Detection: correlate rapid document modifications or new encrypted extensions with unusual process activity, ransom-note creation and suspicious temporary-file artifacts. Preserve endpoint telemetry before remediation.

Controls: isolate affected endpoints, preserve evidence, eradicate the confirmed threat, enforce least privilege and application controls, and test restoration from immutable or offline backups. Validate recovery in a clean environment before reconnecting.

MITRE ATT&CK: T1486 — Data Encrypted for Impact. NIST CSF 2.0: DE.CM, RS.MI, RC.RP (proposed alignment, not tested compliance).

![Evidence 13: TryHackMe confirms 100% room completion.](screenshots/13_room_completion.webp)

*Evidence 13. TryHackMe confirms 100% room completion.*

## Limitations

Authorized lab only. SHA-256 values were recorded from the encrypted and restored files; no pre-incident plaintext baseline or preserved forensic disk image was available. No malware reverse engineering, initial-access attribution, or production detection validation was performed.
