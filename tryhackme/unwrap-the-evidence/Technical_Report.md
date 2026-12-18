# Unwrap the Evidence — Technical Report

**Ilya Reish | TryHackMe | December 17, 2026 (local date) | 100% completed**

> Authorized training only. Evidence relates to a fictional, isolated lab scenario.

## 1. Executive summary

The exercise involved an extensionless file, named grid_dump, associated with a fictional power-grid disruption. The objective was to establish its true type, recover accessible content, identify metadata and embedded data, and document investigative leads using a Linux lab VM. No third-party system was targeted, no code execution or contact with the purported command-and-control server was demonstrated, and no real grid operations were performed.

The exercise verified a readable JPEG after header repair, extracted metadata leads, confirmed an encrypted embedded archive, and recovered a simulated investigative note. The final completion screen records 100% room completion.

## 2. Scope and constraints

| Case attribute | Recorded value |
| --- | --- |
| Analyst | Ilya Reish |
| Platform | TryHackMe — Unwrap the Evidence |
| Completion date | 17 December 2026 (user local date; lab VM captures display Dec 18) |
| Environment | Ubuntu training VM; MATE desktop |
| Primary artifact | grid_dump; 600,898 bytes as displayed |
| Evidence supplied | 14 screenshots; source WEBP, derived PNG |
| Outcome | 100% room completion (14) |

Only the supplied screenshots were available. The original and repaired artifact bytes, acquisition log, original-note bytes, and independent corroborating telemetry were not supplied. The case does not establish a real-world outage, attacker identity, or active malicious infrastructure.

## 3. Assessment methodology and observations

### Investigative hypotheses

| Hypothesis | Assessment | Supporting evidence |
| --- | --- | --- |
| H1: Generic file classification results from a damaged signature rather than total loss of content. | Supported: the JFIF/EXIF markers survive, and the file is recognized and rendered after repair. | 01–04 |
| H2: Embedded metadata provides temporal and geographic leads. | Supported as metadata claims; authenticity is unverified. | 05–07 |
| H3: The repaired artifact contains separate concealed data. | Supported: text fragments and signature scan identify an encrypted ZIP; extraction yields a text file. | 08–13 |
| H4: The recovered note proves a real incident or an active malicious server. | Not established; the note is a simulated lab narrative, not independently corroborated telemetry. | 13 |

### 3.1 Initial triage and header recovery

The directory listing recorded grid_dump at 600,898 bytes. Initial file identification produced a generic data result; that classification alone would not prove malicious tampering. Hexadecimal inspection revealed an opening sequence of 00 00 00 E0 followed by JFIF and Exif identifiers, consistent with a damaged JPEG signature. The lab analyst restored FF D8 FF using a hex editor and validated the result with file identification. The viewer then rendered the image successfully, showing a fictional power-grid illustration labeled OPERATION-BLACKOUT.

Observed utilities: file, xxd, hexedit, and the local image viewer. The repaired file is reported as JFIF 1.01, baseline JPEG, 8-bit precision, 1200 × 924, three components, with EXIF data. Validation of the successful render is stronger than file-type classification alone. It does not authenticate the image or prove that no other bytes changed.

Supporting evidence: 01–04.

### 3.2 Metadata extraction and location correlation

ExifTool reported Date/Time Original as 2026:12:15 03:47:22. The GPS values were 51°30′26.64″ N, 0°7′40.08″ W, corresponding to 51.507400, −0.127800 in decimal degrees. Map lookup of the rounded DMS coordinates placed the associated point in central London near Trafalgar Square. The small difference visible on the map (51.507389, −0.127806) is consistent with rounding the DMS values to one decimal place before lookup.

The timestamp has no verified UTC offset in the supplied results. EXIF fields can be modified, copied or fabricated; they do not prove capture time, an individual’s presence, or attacker identity. In a real case, compare the metadata with trusted acquisition timestamps, available device records and other independent evidence.

Supporting evidence: 05–07.

### 3.3 Printable strings and embedded data identification

The printable-string output exposed references to orders.txt and a readable lab credential clue. Such fragments are useful investigative leads, but do not by themselves establish that a separate recoverable file exists. Signature scanning with Binwalk corroborated the embedded ZIP structure and distinguished it from the legitimate TIFF structure used by EXIF metadata.

