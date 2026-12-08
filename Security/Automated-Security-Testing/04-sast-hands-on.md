# 4) Demo ability to setup/configure and run a SAST tool on a small project

## Quick Navigation & Live Evidence
- [Application](app.py), [configuration](bandit.yaml), [dependency version](requirements-security.txt)
- [Before](reports/before-remediation.json), [after](reports/after-remediation.json), [default scan](reports/default-scan.json)
- [Implementation commit](https://github.com/winniechia/DSO-TAP/commit/92b5be3), [merged PR #8](https://github.com/winniechia/DSO-TAP/pull/8)

## Third-Grade Analogy
A safety inspector checks a model house blueprint, records three problems, and checks again after repairs.

## Environment
Ubuntu WSL2, Python 3.14.4, Bandit 1.9.4. Working directory: `~/DSO-TAP/Security/Automated-Security-Testing`.

## Steps Taken
1. Synchronized main and created branch `security/automated-security-testing`.
2. Created environment with `python3 -m venv .venv`; installed Bandit with `.venv/bin/python -m pip install bandit`; verified version with `.venv/bin/bandit --version`.
3. Pinned Bandit 1.9.4 and excluded local environment/cache files from Git.
4. Created educational Python code containing a fictional hardcoded password, random.randint and MD5.
5. Configured B105, B311 and B324 in bandit.yaml with environment/cache exclusions.
6. Ran `.venv/bin/bandit -c bandit.yaml -r .`; observed three findings and exit 1.
7. Saved baseline with `.venv/bin/bandit -c bandit.yaml -r . -f json -o reports/before-remediation.json`.
8. Replaced hardcoded password with os.environ["APP_PASSWORD"], random.randint with secrets.token_urlsafe(32), and MD5 with SHA-256.
9. Repeated the same configured scan: zero findings, exit 0. Saved report using the same JSON options and reports/after-remediation.json.
10. Attempted default recursive scan with `.venv/bin/bandit -r . -x .venv,__pycache__`; unexpected dependency scanning occurred.
11. Corrected scope with `.venv/bin/bandit app.py -f json -o reports/default-scan.json`; exit 0.
12. Parsed all three JSON reports with Python and verified metrics and errors.
13. Committed seven files (189 insertions), pushed branch, merged PR #8 with merge commit 517f3d9, deleted branches and pruned stale references. Verified clean synchronized main.

## Actual Evidence
| Rule | Severity | Confidence | CWE | Remediation |
|---|---|---|---|---|
| B105 | Low | Medium | 259 | Environment variable |
| B311 | Low | High | 330 | Cryptographic random token |
| B324 | High | High | 327 | SHA-256 for general hashing |

| Metric | Before | After | Default |
|---|---:|---:|---:|
| Lines scanned | 8 | 10 | 10 |
| High | 1 | 0 | 0 |
| Medium | 0 | 0 | 0 |
| Low | 2 | 0 | 0 |
| Findings | 3 | 0 | 0 |
| Suppressed lines | 0 | 0 | 0 |
| Scan errors | 0 | 0 | 0 |
| Exit code | 1 | 0 | 0 |

## Troubleshooting and Lessons Learned
- PowerShell 5.1 rejected &&; switched to WSL and the correct repository.
- Missing bandit.yaml caused exit 2; recreated with printf and verified using ls and cat. Original creation failure mechanism unknown.
- Default recursive scan included .venv despite exclusions: 275206 lines, 503 low, 23 medium, 15 high findings, exit 1. Explicitly targeting app.py corrected scope. Exact exclusion matching cause was not verified; 541 findings were not individually triaged or declared false positives.
- Remediate code rather than suppress findings. Preserve machine-readable evidence and distinguish scanner errors from findings.

## Reproduce Final Scan
```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-security.txt
.venv/bin/bandit -c bandit.yaml -r .
.venv/bin/bandit app.py
```

## How to Explain It
I configured Bandit, detected three deliberately introduced weaknesses, remediated them, and verified zero findings using both targeted and default application scans. I preserved three JSON reports and published them through a merged PR.

## Limitations
Only the final source and historical baseline report were committed; the original insecure source is not a separate revision. Environment variables are not full secrets management; SHA-256 is not suitable alone for password storage. Token format changed. Transitive dependencies are not pinned. No runtime functional test, SCA, DAST, STIG compliance scan, dedicated CI workflow or AWS provisioning was performed. Zero findings do not guarantee security.

## Checkpoint
**PASS — setup, configuration, execution, remediation and evidence verification demonstrated.**
