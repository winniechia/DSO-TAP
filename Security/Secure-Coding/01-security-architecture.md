# 1. Demonstrate ability/experience defining a security architecture

## Quick Navigation & Live Evidence

[Competency index](README.md) | [Requirements](REQUIREMENTS.md) | [Traceability](TRACEABILITY.md) | [Historical evidence](README.md#architecture) | [Application](app.py) | [Container definition](Dockerfile) | [Test source](test_app.py)

[Implementation PR #13](https://github.com/winniechia/DSO-TAP/pull/13) | [Requirements PR #14](https://github.com/winniechia/DSO-TAP/pull/14)

Source links are repository evidence, not a running service. Raw logs remain local; temporary AWS infrastructure was removed. CI test reports are not verified.

## Rebuild instructions

Review the linked source and [architecture](README.md#architecture). The original offline bundle, bootstrap scripts and IAM configuration are retained locally outside GitHub. A complete cloud rebuild cannot be performed from this repository alone. No new deployment is required for this historical demonstration.

## Third-Grade Analogy

A school protects its classrooms with a fence, locked doors and rules for who can enter. Each layer protects against a different problem.

## Environment and Architecture

Python, Flask, Gunicorn, Docker and Amazon Linux 2023 on private AWS EC2 in us-east-1. Defense in depth combines independent application, container, identity, network and storage controls. The private EC2 application retrieves an offline artifact through an S3 gateway endpoint.

## Steps Taken

1. Defined private subnet and routing.
2. restricted IAM and security groups.
3. selected encrypted 8 GiB gp3 and IMDSv2.
4. applied non-root container controls.
5. inspected the deployed configuration..

## Actual Evidence

Private routing, restricted IAM, encrypted EBS and runtime inspection verified. No public IP, NAT or internet gateway.

See the linked historical evidence table for recorded results; raw logs are not published.

## Lessons Learned

Architecture is more than a diagram: controls need observed configuration and runtime validation.

## How to Explain It to an Evaluator

I defined and validated a layered architecture with private networking, restricted identities, encrypted storage and hardened containers.

## 30-Second Demo

Review the architecture diagram and IAM table; compare the runtime and network validation tables. This is a repository walkthrough of the completed lab, not a live AWS demonstration.

## Problems and Limitations

Diagram rendering and container metadata isolation were not independently verified. Account-wide billing was not audited.

## Acceptance Assessment

Demonstrated in the learning lab with the limitations above. Formal evaluator acceptance pending. Targeted temporary resource cleanup verified.
