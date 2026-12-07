# Web Application Authentication Security Assessment

**Enumeration & Brute Force | TryHackMe**  
Ilya Reish | December 7, 2026 | Authorized isolated lab

## Scope & methodology

Authorized assessment of VulnApp in an isolated TryHackMe environment on December 7, 2026. Manual HTTP analysis and controlled automation confirmed four authentication weaknesses, including administrative account takeover through insecure recovery and separate access to a Basic Authentication-protected resource.

Verified target availability, compared login outcomes, evaluated recovery-token security, and independently validated Basic Authentication access. Tools: Burp Suite, lab-provided Python script, Crunch, Hydra, SecLists and Linux CLI. Apache/PHP was observed via application paths and response headers.

**Environment evidence (2 captures)**

![ICMP connectivity and HTTP 200 availability check.](screenshots/01_lab_envoronment_hosts_configuration.webp)

*Evidence 01 — ICMP connectivity and HTTP 200 availability check.*

![VulnApp landing page identifies the three authentication test surfaces.](screenshots/02_target_application_landing.webp)

*Evidence 02 — VulnApp landing page identifies the three authentication test surfaces.*

F-01 · Medium · Confirmed

## Account enumeration via verbose errors

**Observed result:** Nonexistent accounts and existing accounts with incorrect passwords produced distinct application messages despite both returning HTTP 200. Lab-provided Python automation identified one candidate, manually verified in Repeater.

**Root cause:** Externally visible account validation results; observed automation was not effectively prevented.

**Business impact:** Enables targeted phishing and credential attacks; exposes account membership.

**Detection:** Monitor application-level failures across many distinct account identifiers per source or session. HTTP status alone misses these events.

**Corrective controls:** Normalize failure messages, response characteristics and timing; apply adaptive request limits and log internal outcomes.

**Retest criteria:** Known and unknown accounts return indistinguishable failures; repeated probes are restricted and logged.

Control mapping: CWE-204; NIST CSF PR.AA, DE.CM

![Repeater reproduces the invalid-account response (HTTP 200).](screenshots/06_burp_http_response.webp)

*Evidence 06 — Repeater reproduces the invalid-account response (HTTP 200).*

![Manual verification returns Invalid password instead of Email does not exist; HTTP 200 remains unchanged.](screenshots/09_valid_email_verification.webp)

*Evidence 09 — Manual verification returns Invalid password instead of Email does not exist; HTTP 200 remains unchanged.*

**Additional evidence (5 captures)**

![Login UI reveals that the submitted email does not exist.](screenshots/04_verbose_login.webp)

*Evidence 04 — Login UI reveals that the submitted email does not exist.*

![Duplicate of the preceding login UI capture (retained for inventory completeness).](screenshots/05_invalid_email.webp)

*Evidence 05 — Duplicate of the preceding login UI capture (retained for inventory completeness).*

![Proxy history confirms HTTP 200 with an application-level invalid-account response.](screenshots/06_burp_http_request.webp)

*Evidence 06 — Proxy history confirms HTTP 200 with an application-level invalid-account response.*

![Lab-provided Python automation examined in the AttackBox editor; not original authored tooling.](screenshots/07_enumeration_script.webp)

*Evidence 07 — Lab-provided Python automation examined in the AttackBox editor; not original authored tooling.*

![Enumeration run reports a candidate account; all candidate identifiers are masked.](screenshots/08_enumeration_results.webp)

*Evidence 08 — Enumeration run reports a candidate account; all candidate identifiers are masked.*

F-02 · High · Confirmed

## Insecure password recovery

**Observed result:** A bounded 101-candidate reset-token test produced an anomalous HTTP 200 response (1,127 bytes versus 1,068 bytes for comparison failures). The response disclosed a new administrative password; successful login and dashboard access confirmed account takeover.

**Root cause:** Low-entropy recovery tokens, ineffective attempt restrictions in the test, and password disclosure in the response.

**Business impact:** Unauthorized privileged access, data modification or disclosure, and disruption of the legitimate account owner.

**Detection:** Correlate repeated invalid recovery validations with a successful reset and subsequent privileged login.