| Offset (decimal) | Offset (hex) | Reported structure |
| --- | --- | --- |
| 0 | 0x0 | JPEG / JFIF 1.01 |
| 30 | 0x1E | Big-endian TIFF data within EXIF |
| 600,587 | 0x92A0B | Encrypted ZIP archive; orders.txt, reported compressed size 86 bytes, uncompressed size 75 bytes |
| 600,837 | 0x92B05 | ZIP end-of-archive record; reported footer length 22 bytes |

The scan establishes that data structurally consistent with a ZIP was present inside the artifact. The record does not demonstrate pixel-level steganography; rather, the evidence is consistent with a distinct archive embedded near the end of an otherwise renderable JPEG.

Supporting evidence: 08–10.

### 3.4 Controlled archive recovery and note review

An initial archive-open attempt produced an incorrect-password result and a warning about 600,587 extra bytes. A subsequent authorized attempt with the recovered training credential successfully inflated orders.txt. Directory listing showed the extracted file at 75 bytes. These observations corroborate the archive location and recoverability, rather than relying solely on signature detection.

The recovered note referenced a simulated private-address command-and-control server, 10.10.13[.]37, and an operational clue related to the fictional grid-lockout scenario. The address is a lab indicator only: no network connection, reachability test, traffic analysis, compromise confirmation, or operational intervention is evidenced. The credential is not repeated in report prose; the user-requested unmasked lab screenshots retain it as captured.

Supporting evidence: 11–13.

## 4. Findings and risk analysis

| Finding | Implication | Suggested defensive action |
| --- | --- | --- |
| F-01 — Damaged file signature | Filename or extension checks alone can misclassify an artifact. | Validate content structure, quarantine suspicious unrecognized files and safely inspect them. |
| F-02 — Embedded location and timestamp | Metadata may expose investigative or privacy-relevant information; it remains untrusted. | Corroborate time/location with independent sources; sanitize metadata before sharing sensitive media. |
| F-03 — Embedded encrypted archive | Content inspection based only on expected media type can miss additional content. | Inspect for nested or trailing structures and flag anomalous encrypted content for controlled analyst review. |
| F-04 — Plaintext credential clue | Secret material embedded in a container can undermine confidentiality. | Use proper credential management; avoid embedding secrets and monitor for exposure. |
| F-05 — Recovered scenario indicator | An artifact can contain investigative leads that require enrichment. | Record indicators with provenance; validate against authorized telemetry before escalation. |

## 5. SOC detection and investigation opportunities

For SOC and DFIR workflows, this case demonstrates structured hypothesis testing, evidence-backed classification, interpretation of metadata, recognition of hidden file structures, and careful separation of observed indicators from unsupported conclusions. The exercise is introductory and guided; it demonstrates these techniques, rather than an independently conducted investigation or formal forensic certification.

- Inspect suspicious file-type mismatches and embedded or trailing content in isolated analysis environments.
- Treat metadata and scenario indicators as leads. Correlate them with trusted endpoint, network, and acquisition records.
- Escalate suspected credential exposure with provenance and avoid transferring unknown archive content into production workflows.

## 6. Prioritized corrective action plan

| Priority | Recommended action | Rationale |
| --- | --- | --- |
| 1 — Immediate | Preserve and hash the original file; isolate analysis and create a working copy. | Protect integrity and analyst safety before examining or editing evidence. |
| 2 — High | Strengthen file-type validation and nested-content inspection. | Reduce reliance on filename and extension checks. |
| 3 — High | Corroborate metadata and indicators against trusted telemetry. | Reduce false attribution and avoid action on unverified claims. |
| 4 — Ongoing | Improve credential handling and metadata hygiene. | Limit accidental disclosure in media and archives. |

## 7. Evidence handling and integrity

- The provided screenshots are the only source material; no original raw lab artifact, recovered note binary or acquisition log was supplied.
- The screenshots depict a repair to grid_dump via the same path; a preserved immutable original, pre-/post-repair artifact hashes and a working-copy procedure are not demonstrated. Do not represent this as formal chain of custody.
- The manifest includes SHA-256 for each supplied WEBP source and derived PNG; these hashes authenticate those screenshot bytes, not the underlying lab file.
- No crop, resizing, or masking was applied; PNG conversion preserves the decoded source pixels and native dimensions. The map screenshot contains account/browser UI and the terminal screenshots contain training-room answers. Review before public publication.
- For future cases, acquire read-only where practical, hash the original before changes, record provenance, create a forensic working copy, hash each derivative, and document tools and timestamps. Analyze unknown containers in an isolated environment with controlled extraction.

