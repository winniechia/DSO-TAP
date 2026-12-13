# Secure Coding and Secure Cloud Deployment

> DSO-TAP | DevSecOps | Software Factory | AWS Security

## Executive Summary

This hands-on project demonstrates the secure deployment of a
containerized Python web application into an isolated AWS environment.

The project integrates application security, container hardening,
software supply chain integrity, least-privilege IAM, private
networking, security validation, and infrastructure lifecycle management.

## Completion Status

| Milestone | Result |
|---|---|
| Secure application implementation | Completed |
| Container runtime hardening | PASS |
| Deployment artifact integrity | PASS |
| Private AWS deployment | PASS |
| Network security validation | 7/7 PASS |
| Temporary AWS resource cleanup | COMPLETE |
| Security evidence preservation | COMPLETE |

## Quick Navigation & Live Evidence

1. [Demonstrate ability/experience defining a security architecture](01-security-architecture.md)
2. [Demonstrate ability/experience to implement methods and tools to secure software during development and test](02-secure-software-development-and-test.md)
3. [Demonstrate ability/experience to implement secure coding architecture when deploying cloud applications](03-secure-cloud-deployment-architecture.md)
4. [Demonstrate ability /experience to design a simple cloud service and select appropriate security measures to protect it](04-secure-cloud-service-design.md)
5. [Demonstrate ability experience to apply basic network security techniques in a cloud environment](05-cloud-network-security.md)

[Requirements](REQUIREMENTS.md) | [Traceability](TRACEABILITY.md) | [Checkpoint](CHECKPOINT.md) | [Excel Competency Summary](EXCEL-COMPETENCY-SUMMARY.md)

Historical lab evidence only; no running AWS service remains. Copy-ready Excel summaries are available; [final documentation audit](G6-AUDIT.md) passed against the approved scope.

## Secure Coding Competency Requirements (1–5)

All five requirement headings match the user-confirmed [requirements baseline](REQUIREMENTS.md).

The five DSO-TAP requirements are mapped below to the implementation and
observed validation evidence. Status refers to the learning-lab demonstration,
not formal competency certification.

### 1. Demonstrate ability/experience defining a security architecture

- Implementation: Defined a defense-in-depth architecture spanning application,
  container, artifact storage, IAM, private networking, and encrypted storage.
- Evidence: Architecture diagram, verified private routing, restricted IAM and
  security group configuration, and container runtime inspection.