**Corrective controls:** Use high-entropy cryptographically generated, account-bound, single-use expiring tokens; restrict validation attempts; require stronger privileged recovery verification; never return passwords; notify owners and revoke sessions as appropriate.

**Retest criteria:** Repeated invalid validations are restricted; expired and reused tokens are rejected; reset responses reveal no credentials.

Control mapping: CWE-640; CWE-307; NIST CSF PR.AA, DE.AE

![Reset validation anomaly: HTTP 200 response measured 1,127 bytes versus 1,068-byte comparison responses; successful response exposed a new password (masked).](screenshots/13_token_analysis_results.webp)

*Evidence 13 — Reset validation anomaly: HTTP 200 response measured 1,127 bytes versus 1,068-byte comparison responses; successful response exposed a new password (masked).*

![Browser confirms access to the administrative dashboard; challenge flag masked.](screenshots/15_authentication_dashboard.webp)

*Evidence 15 — Browser confirms access to the administrative dashboard; challenge flag masked.*

**Additional evidence (5 captures)**

![Password recovery workflow displays a reset-link confirmation.](screenshots/10_password_reset_request.webp)

*Evidence 10 — Password recovery workflow displays a reset-link confirmation.*

![Controlled lab token dataset generation reports 101 candidates.](screenshots/11_token_wordlist.webp)

*Evidence 11 — Controlled lab token dataset generation reports 101 candidates.*

![Intruder configuration shows the bounded 101-candidate lab test.](screenshots/12_intruder_token_configuration.webp)

*Evidence 12 — Intruder configuration shows the bounded 101-candidate lab test.*

![Authentication response records a successful login with administrative status.](screenshots/14_password_reset_form-0.webp)

*Evidence 14 — Authentication response records a successful login with administrative status.*

![Dashboard HTTP response confirms administrative access; flag masked.](screenshots/14_password_reset_form.webp)

*Evidence 14 — Dashboard HTTP response confirms administrative access; flag masked.*

F-03 · High · Confirmed

## Weak credentials and ineffective guessing resistance

**Observed result:** Basic Authentication testing returned a successful HTTP 200 (224 bytes) among HTTP 401 responses (724 bytes). Browser access and an independent Hydra run corroborated the credential weakness.

**Root cause:** A common administrative password was accepted; repeated guesses were not effectively restricted in the observed test.

**Business impact:** Unauthorized access to protected application resources; further impact depends on the account’s privileges.

**Detection:** Correlate repeated authentication failures with successful access, especially for privileged identities.

**Corrective controls:** Block common and compromised passwords, implement adaptive throttling, enforce MFA through a modern authentication or access gateway, and restrict administrative interfaces.

**Retest criteria:** Weak passwords are rejected at provisioning; repeated failures trigger restrictions and audit events.

Control mapping: CWE-521; CWE-307; MITRE ATT&CK T1110.001; NIST CSF PR.AA

![Successful response (HTTP 200; 224 bytes) among HTTP 401 responses (724 bytes). All encoded candidate credentials masked.](screenshots/20_intruder_password_results.webp)

*Evidence 20 — Successful response (HTTP 200; 224 bytes) among HTTP 401 responses (724 bytes). All encoded candidate credentials masked.*

![Hydra independently reports one valid credential pair; credential values masked.](screenshots/22_hydra_results.webp)

*Evidence 22 — Hydra independently reports one valid credential pair; credential values masked.*

**Additional evidence (8 captures)**

![Browser requests HTTP Basic Authentication credentials and warns that the connection is not private.](screenshots/16_basic_authentication.webp)

*Evidence 16 — Browser requests HTTP Basic Authentication credentials and warns that the connection is not private.*

![Authorization header encoding inspected in Burp; credential and cookie values masked.](screenshots/18_intruder_password_configuration-1.webp)

*Evidence 18 — Authorization header encoding inspected in Burp; credential and cookie values masked.*

![Controlled credential test configuration shows 499 candidate requests.](screenshots/18_intruder_password_configuration-2.webp)

*Evidence 18 — Controlled credential test configuration shows 499 candidate requests.*

