# 4. Demonstrate ability /experience to design a simple cloud service and select appropriate security measures to protect it

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Requirements](REQUIREMENTS.md) | [Traceability](TRACEABILITY.md) | [Historical evidence](README.md#container-runtime-hardening) | [Application](app.py) | [Container definition](Dockerfile) | [Test source](test_app.py)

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

A library has a service desk for approved visitors and a sign that shows whether it is open.

## Environment and Architecture

Python, Flask, Gunicorn, Docker and Amazon Linux 2023 on private AWS EC2 in us-east-1. Flask and Gunicorn expose application and health endpoints on TCP 8080. Security headers, resource limits and security group authorization protect the service.

## Steps Taken

1. Designed GET / and GET /health.
2. Configured Gunicorn and container limits.
3. Restricted ingress to authorized client SG.
4. Verified HTTP responses and health.
5. Reconfirmed access.

## Actual Evidence

Both endpoints returned HTTP 200; five headers passed; memory limit 256 MiB, CPU limit 0.5 and PID limit 100 verified; authorized client reconfirmed.

See the linked historical evidence table for recorded results; raw logs are not published.

## Lessons Learned

Choose controls based on the service needs; health and resource observations do not establish performance capacity.

## How to Explain It to an Evaluator

I designed a simple private web service and selected application, runtime and network protections appropriate to the lab.

## Evaluator Walkthrough

### What

I designed a simple private web service and selected application, runtime and network protections appropriate to the lab.

### Why

Protect a simple service while keeping authorized access and health monitoring available.

### How

1. Designed GET / and GET /health.
2. Configured Gunicorn and container limits.
3. Restricted ingress to authorized client SG.
4. Verified HTTP responses and health.
5. Reconfirmed access.

### Evidence

Both endpoints returned HTTP 200; five headers passed; memory limit 256 MiB, CPU limit 0.5 and PID limit 100 verified; authorized client reconfirmed.

See the linked historical evidence table for recorded results; raw logs are not published.

### Limitations

Application HTTP is not TLS; no load test; app version 1.0.0 differs from image tag 1.0.3. Account-wide billing was not audited. Historical lab evidence only; formal evaluator acceptance pending.

## 30-Second Demo

Show the two endpoints in app.py, resource limits and historical HTTP 200 evidence. This is a repository walkthrough of the completed lab, not a live AWS demonstration.

## Problems and Limitations

Application HTTP is not TLS; no load test; app version 1.0.0 differs from image tag 1.0.3. Account-wide billing was not audited.

## Acceptance Assessment

Demonstrated in the learning lab with the limitations above. Formal evaluator acceptance pending. Targeted temporary resource cleanup verified.
