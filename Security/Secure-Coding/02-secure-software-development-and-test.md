# 2. Demonstrate ability/experience to implement methods and tools to secure software during development and test

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Requirements](REQUIREMENTS.md) | [Traceability](TRACEABILITY.md) | [Historical evidence](README.md#application-security) | [Application](app.py) | [Container definition](Dockerfile) | [Test source](test_app.py)

[Implementation PR #13](https://github.com/winniechia/DSO-TAP/pull/13) | [Requirements PR #14](https://github.com/winniechia/DSO-TAP/pull/14)

Source links are repository evidence, not a running service. Raw logs remain local; temporary AWS infrastructure was removed. CI test reports are not verified.

## Rebuild instructions

Review the linked source and [architecture](README.md#architecture). The original offline bundle, bootstrap scripts and IAM configuration are retained locally outside GitHub. A complete cloud rebuild cannot be performed from this repository alone. No new deployment is required for this historical demonstration.

## Third-Grade Analogy

A lunchbox checklist checks that the lid is closed and that nothing unwanted gets inside.

## Environment and Architecture

Python, Flask, Gunicorn, Docker and Amazon Linux 2023 on private AWS EC2 in us-east-1. Flask response headers reduce browser-side risks; pinned dependencies and base digest improve reproducibility; SHA-256 checks integrity; pytest defines application checks.

## Steps Taken

1. Implemented application headers and endpoints.
2. pinned direct dependencies and base image.
3. wrote eleven test definitions.
4. built and checked the bundle.
5. verified headers and rejected filesystem writes..

## Actual Evidence

Five HTTP headers verified; checksum checks passed; non-root and read-only runtime checks passed. Eleven unit test definitions exist, but final execution is unverified.

See the linked historical evidence table for recorded results; raw logs are not published.

## Lessons Learned

A checksum is not a vulnerability scan or proof of publisher authenticity. A test definition is not a test result.

## How to Explain It to an Evaluator

I implemented application security controls, reproducible packaging and negative runtime testing, and documented the unverified unit-test execution.

## 30-Second Demo

Inspect app.py, Dockerfile and test_app.py; show the five observed header results and rejected write. This is a repository walkthrough of the completed lab, not a live AWS demonstration.

## Problems and Limitations

No confirmed final pytest run, comprehensive vulnerability scan or artifact signature verification. Account-wide billing was not audited.

## Acceptance Assessment

Demonstrated in the learning lab with the limitations above. Formal evaluator acceptance pending. Targeted temporary resource cleanup verified.
