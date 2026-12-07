# Web Application Authentication Security Assessment

**Enumeration & Brute Force | TryHackMe**  
Ilya Reish | December 7, 2026 | Authorized isolated lab

## Executive summary

Authorized assessment of VulnApp in an isolated TryHackMe environment on December 7, 2026. Manual HTTP analysis and controlled automation confirmed four authentication weaknesses, including administrative account takeover through insecure recovery and separate access to a Basic Authentication-protected resource.

Tools: Burp Suite (Proxy, Repeater, Intruder), Python, Crunch, Hydra, SecLists and Linux CLI.

F-01 · Medium

## Account enumeration via verbose errors

Differential login messages disclosed account existence; one candidate was manually verified.

**Root cause:** Verbose responses and ineffective enumeration resistance. **Business impact:** Targeted phishing and credential attacks.

**Detection:** Multiple failed logins across distinct identities. **Controls:** Uniform failures and adaptive throttling.

![Repeater reproduces the invalid-account response (HTTP 200).](screenshots/06_burp_http_response.webp)

*Evidence 06 — Repeater reproduces the invalid-account response (HTTP 200).*

![Manual verification returns Invalid password instead of Email does not exist; HTTP 200 remains unchanged.](screenshots/09_valid_email_verification.webp)

*Evidence 09 — Manual verification returns Invalid password instead of Email does not exist; HTTP 200 remains unchanged.*

F-02 · High

## Insecure password recovery

Low-entropy reset tokens and a password-disclosing response enabled administrative takeover.

**Root cause:** Weak recovery design and insufficient restrictions. **Business impact:** Privileged access and potential data loss or disruption.

**Detection:** Repeated invalid recovery validations followed by reset and admin login. **Controls:** Secure single-use expiring tokens, attempt limits, no password disclosure.

![Browser confirms access to the administrative dashboard; challenge flag masked.](screenshots/15_authentication_dashboard.webp)

*Evidence 15 — Browser confirms access to the administrative dashboard; challenge flag masked.*

F-03 · High

## Weak credentials and ineffective guessing resistance

A common password granted access; Burp and Hydra independently validated the weakness.

**Root cause:** Weak credentials and inadequate guessing resistance. **Business impact:** Unauthorized protected-resource access.

**Detection:** Repeated 401 responses followed by 200; correlate actual auth outcome. **Controls:** Password blocklist, adaptive throttling, MFA-enabled access gateway.

![Successful response (HTTP 200; 224 bytes) among HTTP 401 responses (724 bytes). All encoded candidate credentials masked.](screenshots/20_intruder_password_results.webp)

*Evidence 20 — Successful response (HTTP 200; 224 bytes) among HTTP 401 responses (724 bytes). All encoded candidate credentials masked.*

F-04 · High

## Cleartext authentication transport

Credentials and session identifiers traveled over HTTP.

**Root cause:** No enforced TLS for authentication. **Business impact:** Potential on-path interception and session compromise.

**Detection:** Cleartext authentication endpoints in network/proxy telemetry. **Controls:** HTTPS enforcement, HSTS and secure cookie settings.

![Basic Authentication request over HTTP and HTTP 401 response; authorization and session values masked.](screenshots/17_authorization_header.webp)

*Evidence 17 — Basic Authentication request over HTTP and HTTP 401 response; authorization and session values masked.*

## Outcome

Prioritize secure recovery, privileged credential protection and encrypted transport; improve enumeration resistance and centralize application authentication events. This assessment demonstrates vulnerability validation, root cause analysis, security monitoring design and risk-based remediation.

![TryHackMe records 100% completion of all seven room tasks.](screenshots/23_room_completion.webp)

*Evidence 23 — TryHackMe records 100% completion of all seven room tasks.*

Risk ratings are qualitative. Production impact and detection recommendations are hypothetical; all testing was confined to the lab. Evidence is cropped and irreversibly redacted.

Portfolio overview · Selected evidence; full inventory in Technical Report.
