# Secure Coding Traceability

Authoritative wording: [REQUIREMENTS.md](REQUIREMENTS.md). Detailed evidence and limitations: [README.md](README.md).

| ID | Implementation | Observed evidence | Assessment / limitation |
|---|---|---|---|
| SC-01 | Defense-in-depth architecture | Private routing, IAM, SG and runtime inspection | Demonstrated; diagram rendering not independently checked |
| SC-02 | Flask headers, pinned dependencies, hardened Docker, SHA-256 | Five headers, checksum and negative write checks passed | Demonstrated; final unit test execution and vulnerability scanning unverified |
| SC-03 | Private EC2, offline S3 bundle, IAM, encrypted EBS | Bootstrap, artifact integrity and runtime checks passed | Demonstrated; container IMDS isolation untested |
| SC-04 | Flask/Gunicorn service, resource limits and SG protection | HTTP 200, health, headers, authorized client reconfirmation | Demonstrated; TLS and load testing deferred |
| SC-05 | Private VPC, routing, SG restrictions, S3 endpoint | NET-01–07 passed | Demonstrated; equivalent clients, not same-instance test |

Five confirmed requirements, five mapped, five assessed as lab demonstrations. Formal evaluator acceptance pending. Raw evidence retained locally.

## Independent documents and Excel alignment

| ID | Document | Excel-ready entry |
|---|---|---|
| SC-01 | [01-security-architecture.md](01-security-architecture.md) | [Copy-ready summary](EXCEL-COMPETENCY-SUMMARY.md) |
| SC-02 | [02-secure-software-development-and-test.md](02-secure-software-development-and-test.md) | [Copy-ready summary](EXCEL-COMPETENCY-SUMMARY.md) |
| SC-03 | [03-secure-cloud-deployment-architecture.md](03-secure-cloud-deployment-architecture.md) | [Copy-ready summary](EXCEL-COMPETENCY-SUMMARY.md) |
| SC-04 | [04-secure-cloud-service-design.md](04-secure-cloud-service-design.md) | [Copy-ready summary](EXCEL-COMPETENCY-SUMMARY.md) |
| SC-05 | [05-cloud-network-security.md](05-cloud-network-security.md) | [Copy-ready summary](EXCEL-COMPETENCY-SUMMARY.md) |
