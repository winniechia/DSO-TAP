# Secure Coding — Excel Competency Summary

Copy-ready entries; no external workbook was inspected. Completion date uses Pacific time. Formal evaluator acceptance pending for all entries.

## 1. Demonstrate ability/experience defining a security architecture

| Field | Content |
|---|---|
| Category | Security |
| Competency | Secure Coding |
| Requirement | Demonstrate ability/experience defining a security architecture |
| Completion Date | December 12, 2026 (PT) |
| Tools | AWS EC2, VPC, IAM, EBS, S3, Docker |
| Technical Status | Lab demonstrated; formal acceptance pending |
| Evidence | Private routing, restricted IAM, encrypted EBS and runtime inspection verified. No public IP, NAT or internet gateway. |
| GitHub Evidence | [Independent document](01-security-architecture.md) |
| Pull Request | [PR #13](https://github.com/winniechia/DSO-TAP/pull/13) |

**Excel Experience Summary**

I defined and validated a layered architecture with private networking, restricted identities, encrypted storage and hardened containers.

**Limitations:** Diagram rendering and container metadata isolation were not independently verified. Account-wide billing was not audited.

## 2. Demonstrate ability/experience to implement methods and tools to secure software during development and test

| Field | Content |
|---|---|
| Category | Security |
| Competency | Secure Coding |
| Requirement | Demonstrate ability/experience to implement methods and tools to secure software during development and test |
| Completion Date | December 12, 2026 (PT) |
| Tools | Python, Flask, pytest (test source), Docker, SHA-256 |
| Technical Status | Lab demonstrated; formal acceptance pending |
| Evidence | Five HTTP headers verified; checksum checks passed; non-root and read-only runtime checks passed. Eleven unit test definitions exist, but final execution is unverified. |
| GitHub Evidence | [Independent document](02-secure-software-development-and-test.md) |
| Pull Request | [PR #13](https://github.com/winniechia/DSO-TAP/pull/13) |

**Excel Experience Summary**

I implemented application security controls, reproducible packaging and negative runtime testing, and documented the unverified unit-test execution.

**Limitations:** No confirmed final pytest run, comprehensive vulnerability scan or artifact signature verification. Account-wide billing was not audited.

## 3. Demonstrate ability/experience to implement secure coding architecture when deploying cloud applications

| Field | Content |
|---|---|
| Category | Security |
| Competency | Secure Coding |
| Requirement | Demonstrate ability/experience to implement secure coding architecture when deploying cloud applications |
| Completion Date | December 12, 2026 (PT) |
| Tools | AWS EC2, S3, IAM, EBS, Docker, SHA-256 |
| Technical Status | Lab demonstrated; formal acceptance pending |
| Evidence | Bundle and internal checksum checks passed; corrected bootstrap passed; UID/GID 10001, zero capabilities, read-only filesystem and health verified. |
| GitHub Evidence | [Independent document](03-secure-cloud-deployment-architecture.md) |
| Pull Request | [PR #13](https://github.com/winniechia/DSO-TAP/pull/13) |

**Excel Experience Summary**

I deployed a verified offline artifact into private AWS infrastructure and validated the hardened runtime without expanding IAM.

**Limitations:** Container-to-IMDS isolation untested; host kernel and SELinux warnings require assessment; bootstrap scripts retained locally. Account-wide billing was not audited.

## 4. Demonstrate ability /experience to design a simple cloud service and select appropriate security measures to protect it

| Field | Content |
|---|---|
| Category | Security |
| Competency | Secure Coding |
| Requirement | Demonstrate ability /experience to design a simple cloud service and select appropriate security measures to protect it |
| Completion Date | December 12, 2026 (PT) |
| Tools | Flask, Gunicorn, Docker, AWS security groups |
| Technical Status | Lab demonstrated; formal acceptance pending |
| Evidence | Both endpoints returned HTTP 200; five headers passed; memory limit 256 MiB, CPU limit 0.5 and PID limit 100 verified; authorized client reconfirmed. |
| GitHub Evidence | [Independent document](04-secure-cloud-service-design.md) |
| Pull Request | [PR #13](https://github.com/winniechia/DSO-TAP/pull/13) |

**Excel Experience Summary**

I designed a simple private web service and selected application, runtime and network protections appropriate to the lab.

**Limitations:** Application HTTP is not TLS; no load test; app version 1.0.0 differs from image tag 1.0.3. Account-wide billing was not audited.

## 5. Demonstrate ability experience to apply basic network security techniques in a cloud environment

| Field | Content |
|---|---|
| Category | Security |
| Competency | Secure Coding |
| Requirement | Demonstrate ability experience to apply basic network security techniques in a cloud environment |
| Completion Date | December 12, 2026 (PT) |
| Tools | AWS VPC, security groups, S3 gateway endpoint, HTTP and TCP connectivity tests |
| Technical Status | Lab demonstrated; formal acceptance pending |
| Evidence | NET-01–03: HTTP 200 and five headers; NET-04–05: TCP 22 and 443 timed out; NET-06: three unauthorized TCP 8080 timeouts; NET-07: fresh authorized HTTP 200. All 7 passed. |
| GitHub Evidence | [Independent document](05-cloud-network-security.md) |
| Pull Request | [PR #13](https://github.com/winniechia/DSO-TAP/pull/13) |

**Excel Experience Summary**

I applied private routing and security group isolation and verified seven planned network tests, including a fresh positive control.

**Limitations:** Separate equivalent clients, not same-instance testing; timeouts do not independently isolate each blocking rule; default NACL retained. Account-wide billing was not audited.
