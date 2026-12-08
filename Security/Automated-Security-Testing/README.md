# Automated Security Testing

## Quick Navigation & Live Evidence
| Requirement | Evidence |
|---|---|
| 1) Explain what a STIG is | [Explanation](01-stig.md) |
| 2) Explain what SAST is | [Explanation](02-sast.md) |
| 3) Explain what DAST is | [Explanation](03-dast.md) |
| 4) Demo ability to setup/configure and run a SAST tool on a small project | [Hands-on lab](04-sast-hands-on.md) |

[Source](app.py) · [Configuration](bandit.yaml) · [Dependencies](requirements-security.txt) · [Baseline report](reports/before-remediation.json) · [Remediation report](reports/after-remediation.json) · [Default scan](reports/default-scan.json) · [PR #8](https://github.com/winniechia/DSO-TAP/pull/8) · [Implementation commit](https://github.com/winniechia/DSO-TAP/commit/92b5be3) · [Merge commit](https://github.com/winniechia/DSO-TAP/commit/517f3d9)

Dedicated workflow dashboard, dynamic status badge, unit test suite and registry: N/A for this lab.

## Third-Grade Analogy
Imagine building a safe school. The safety handbook tells you what rules to follow. An inspector checks the blueprint before construction. Another inspector tests the finished building. When a problem is found, repair it and check again.

| Term | Analogy |
|---|---|
| STIG | School safety handbook |
| SAST | Blueprint inspection |
| DAST | Finished building inspection |
| Bandit | Python blueprint inspector |
| Configuration | Inspection checklist |
| Severity | Seriousness of a problem |
| Confidence | Inspector's certainty |
| CWE | Standard problem category |
| Scan scope | Rooms included in inspection |
| Remediation | Repair |
| JSON report | Structured inspection record |
| SCA | Checking purchased components |

## Results
Bandit 1.9.4 on Python 3.14.4 detected three intentional findings (one high, two low). After remediation, targeted and default application scans each reported zero findings, zero suppressed lines and zero scan errors. Three JSON reports were verified.

## Steps Taken and Lessons Learned
Installed and configured Bandit, scanned educational code, preserved baseline evidence, remediated findings, rescanned and verified reports. Resolved terminal mismatch, missing configuration and unintended virtual-environment scanning. Published implementation through PR #8 and verified synchronized main. See the independent requirement documents for details.

## How to Explain It
STIG defines secure configuration requirements; SAST examines code without running the application; DAST tests a running application. I demonstrated SAST using Bandit and verified remediation of all three original findings without suppressing rules.

## Limitations
No STIG compliance assessment, DAST, SCA or dedicated CI integration was performed. The unintended dependency scan produced 541 untriaged findings. Zero application findings do not establish absolute security. No AWS resources were required.

## Competency Checkpoint
**PASS — four requirements addressed through approved conceptual explanations and verified SAST hands-on evidence.**