## 8. Evidence register

Evidence is presented in investigative order. Figure 14 verifies room completion. All figure numbers are identical to the corresponding PNG filenames and manifest identifiers; the overview uses the same numbers for its selected subset.

### Figure 01 — Initial identification and damaged header

![Evidence 01: Initial identification and damaged header](evidence/01-corrupted-file-inspection.png)

Initial file identification returned generic data. The hexadecimal inspection showed zeroed opening bytes alongside surviving JFIF and Exif markers.

### Figure 02 — JPEG signature restoration

![Evidence 02: JPEG signature restoration](evidence/02-jpeg-header-restoration.png)

Hex editor shows the corrected JPEG signature, FF D8 FF, with the save confirmation.

### Figure 03 — File type validation

![Evidence 03: File type validation](evidence/03-repaired-file-validation.png)

The same extensionless object is now recognized as a 1200 × 924 JPEG with JFIF and EXIF structures.

### Figure 04 — Recovered image inspection

![Evidence 04: Recovered image inspection](evidence/04-recovered-image.png)

The image viewer successfully renders the simulated power-grid illustration and its operation label.

### Figure 05 — EXIF timestamp and coordinates

![Evidence 05: EXIF timestamp and coordinates](evidence/05-exif-metadata.png)

EXIF inspection returns the original timestamp and geographic position embedded in the file.

### Figure 06 — Decimal coordinate output

![Evidence 06: Decimal coordinate output](evidence/06-decimal-gps.png)

ExifTool expresses latitude and longitude in decimal degrees, retaining north/west hemisphere indicators.

### Figure 07 — Geolocation correlation

![Evidence 07: Geolocation correlation](evidence/07-location-correlation.png)

Map lookup places the supplied coordinates in central London, near Trafalgar Square.

### Figure 08 — Printable string inspection

![Evidence 08: Printable string inspection](evidence/08-strings-inspection.png)

Directory listing shows the repaired artifact at 600,898 bytes; printable-string examination is initiated.

### Figure 09 — Embedded text clues

![Evidence 09: Embedded text clues](evidence/09-embedded-text-clues.png)

Readable fragments indicate a text file inside the artifact and a plaintext lab credential clue.

### Figure 10 — Embedded archive detection

![Evidence 10: Embedded archive detection](evidence/10-embedded-archive-detection.png)

Signature scan distinguishes the JPEG, normal TIFF/EXIF data and a separately embedded encrypted ZIP archive.

### Figure 11 — Archive password requirement

![Evidence 11: Archive password requirement](evidence/11-archive-password-required.png)

Initial extraction attempt fails because the archive requires the correct password; a leading extra-bytes warning is reported.

### Figure 12 — Successful archive recovery

![Evidence 12: Successful archive recovery](evidence/12-archive-extraction-success.png)

A subsequent extraction with the recovered lab credential succeeds and produces the embedded text file.

### Figure 13 — Recovered investigative note

![Evidence 13: Recovered investigative note](evidence/13-recovered-note.png)

Directory listing and note inspection confirm a recovered 75-byte text file containing a simulated infrastructure indicator and operational clue.

### Figure 14 — Room completion

![Evidence 14: Room completion](evidence/14-room-completion.png)

TryHackMe displays the room completion status at 100%.

## 9. Lessons learned

- A generic file classification is an observation, not proof of deliberate tampering. Surviving format markers and successful rendering support the recovery conclusion.
- A signature scan can identify separate embedded structures; successful recovery provides independent corroboration. A nested archive is not necessarily pixel-level steganography.
- EXIF metadata and recovered notes require independent verification.
- A screenshot manifest establishes screenshot integrity only; production forensic evidence requires original acquisition and preservation records.

## 10. References

[TryHackMe — Unwrap the Evidence](https://tryhackme.com/room/digitalforensics-aoc2026-0hl4xr6ed8). Source of lab scenario. Findings and reported output are based on the supplied analyst screenshots; no external system verification was performed.
