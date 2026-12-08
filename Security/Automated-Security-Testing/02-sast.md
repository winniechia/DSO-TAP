# 2) Explain what SAST is

## Third-Grade Analogy
Inspect a house blueprint before construction to identify unsafe design choices.

## Explanation
Static Application Security Testing (SAST) analyzes source code, bytecode or binaries without requiring the target application to run. Bandit analyzes Python source using its abstract syntax tree and security rules.

## Steps Taken and Evidence
Reviewed the concept and demonstrated it with Bandit 1.9.4. The [baseline report](reports/before-remediation.json) contains three findings; the [remediation report](reports/after-remediation.json) contains zero. See [hands-on details](04-sast-hands-on.md).

## Lessons Learned
SAST supports shift-left security. Severity and confidence are distinct; findings require contextual review. Zero findings do not prove security.

## How to Explain It
SAST detects potential code weaknesses early without executing the target application.

## Checkpoint
**PASS — explanation reviewed and supported by actual scans.**
