# Unwrap the Evidence — Overview

**Ilya Reish | TryHackMe | December 17, 2026 (local date) | 100% completed**

> Authorized training only. Evidence relates to a fictional, isolated lab scenario.

## Executive summary

Completed a guided digital-forensics investigation in a controlled TryHackMe environment. Recovered a deliberately corrupted image, examined its embedded metadata, identified concealed archive content, and recovered an investigative note. The work illustrates how multiple independent artifact observations can support incident triage without executing unknown content or contacting suspected infrastructure.

## Lab profile

| Attribute | Details |
| --- | --- |
| Environment | TryHackMe; isolated Ubuntu Linux training VM |
| Primary artifact | Extensionless grid_dump, 600,898 bytes |
| Tools observed | file, xxd, hexedit, ExifTool, strings, Binwalk, unzip, image viewer and mapping service |
| Outcome | 100% room completion; artifact recovery and embedded data analysis |
| Evidence | 14 unmasked native-resolution PNGs derived from supplied WEBP captures |

## Key findings

| Investigation area | Outcome | Evidence |
| --- | --- | --- |
| File identification and repair | An extensionless, initially unrecognized artifact was restored to a readable JPEG. | 01–04 |
| Metadata and correlation | Extracted original-date and GPS metadata; mapped the location to central London. | 05–07 |
| Hidden-data analysis | Identified an encrypted ZIP embedded within the image and recovered its text content. | 08–13 |
| Training completion | Room verified as 100% complete. | 14 |

## Defensive recommendations

A legitimate-looking image can contain anomalous trailing data, and a broken signature can defeat superficial file identification. In production, file-type verification, nested-content inspection, safe forensic handling and correlation with endpoint/network telemetry can improve detection. Metadata and recovered notes provide leads, not proof of identity, location or active command-and-control.

This case is based on screenshots from a guided training exercise, not an independently acquired forensic disk image. SHA-256 hashes in the package cover all 14 supplied screenshot sources and their PNG derivatives only. Evidence preservation, cryptographic hashes for the lab artifact itself, and independent validation of the simulated infrastructure claims were not documented.

## Selected evidence

Selected images retain their full original pixel dimensions. The identifiers match the complete technical register; numbering gaps are intentional because this overview is selective.

### Figure 01 — Initial identification and damaged header

![Evidence 01: Initial identification and damaged header](evidence/01-corrupted-file-inspection.png)

Initial file identification returned generic data. The hexadecimal inspection showed zeroed opening bytes alongside surviving JFIF and Exif markers.

### Figure 03 — File type validation

![Evidence 03: File type validation](evidence/03-repaired-file-validation.png)

The same extensionless object is now recognized as a 1200 × 924 JPEG with JFIF and EXIF structures.

### Figure 04 — Recovered image inspection

![Evidence 04: Recovered image inspection](evidence/04-recovered-image.png)

The image viewer successfully renders the simulated power-grid illustration and its operation label.

### Figure 07 — Geolocation correlation

![Evidence 07: Geolocation correlation](evidence/07-location-correlation.png)

Map lookup places the supplied coordinates in central London, near Trafalgar Square.

### Figure 10 — Embedded archive detection

![Evidence 10: Embedded archive detection](evidence/10-embedded-archive-detection.png)

Signature scan distinguishes the JPEG, normal TIFF/EXIF data and a separately embedded encrypted ZIP archive.

### Figure 13 — Recovered investigative note

![Evidence 13: Recovered investigative note](evidence/13-recovered-note.png)

Directory listing and note inspection confirm a recovered 75-byte text file containing a simulated infrastructure indicator and operational clue.

### Figure 14 — Room completion

![Evidence 14: Room completion](evidence/14-room-completion.png)

TryHackMe displays the room completion status at 100%.

## Skills demonstrated

- File signature validation and hexadecimal analysis.
- EXIF inspection, metadata interpretation and geographic correlation.
- Printable-string analysis and embedded-file signature identification.
- Controlled archive recovery, evidence-based reporting and incident triage.

## References

Lab: [TryHackMe — Unwrap the Evidence](https://tryhackme.com/room/digitalforensics-aoc2026-0hl4xr6ed8). Authorized guided exercise; all scenario indicators are training artifacts. See the complete Technical Report and evidence manifest for the full record.