- References: [Architecture](#architecture), [IAM and Network Security](#iam-and-network-security).
- Status: Demonstrated.

### 2. Demonstrate ability/experience to implement methods and tools to secure software during development and test

- Implementation: Python/Flask security headers, pinned direct dependencies,
  digest-pinned Docker base image, non-root runtime, SHA-256 verification,
  and eleven application test definitions.
- Evidence: Five HTTP security headers verified, runtime hardening passed,
  read-only filesystem write rejected, and artifact checksums matched.
- References: [Application Security](#application-security),
  [Software Supply Chain Integrity](#software-supply-chain-integrity),
  [Container Runtime Hardening](#container-runtime-hardening).
- Status: Demonstrated; execution of the eleven application tests was not
  independently confirmed at the final checkpoint, and comprehensive
  vulnerability scanning remains unverified.

### 3. Demonstrate ability/experience to implement secure coding architecture when deploying cloud applications

- Implementation: Packaged a hardened container and offline dependencies,
  used private S3 artifact storage and a restricted gateway endpoint, and
  deployed on private EC2 with a dedicated artifact-read role.
- Evidence: Download and archive integrity checks passed; application bootstrap
  and runtime validation passed; encrypted root storage and IMDSv2 configuration verified.
- References: [Architecture](#architecture),
  [Software Supply Chain Integrity](#software-supply-chain-integrity),
  [Troubleshooting and Lessons Learned](#troubleshooting-and-lessons-learned).
- Status: Demonstrated; container-to-IMDS isolation was not tested.

### 4. Demonstrate ability /experience to design a simple cloud service and select appropriate security measures to protect it

- Implementation: Designed a Flask service with application and health endpoints,
  Gunicorn, restricted container resources, security headers, and access limited
  to an authorized client security group.
- Evidence: HTTP 200 responses, five security headers, runtime hardening checks,
  and successful authorized-client reconfirmation.
- References: [Application Security](#application-security),
  [Container Runtime Hardening](#container-runtime-hardening),
  [Network Security Validation](#network-security-validation).
- Status: Demonstrated; application HTTPS/TLS and load testing remain future work.

### 5. Demonstrate ability experience to apply basic network security techniques in a cloud environment

- Implementation: Isolated VPC and private subnet, no public IP or internet/NAT
  route, restricted security group ingress and egress, and S3 gateway endpoint.
- Evidence: NET-01 through NET-07 passed, including three unauthorized TCP 8080
  timeouts and a fresh authorized positive control.
- References: [IAM and Network Security](#iam-and-network-security),
  [Network Security Validation](#network-security-validation).
- Status: Demonstrated; the experiment used equivalent separate clients and
  did not independently isolate the rule responsible for every timeout.

All five requirements have documented hands-on evidence. Raw evidence is retained
locally; remaining validation limitations are recorded in the
[Security Improvement Backlog](#security-improvement-backlog).

## Learning Objectives

- Apply secure coding principles.
- Implement defense-in-depth security controls.
- Harden Docker containers.
- Verify software supply chain integrity.
- Apply least-privilege IAM.
- Implement private AWS networking.
- Perform positive and negative security testing.
- Troubleshoot without weakening security controls.
- Safely decommission cloud infrastructure.

## Architecture

```mermaid
flowchart TB
    subgraph LOCAL["Local Development Environment"]
        SRC["Python Flask Application"]
        BUILD["Docker Build"]
        BUNDLE["Offline Deployment Bundle"]
        HASH["SHA-256 Verification"]
        SRC --> BUILD --> BUNDLE --> HASH
    end

    subgraph AWS["AWS Sandbox - us-east-1"]
        S3["Private S3 Artifact Storage"]
        ROLE["Least-Privilege EC2 IAM Role"]

        subgraph VPC["Isolated VPC"]
            EP["S3 Gateway Endpoint"]

            subgraph SUBNET["Private Subnet"]
                APP["Application EC2"]
                DOCKER["Hardened Docker Container"]
                CLIENT["Authorized Client"]
                DENIED["Unauthorized Client"]

                APP --> DOCKER
                CLIENT -->|"TCP 8080 Allowed"| APP
                DENIED -.->|"TCP 8080 Blocked"| APP
            end

            APP -->|"HTTPS 443"| EP
        end

        EP --> S3
        ROLE -.->|"Restricted Artifact Access"| APP
    end

    HASH -->|"Verified Upload"| S3
```

### AWS Infrastructure Design

| Component | Configuration |
|---|---|
| AWS Region | us-east-1 |
| VPC | Dedicated isolated VPC |
| Subnet | Private |
| EC2 Instance Type | t3.micro |
| Operating System | Amazon Linux 2023 |
| Root Storage | Encrypted gp3, 8 GiB |
| Public IP | Disabled |
| Internet Gateway | None |
| NAT Gateway | None |
| SSH Key Pair | None |
| Application Port | TCP 8080 |
| Artifact Access | S3 Gateway Endpoint |
| Instance Metadata | IMDSv2 required, hop limit 1 |
| Application IAM | Dedicated artifact-read role |
| Client IAM | No instance profile |

The diagram represents the validated lab architecture.
All temporary infrastructure was removed after testing.

## Application Security

| Component | Technology |
|---|---|
| Language | Python |
| Web Framework | Flask |
| Application Server | Gunicorn |
| Container Platform | Docker |
| Base Image | Digest-pinned Python Alpine |
| Container Image Tag | 1.0.3 |
| Application Version | 1.0.0 |

### Application Endpoints

| Endpoint | Purpose | Result |
|---|---|---|
| GET / | Application identity | HTTP 200 |
| GET /health | Health verification | HTTP 200 |

### HTTP Security Headers

| Header | Value | Result |
|---|---|---|
| X-Content-Type-Options | nosniff | PASS |
| X-Frame-Options | DENY | PASS |
| Content-Security-Policy | default-src 'none'; frame-ancestors 'none' | PASS |
| Referrer-Policy | no-referrer | PASS |
| Cache-Control | no-store | PASS |

All five security headers were verified through actual
HTTP responses from the deployed application.

Automated application test source code is included.
Unit test execution was not independently confirmed
during the final deployment checkpoint.

## Software Supply Chain Integrity

The application was packaged into an offline deployment
bundle containing the Docker image, required RPM packages,
and SHA-256 checksum manifests.

| Integrity Control | Result |
|---|---|
| Digest-pinned container base image | Configured |
| Local deployment bundle checksum | PASS |
| S3 artifact checksum | PASS |
| Downloaded artifact checksum | PASS |
| Internal package checksums | PASS |
| Container configuration digest | PASS |
| Container architecture verification | PASS |
| Container user verification | PASS |
| Local RPM signature checking | Enabled |
| S3 encryption at rest | SSE-S3 |

The verified deployment bundle contained 124,995,863 bytes.

Offline deployment eliminated the requirement for public
internet connectivity during application installation.

Checksum verification establishes integrity against the
expected digest. It does not independently establish
publisher authenticity or vulnerability-free software.

## Container Runtime Hardening

| Security Control | Configuration | Result |
|---|---|---|
| Non-root execution | UID/GID 10001 | PASS |
| Privileged mode | Disabled | PASS |
| Root filesystem | Read-only | PASS |
| Linux capabilities | ALL dropped | PASS |
| Privilege escalation | no-new-privileges | PASS |
| Seccomp | Filtering enabled | PASS |
| Memory limit | 256 MiB | PASS |
| Memory plus swap limit | 256 MiB | PASS |
| CPU limit | 0.5 vCPU | PASS |
| Process limit | 100 PIDs | PASS |
| Temporary filesystem | Restricted tmpfs | Configured |
| Container logging | Size-limited JSON logs | Configured |
| Application health check | Enabled | PASS |
| Filesystem write attempt | Rejected | PASS |

### Runtime Security Evidence

Runtime inspection confirmed:

- Application running as UID/GID 10001.
- Zero permitted, effective, and bounding capabilities.
- NoNewPrivs enabled.
- Seccomp filtering enabled.
- Read-only application filesystem.
- Healthy application container.

An attempted write to the application filesystem failed,
confirming enforcement of the read-only filesystem.

### Observed Resource Utilization

| Metric | Observed Value |
|---|---|
| Container memory usage | 64.81 MiB |
| Configured memory limit | 256 MiB |
| Memory utilization | 25.32% |
| CPU utilization | 0.01% |
| Running processes | 3 |

These measurements represent a runtime observation,
not a performance benchmark or load test.

## IAM and Network Security

### Least-Privilege IAM

| Identity | Responsibility |
|---|---|
| Sandbox Role | Restricted infrastructure deployment and cleanup |
| Application EC2 Role | Read the designated S3 artifact |
| Test Clients | No IAM instance profile |
| Administrative Identity | Read-only verification when required |

The Sandbox Role enforced infrastructure guardrails.
No IAM permissions were expanded during troubleshooting.

### Security Group Configuration

| Security Group | Inbound | Outbound |
|---|---|---|
| Application | TCP 8080 from authorized client SG | TCP 443 to S3 prefix list |
| Authorized Client | None | TCP 8080 to application SG |
| Unauthorized Client | None | TCP 8080 to application SG |

The unauthorized client security group was intentionally
excluded from the application inbound authorization.

### Defense-in-Depth Controls

| Security Control | Validation |
|---|---|
| Private subnet | Verified |
| No public IP addresses | Verified |
| No internet gateway or NAT route | Verified |
| Encrypted EBS root volumes | Verified |
| IMDSv2 required | Configuration verified |
| Metadata response hop limit of one | Configuration verified |
| Restricted S3 endpoint policy | Verified |
| S3 insecure transport denied | Policy verified |
| Resource ownership tags | Verified |
| Security group isolation | Tested |

The default network ACL was retained to focus the
experiment on security group behavior.

## Network Security Validation

| Test ID | Test Scenario | Actual Result | Status |
|---|---|---|---|
| NET-01 | Authorized client health endpoint | HTTP 200 | PASS |
| NET-02 | Authorized client application endpoint | HTTP 200 | PASS |
| NET-03 | HTTP security headers | All five verified | PASS |
| NET-04 | Authorized client TCP 22 | Connection timed out | PASS |
| NET-05 | Authorized client TCP 443 | Connection timed out | PASS |
| NET-06 | Unauthorized client TCP 8080 | Three connection timeouts | PASS |
| NET-07 | Fresh authorized client reconfirmation | HTTP 200 | PASS |

**Final result: 7/7 planned network security tests passed.**

### Positive-Negative-Positive Validation

```mermaid
flowchart LR
    A["Authorized Client"] --> B["HTTP 200: PASS"]
    B --> C["Unauthorized Client"]
    C --> D["Three TCP Timeouts: PASS"]
    D --> E["Fresh Authorized Client"]
    E --> F["HTTP 200: PASS"]
```

The unauthorized client was permitted to initiate
outbound TCP 8080 traffic toward the application.

However, the application security group did not
authorize inbound traffic from that client security group.

Three unauthorized connection attempts timed out.
A fresh authorized client subsequently confirmed
that the application remained healthy and reachable.

### Validation Boundaries

The positive-negative-positive experiment used separate
equivalent clients rather than modifying the security
group of the same instance.

The Sandbox Role did not permit that modification.

Connection timeouts alone do not prove the exact
cause of traffic rejection. The verified security group
configuration and successful positive controls support
the network isolation conclusion.

The TCP 22 and TCP 443 tests verified unsuccessful
connectivity under the combined security group rules.
They did not independently isolate which rule blocked
each connection attempt.


## Troubleshooting and Lessons Learned

### 1. IAM Volume Size Restriction

- Issue: EC2 launch dry run rejected a 16 GiB root volume.
- Root cause: Sandbox IAM policy permitted a maximum of 8 GiB.
- Resolution: Reduced the encrypted gp3 root volume to 8 GiB.
- Lesson: Respect infrastructure guardrails instead of expanding IAM permissions.

### 2. Docker Image Identity Mismatch

- Issue: Initial application bootstrap failed image identity validation.
- Root cause: Local and target Docker engines reported different image identifiers.
- Resolution: Verified the archive configuration digest and corrected the bootstrap expectation.
- Lesson: Distinguish image manifest identifiers from configuration digests.

The initial bootstrap failed closed before starting the container.

### 3. Python Socket Timeout Compatibility

- Issue: Initial client testing incorrectly classified a connection timeout.
- Root cause: Differences in Python socket exception handling.
- Resolution: Handled both socket.timeout and TimeoutError.
- Validation: Regression tests passed before redeployment.
- Lesson: Security tests must distinguish expected rejection from inconclusive failures.

### 4. Restricted Security Group Modification

- Issue: Sandbox Role denied security group modification.
- Resolution: Deployed a fresh authorized client for positive-control reconfirmation.
- Lesson: Adapt the testing methodology without weakening least-privilege controls.

### 5. Restricted S3 Versioning Inspection

- Issue: Sandbox Role lacked GetBucketVersioning permission.
- Resolution: Used an existing administrative identity for read-only verification.
- Validation: Sandbox Role successfully deleted the exact verified artifact.
- Lesson: Separate administrative verification from operational changes.

No IAM permissions were expanded during these troubleshooting activities.

## Infrastructure Lifecycle and Cleanup

Six EC2 instances were launched across the deployment,
troubleshooting, and network validation experiments.

All six instances were terminated and their associated
root volumes were verified as deleted.

| Resource | Final Status |
|---|---|
| Lab EC2 instances | All terminated |
| Associated EBS volumes | All deleted |
| Temporary VPC | Deleted |
| Private subnet | Deleted |
| Temporary security groups | Deleted |
| Temporary route tables | Deleted |
| S3 gateway endpoint | Deleted |
| Network interfaces | None remaining in lab VPC before deletion |
| S3 deployment artifact | Deleted |
| S3 object versions | None remaining |
| S3 delete markers | None remaining |
| S3 bucket | Retained empty |
| Reusable IAM configuration | Retained unchanged |
| Local deployment bundle | Preserved and verified |
| Security evidence | Preserved |

**Final targeted AWS resource cleanup: PASS.**

No ongoing compute or object storage charges are expected
from the removed resources.

The retained empty bucket and IAM configuration are not
expected to incur recurring resource charges while idle.

Account-wide AWS billing was not audited.
Previously incurred usage charges may appear later.

## Security Evidence

Local evidence was preserved for:

- Application bootstrap and runtime validation.
- EC2 instance and encrypted volume configuration.
- Security group rules and network routing.
- Authorized and unauthorized connectivity tests.
- Positive-control reconfirmation.
- IAM permission denials.
- Infrastructure termination and deletion.
- Final S3 inventory and version verification.
- Deployment bundle integrity verification.

Raw evidence remains outside the Git repository.

AWS account identifiers, resource identifiers, private
addresses, launch tokens, and other sensitive infrastructure
details are excluded from this README.

## Security Improvement Backlog

| Improvement | Status |
|---|---|
| Application HTTPS/TLS | Not implemented |
| Container-to-IMDS isolation testing | Not performed |
| Host kernel mitigation warning assessment | Pending |
| SELinux enforcement and warning assessment | Pending |
| Application and container version alignment | Pending |
| Performance and load testing | Not performed |
| Dependency and image vulnerability assessment | Not established by final checkpoint |
| Account-wide billing verification | Not performed |

The application image tag was 1.0.3 while the application
reported version 1.0.0.

Host kernel mitigation and SELinux warnings require
additional assessment before production deployment.

This project is a controlled learning environment,
not a production security certification.

## Repository Structure

| File | Purpose |
|---|---|
| README.md | Architecture and validation documentation |
| Dockerfile | Secure container image definition |
| app.py | Flask application |
| test_app.py | Application security test source |
| requirements.txt | Application dependencies |
| requirements-dev.txt | Development and test dependencies |
| .dockerignore | Docker build context exclusions |
| .gitignore | Git repository exclusions |

Deployment-specific bootstrap scripts, IAM configuration,
offline packages, container archives, and raw evidence
are retained locally outside the repository.

## DSO-TAP Competency Alignment

This project demonstrates practical experience in:

- Secure coding and application security.
- Defense-in-depth security architecture.
- Container security and runtime hardening.
- Software supply chain integrity.
- Identity and access management.
- Private cloud networking.
- Security testing and regression validation.
- Technical troubleshooting.
- Evidence-based technical documentation.
- Cloud infrastructure lifecycle management.

## 30-Second Demonstration

I deployed a hardened Python application into an isolated
AWS private network using an offline deployment bundle
and least-privilege IAM.

I verified artifact integrity, non-root execution,
read-only filesystems, restricted Linux capabilities,
encrypted storage, and network access controls.

All seven planned network security tests passed.

I preserved the security evidence and safely removed
the temporary AWS infrastructure without expanding
IAM permissions.

## Final Outcome

The secure coding and cloud deployment lab successfully
demonstrated an evidence-based DevSecOps workflow from
implementation through infrastructure decommissioning.

- Hands-on implementation: COMPLETE.
- Network security validation: 7/7 PASS.
- Targeted temporary AWS resource cleanup: COMPLETE.
- Security evidence preservation: COMPLETE.
- Additional AWS deployment required: NONE.