![Credential representation uses Base64 encoding, not encryption.](screenshots/18_intruder_password_configuration-3.webp)

*Evidence 18 — Credential representation uses Base64 encoding, not encryption.*

![Final configuration evidence for the controlled Basic Authentication test.](screenshots/18_intruder_password_configuration-4.webp)

*Evidence 18 — Final configuration evidence for the controlled Basic Authentication test.*

![Payload-processing configuration confirms that the test matched the protocol encoding.](screenshots/19_payload_processing_rules.webp)

*Evidence 19 — Payload-processing configuration confirms that the test matched the protocol encoding.*

![Independent inspection of the successful request confirms its decoded credential representation; secret masked.](screenshots/20_intruder_password_results-1.webp)

*Evidence 20 — Independent inspection of the successful request confirms its decoded credential representation; secret masked.*

![Protected resource reached in the browser; challenge flag masked.](screenshots/21_basic_auth_dashboard.webp)

*Evidence 21 — Protected resource reached in the browser; challenge flag masked.*

F-04 · High · Confirmed

## Cleartext authentication transport

**Observed result:** Burp captured authentication requests and session identifiers over HTTP. Basic Authentication uses Base64 encoding, which provides no confidentiality.

**Root cause:** Authentication transactions did not require TLS in the observed environment.

**Business impact:** An on-path adversary could capture credentials or session secrets, resulting in account or session compromise. Interception by a third party was not tested.

**Detection:** Identify authentication endpoints accepting cleartext traffic using reverse proxy or network metadata; do not log secret header values.

**Corrective controls:** Enforce HTTPS before credentials or cookies are sent; use HSTS where appropriate, secure cookie attributes, and TLS configuration testing.

**Retest criteria:** No authentication transaction or session secret is transmitted over HTTP.

Control mapping: CWE-319; NIST CSF PR.DS

![Basic Authentication request over HTTP and HTTP 401 response; authorization and session values masked.](screenshots/17_authorization_header.webp)

*Evidence 17 — Basic Authentication request over HTTP and HTTP 401 response; authorization and session values masked.*

## Detection and remediation priorities

| Priority / owner | Action | Validation signal |
| --- | --- | --- |
| P1 / Application security | Secure privileged recovery | Invalid token attempts restricted; no credential disclosure |
| P1 / IAM | Replace weak privileged credentials; enforce MFA | Weak credentials rejected; guessing protections active |
| P1 / Platform | Enforce encrypted transport | No authentication data transmitted over HTTP |
| P2 / Development | Normalize errors and throttle enumeration | Consistent public failures; abuse events generated |
| P2 / SOC | Correlate authentication and recovery outcomes | Alerts tested with simulated failures and successes |

Telemetry: timestamp, request ID, source, privacy-preserving account identifier, endpoint, auth/recovery outcome, privilege classification, TLS status and rate-limit decision. Never log passwords, tokens, raw Authorization values or session secrets. Tune thresholds to baseline traffic; investigate abnormal successful privileged access, revoke affected sessions and review subsequent actions.

## Completion & limitations

Qualitative ratings reflect plausible production exposure, not formal CVSS scores. The three lab scenarios were independent. Server configuration, token expiration and reuse, production logs and corrective control effectiveness were not tested. All seven tasks were completed, including OSINT; no specific OSINT result is evidenced.

Evidence: 28 uploaded files, including one exact duplicate (04/05); 27 unique captures. Crops and opaque redactions preserve relevant results while excluding secrets and instructional content. Supplementary captures are expandable within their corresponding findings.

![TryHackMe records 100% completion of all seven room tasks.](screenshots/23_room_completion.webp)

*Evidence 23 — TryHackMe records 100% completion of all seven room tasks.*

## References

[OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html) · [OWASP Forgot Password Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html) · [MITRE ATT&CK T1110.001](https://attack.mitre.org/techniques/T1110/001/) · [CWE](https://cwe.mitre.org/) · [NIST CSF 2.0](https://www.nist.gov/cyberframework) · [RFC 7617](https://www.rfc-editor.org/rfc/rfc7617)

Technical report · Educational lab · Evidence and proposed controls, not a production audit.
