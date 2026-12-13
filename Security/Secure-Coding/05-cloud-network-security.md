# 5. Demonstrate ability experience to apply basic network security techniques in a cloud environment

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Requirements](REQUIREMENTS.md) | [Traceability](TRACEABILITY.md) | [Historical evidence](README.md#network-security-validation) | [Application](app.py) | [Container definition](Dockerfile) | [Test source](test_app.py)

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

A school gate admits only students with the correct pass, even when other visitors can walk up to it.

## Environment and Architecture

Python, Flask, Gunicorn, Docker and Amazon Linux 2023 on private AWS EC2 in us-east-1. Private VPC routing and stateful security groups restrict connectivity. An S3 gateway endpoint permits artifact access without public internet routing.

## Steps Taken

1. Created isolated VPC and subnet.
2. Configured app ingress TCP 8080 from authorized SG only.
3. Restricted app egress to S3 HTTPS.
4. Tested authorized, unauthorized and fresh authorized clients.
5. Removed temporary network resources.

## Actual Evidence

NET-01–03: HTTP 200 and five headers; NET-04–05: TCP 22 and 443 timed out; NET-06: three unauthorized TCP 8080 timeouts; NET-07: fresh authorized HTTP 200. All 7 passed.

See the linked historical evidence table for recorded results; raw logs are not published.

## Lessons Learned

Use positive-negative-positive controls; distinguish timeout from other failures and do not expand IAM to change the test.

## How to Explain It to an Evaluator

I applied private routing and security group isolation and verified seven planned network tests, including a fresh positive control.

## Evaluator Walkthrough

### What

I applied private routing and security group isolation and verified seven planned network tests, including a fresh positive control.

### Why

Restrict connectivity and verify authorized and unauthorized access outcomes.

### How

1. Created isolated VPC and subnet.
2. Configured app ingress TCP 8080 from authorized SG only.
3. Restricted app egress to S3 HTTPS.
4. Tested authorized, unauthorized and fresh authorized clients.
5. Removed temporary network resources.

### Evidence

NET-01–03: HTTP 200 and five headers; NET-04–05: TCP 22 and 443 timed out; NET-06: three unauthorized TCP 8080 timeouts; NET-07: fresh authorized HTTP 200. All 7 passed.

See the linked historical evidence table for recorded results; raw logs are not published.

### Limitations

Separate equivalent clients, not same-instance testing; timeouts do not independently isolate each blocking rule; default NACL retained. Account-wide billing was not audited. Historical evidence only; formal acceptance pending.

## 30-Second Demo

Show the security group matrix and seven historical test results; explain why the fresh positive control matters. This is a repository walkthrough of the completed lab, not a live AWS demonstration.

## Problems and Limitations

Separate equivalent clients, not same-instance testing; timeouts do not independently isolate each blocking rule; default NACL retained. Account-wide billing was not audited.

## Acceptance Assessment

Demonstrated in the learning lab with the limitations above. Formal evaluator acceptance pending. Targeted temporary resource cleanup verified.
