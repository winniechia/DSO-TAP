# 3. Demonstrate ability/experience to implement secure coding architecture when deploying cloud applications

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Requirements](REQUIREMENTS.md) | [Traceability](TRACEABILITY.md) | [Historical evidence](README.md#software-supply-chain-integrity) | [Application](app.py) | [Container definition](Dockerfile) | [Test source](test_app.py)

[Implementation PR #13](https://github.com/winniechia/DSO-TAP/pull/13) | [Requirements PR #14](https://github.com/winniechia/DSO-TAP/pull/14)

Source links are repository evidence, not a running service. Raw logs remain local; temporary AWS infrastructure was removed. CI test reports are not verified.

## Rebuild instructions

Review the linked source and [architecture](README.md#architecture). The original offline bundle, bootstrap scripts and IAM configuration are retained locally outside GitHub. A complete cloud rebuild cannot be performed from this repository alone. No new deployment is required for this historical demonstration.

From the repository root, use a local Python environment and Docker (no AWS resources are created):

```bash
cd Security/Secure-Coding
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt -r requirements-dev.txt
python -m pytest -q
docker build -t dso-tap-secure-coding:local-review .
```

These are reproduction commands, not newly observed results. Dependency installation and image build require access to their package sources. For runtime validation, follow the [historical runtime configuration](README.md#container-runtime-hardening).

## Third-Grade Analogy

A sealed package travels through a private delivery entrance and is checked before opening.

## Environment and Architecture

Python, Flask, Gunicorn, Docker and Amazon Linux 2023 on private AWS EC2 in us-east-1. Offline deployment uses S3 artifact integrity, a restricted gateway endpoint and a dedicated EC2 artifact-read role; runtime hardening continues after deployment.

## Steps Taken

1. Packaged image and RPMs.
2. Uploaded encrypted S3 artifact.
3. Verified checksums.
4. Deployed private EC2 with encrypted storage.
5. Corrected image identity expectation.
6. Validated bootstrap and runtime.

## Actual Evidence

Bundle and internal checksum checks passed; corrected bootstrap passed; UID/GID 10001, zero capabilities, read-only filesystem and health verified.

See the linked historical evidence table for recorded results; raw logs are not published.

## Lessons Learned

Distinguish Docker image identifiers from archive configuration digests. Fail closed and respect IAM volume limits.

## How to Explain It to an Evaluator

I deployed a verified offline artifact into private AWS infrastructure and validated the hardened runtime without expanding IAM.

## Evaluator Walkthrough

### What

I deployed a verified offline artifact into private AWS infrastructure and validated the hardened runtime without expanding IAM.

### Why

Deploy without public internet routing while preserving artifact integrity and least privilege.

### How

1. Packaged image and RPMs.
2. Uploaded encrypted S3 artifact.
3. Verified checksums.
4. Deployed private EC2 with encrypted storage.
5. Corrected image identity expectation.
6. Validated bootstrap and runtime.

### Evidence

Bundle and internal checksum checks passed; corrected bootstrap passed; UID/GID 10001, zero capabilities, read-only filesystem and health verified.

See the linked historical evidence table for recorded results; raw logs are not published.

### Limitations

Container-to-IMDS isolation untested; host kernel and SELinux warnings require assessment; bootstrap scripts retained locally. Account-wide billing was not audited. Historical lab evidence only; formal evaluator acceptance pending.

## 30-Second Demo

Show the deployment architecture, integrity table and runtime evidence; explain the failed-closed bootstrap correction. This is a repository walkthrough of the completed lab, not a live AWS demonstration.

## Problems and Limitations

Container-to-IMDS isolation untested; host kernel and SELinux warnings require assessment; bootstrap scripts retained locally. Account-wide billing was not audited.

## Acceptance Assessment

Demonstrated in the learning lab with the limitations above. Formal evaluator acceptance pending. Targeted temporary resource cleanup verified.
