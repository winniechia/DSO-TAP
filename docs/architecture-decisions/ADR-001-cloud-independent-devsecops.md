# ADR-001: Cloud-Independent DevSecOps and Future AWS Rebuild

- Date: 2026-11-30
- Status: Accepted (user approved)
- Scope: DSO-TAP learning and competency labs

## Decision

Keep DSO-TAP cloud-independent using WSL2, Docker Desktop, kind Kubernetes, GitHub Actions, GHCR, Trivy, and Argo CD. Do not provision additional AWS resources for the current labs. Preserve existing production workloads.

After completing DSO-TAP, undertake a separate AWS DevSecOps Pipeline project, reusing the existing Software Factory rather than starting from scratch.

## Rationale

- Control cloud costs and avoid unnecessary AWS usage charges.
- Isolate learning exercises from existing production workloads.
- Learn portable Kubernetes and GitOps concepts before adopting provider-specific services.
- Connect DevSecOps practical skills with AWS Solutions Architect knowledge.

## Future AWS Implementation

The approved future scope includes Amazon ECR, Amazon EKS, AWS IAM, Argo CD, and Amazon CloudWatch.

| Capability | Current DSO-TAP | Future AWS implementation |
| --- | --- | --- |
| Source control | GitHub | GitHub |
| CI/CD | GitHub Actions | GitHub Actions or AWS CodePipeline/CodeBuild |
| Registry | GHCR | Amazon ECR |
| Kubernetes | kind | Amazon EKS |
| GitOps | Argo CD | Argo CD on EKS or managed capability |
| Access control | Kubernetes RBAC | AWS IAM and Kubernetes RBAC |
| Monitoring | Kubernetes and Argo CD | Amazon CloudWatch |
| Security scanning | Trivy | Trivy and/or Amazon Inspector |
| Infrastructure as code | Kubernetes manifests | Terraform or CloudFormation, plus Kubernetes manifests |
| Cost management | Local resources | AWS Budgets and resource cleanup |

The AWS alternatives are planning candidates, not final service selections. Assess costs, IAM least privilege, network isolation, deployment strategy, and teardown before provisioning. Do not modify existing production resources. Follow [ADR-002](ADR-002-cloud-sandbox-isolation.md) for cloud isolation.

## Roadmap and Handoff Checkpoint

- [ ] Complete all DSO-TAP competencies.
- [ ] At the final DSO-TAP checkpoint, explicitly revisit this ADR and initiate planning for the AWS DevSecOps Rebuild.
- [ ] Review AWS architecture, cost estimates, security boundaries, and cleanup plan before implementation.
- [ ] Rebuild the Software Factory pipeline on AWS and verify build, test, scan, publish, deployment, GitOps reconciliation, and monitoring.
- [ ] Compare local and AWS architectures for portability, security, scalability, operational complexity, and cost.

The AWS rebuild is deferred, not implemented or scheduled. This ADR does not authorize cloud spending or changes to production.

## Related Evidence

- [Software Factory](../../CI-CD/Software-Factory/README.md)
- [Continuous Integration](../../CI-CD/Continuous-Integration/README.md)
- [Continuous Delivery](../../CI-CD/Continuous-Delivery/README.md)
- [Continuous Deployment](../../CI-CD/Continuous-Deployment/README.md)

**Learn locally. Deploy globally. Design for portability.**
