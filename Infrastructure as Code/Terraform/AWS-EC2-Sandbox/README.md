# Terraform — AWS EC2 Sandbox

## Competency Requirement

Demonstrate ability to use terraform to create EC2 in AWS sandbox

## Quick Navigation & Live Evidence

| Evidence | Link |
|---|---|
| Implementation | [PR #12](https://github.com/winniechia/DSO-TAP/pull/12) |
| Source commit | [197ca83](https://github.com/winniechia/DSO-TAP/commit/197ca83) |
| Merge | [89f11e1](https://github.com/winniechia/DSO-TAP/commit/89f11e1) |
| Configuration | [Provider](providers.tf), [Identity guard](identity.tf), [Network](network.tf), [EC2](main.tf), [Variables](variables.tf), [Outputs](outputs.tf) |
| Dependency lock | [Lock file](.terraform.lock.hcl) |
| Sensitive file exclusions | [.gitignore](.gitignore) |
| Architecture decisions | [ADR-001](../../../docs/architecture-decisions/ADR-001-cloud-independent-devsecops.md), [ADR-002](../../../docs/architecture-decisions/ADR-002-cloud-sandbox-isolation.md) |
| Deployment evidence | [Verified results](#deployment-evidence) |
| Cleanup evidence | [Verified cleanup](#cleanup-evidence) |
| CI workflow, registry and badge | N/A: no automated checks reported for this PR; no container registry used |
| Screenshots | [EC2 running](evidence/01-ec2-running.png), [EC2 tags](evidence/02-ec2-tags.png), [EBS encryption](evidence/03-ebs-encryption.png) |
| Evidence commit | [b1fbd5e](https://github.com/winniechia/DSO-TAP/commit/b1fbd5e) |

## Third-Grade Analogy

Imagine building a small house for a science experiment. A blueprint tells the builder what to construct. Before construction, the builder shows the proposed work. A work permit limits where and what the builder can build. After approval, the house is built and inspected. When the experiment ends, the builder removes only the structures belonging to the experiment.

Terraform is the builder, the configuration is the blueprint, and the state is the inventory of structures it manages.

### Technical Terminology Mapping

| Term | Analogy |
|---|---|
| Infrastructure as Code | Blueprint |
| Terraform | Builder |
| AWS provider | Construction company |
| Region | City |
| VPC | Private property |
| Subnet | Section of property |
| EC2 | House |
| EBS | Storage cabinet |
| Security group | Door lock |
| Route table | Road map |
| IAM role | Restricted work permit |
| MFA | Additional identity check |
| init | Prepare tools |
| validate | Check blueprint |
| plan | Proposed construction |
| apply | Perform approved work |
| state | Managed property inventory |
| destroy | Remove experimental structures |
| Budget | Spending alarm |
| Tags | Ownership labels |

## Architecture Overview

The December 11, 2026 lab used Terraform 1.17.3 on Ubuntu WSL2 and AWS provider 6.75.0.

```text
AWS CLI + MFA -> temporary sandbox role credentials
              -> credential_process -> Terraform
              -> us-east-1
                 Dedicated VPC (10.100.0.0/16)
                   Private subnet (10.100.1.0/24)
                     EC2 t3.micro / Amazon Linux 2023
                       Encrypted 8 GiB gp3 root volume
                     Security group: no ingress or egress rules
                 Route table: local route only
```

No public IP, internet gateway, NAT gateway, SSH key, instance profile or application deployment was required.

## Security Controls

- Provider account allowlist and explicit region.
- Role ARN precondition before infrastructure creation.
- MFA-backed temporary credentials through a dedicated CLI profile.
- IAM policy restricted EC2 operations by region, ownership tags, instance type, storage characteristics and intended private launch configuration.
- IMDSv2 required, standard CPU credits, encrypted root storage and deletion on termination.
- Project and Environment ownership tags, plus ManagedBy, Lab, Purpose and Temporary tags.
- Local state, saved plans, account variables and downloaded providers excluded from Git.

These are logical controls in a shared account, not an independent account security boundary.

## Prerequisites

Follow ADR-002 before any deployment. Inventory existing resources privately, approve the target region, configure a restricted MFA-backed role, verify positive and negative authorization tests, establish budget alerts and approve the plan. Do not substitute administrator credentials for the deployment role.

The lab used a source CLI profile named dso-tap-sandbox-profile and a separate Terraform profile named dso-tap-terraform-profile. Configure the latter with:

```ini
[profile dso-tap-terraform-profile]
credential_process = aws configure export-credentials --profile dso-tap-sandbox-profile --format process
region = us-east-1
output = json
```

Set the expected account ID privately in an ignored account.auto.tfvars file. Never publish actual credentials, account identifiers, state or plans. The role and policy must be configured separately; the Terraform source does not provision IAM or budgets.

## Steps Taken

1. Performed regional inventory before provisioning. Corrected the initial region selection and established ADR-002.
2. Created the dedicated IAM role and restricted policy, configured MFA-backed profiles and tested authorization using dry runs. Tagged creation in the intended region was allowed; tested out-of-region creation, untagged creation, retagging an existing default VPC and deletion without the required ownership were denied.
3. Established a USD 1 monthly regional budget with actual-cost alerts at 50%, 80% and 100%.
4. Installed Terraform and wrote the configuration. Initialized the provider, formatted and validated the files.
5. Resolved MFA authentication through the AWS CLI credential process. Installed jq to inspect JSON plans.
6. Removed the obsolete plan after correcting the region. Generated a new saved plan and reviewed resource scope, tags, network and storage controls.
7. Verified the assumed role and obtained approval before applying the saved plan.
8. Independently queried AWS for actual instance, volume, security group and route table settings.
9. Captured three console screenshots before cleanup.
10. Generated and inspected a saved destroy plan, obtained approval, applied it and verified cleanup.
11. Reviewed source and Git exclusions, committed eight implementation files and merged PR #12.

### Reproduction Commands

Run from this lab directory only after completing the prerequisites and obtaining deployment approval.

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan -out=sandbox.tfplan
terraform show -json sandbox.tfplan | jq '.resource_changes[] | {address, actions: .change.actions}'
aws sts get-caller-identity --profile dso-tap-terraform-profile
```

Inspect the full plan privately, including provider region, account, resource ownership, storage and network settings. Apply only the reviewed plan.

```bash
terraform apply sandbox.tfplan
```

Independently verify using AWS CLI describe-instances, describe-volumes, describe-security-groups and describe-route-tables in us-east-1 with the sandbox profile. Scope queries to the lab's tags or actual resource IDs. Capture sanitized evidence before cleanup.

```bash
terraform plan -destroy -out=sandbox-destroy.tfplan
terraform show -json sandbox-destroy.tfplan | jq '.resource_changes[] | {address, actions: .change.actions}'
```

Review exact deletion targets and obtain approval before running:

```bash
terraform apply sandbox-destroy.tfplan
terraform state list
```

Independently verify termination and absence of lab-owned volumes, interfaces, security groups, subnets, VPC and route tables. Preserve baseline infrastructure.

## Problems Encountered

| Problem | Resolution |
|---|---|
| Initial region selection did not adequately account for existing workloads | Stopped before provisioning, inventoried the intended region, corrected region configuration and policy, removed obsolete plan and established ADR-002 |
| Terraform reported an MFA AssumeRoleTokenProvider error | Used AWS CLI credential_process to supply temporary role credentials |
| jq was missing | Installed jq and inspected saved plans as JSON |
| Project tag budget filter was unavailable | Used a regional budget instead; this is not project-exclusive |
| Default security groups remained after cleanup | Verified the remaining target-region VPC was the existing default VPC and preserved it |

## Deployment Evidence

Observed Terraform results (transcribed from the lab terminal, not a live resource dashboard):

```text
Plan: 5 to add, 0 to change, 0 to destroy.
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

Five Terraform-managed objects consisted of four AWS resources (VPC, subnet, security group and EC2) and one local terraform_data guard. AWS also created implicit supporting resources.

| Independent AWS verification | Observed result |
|---|---|
| Instance state | running |
| Instance type | t3.micro |
| Private IP | 10.100.1.107 |
| Public IP | null |
| IMDSv2 | required |
| Root volume | 8 GiB gp3, encrypted, in-use |
| Delete on termination | true |
| Volume ownership tags | All six expected tags present |
| Security group ingress / egress | Empty / empty |
| Route table | Active local route for 10.100.0.0/16 only |

Standard CPU credits were verified in the plan, not independently queried after deployment. Screenshots captured before cleanup were sanitized and published in commit b1fbd5e.

| Visual evidence | Observed configuration |
|---|---|
| [EC2 running](evidence/01-ec2-running.png) | Running t3.micro, private IP, no public IP, IMDSv2 required |
| [EC2 tags](evidence/02-ec2-tags.png) | Project, Environment and ManagedBy ownership tags |
| [EBS encryption](evidence/03-ebs-encryption.png) | Attached, encrypted 8 GiB volume |

These are historical screenshots, not evidence of currently running infrastructure. The gp3 volume type was independently verified through AWS CLI.

## Cleanup Evidence

```text
Plan: 0 to add, 0 to change, 5 to destroy.
Apply complete! Resources: 0 added, 0 changed, 5 destroyed.
terraform state list: no output
```

| Independent check | Observed result |
|---|---|
| Lab EC2 | terminated |
| Root EBS volume | absent |
| Lab network interfaces | [] |
| Lab security groups | [] |
| Lab subnets | [] |
| Lab VPC | [] |
| Lab route tables | [] |
| Target-region baseline VPC | One existing default VPC, available |
| Target-region baseline security group | One default security group |

The IAM role, policy, CLI profiles and budget were intentionally retained with approval for subsequent training. No additional compute deployment was required.

## Cost Management

A USD 1 monthly regional budget was established before deployment. It is an alert mechanism, not a spending cap. The small instance, standard CPU credits, private network without NAT or public IP, and prompt cleanup reduced cost exposure. The final billed amount has not been confirmed.

## Lessons Learned

- Inventory and isolation must precede infrastructure deployment.
- Least privilege and temporary credentials reduce automation risk.
- A successful plan is not sufficient; inspect its contents before approval.
- Verify actual infrastructure independently of Terraform's success message.
- Capture evidence before destroying temporary resources.
- Cleanup means restoring the intended baseline, not deleting everything.
- Default VPCs and their default security groups are region-specific; creating a VPC in one region does not create security groups across other regions.
- Protect state and saved plans even when variables are marked sensitive.
- Cost awareness belongs throughout the infrastructure lifecycle.

## How to Explain It to an Evaluator

I used Terraform to provision an EC2 instance in an AWS sandbox. Before deployment, I inventoried the target region, configured a restricted MFA-backed role and established budget alerts. I defined the network, instance and encrypted storage as code, reviewed the plan, and applied it only after approval. I independently verified the actual AWS resources, captured evidence, and executed a reviewed destroy plan. Finally, I confirmed that the temporary resources were removed while existing default infrastructure was preserved.

## 30-Second Demo Summary

I provisioned a private EC2 instance using Terraform with account, region and IAM identity safeguards. The instance used IMDSv2 and encrypted gp3 storage. I reviewed the plan before deployment, independently verified the AWS configuration, and captured evidence before cleanup. Terraform successfully created and destroyed all five managed objects, and AWS checks confirmed that the temporary infrastructure was removed.

## Limitations

- Shared-account isolation is not equivalent to a separate account.
- Regional inventory and authorization tests were scoped, not exhaustive. Some denied dry-run outcomes were confirmed verbally rather than preserved as complete logs.
- IAM policy was not independently retrieved or exhaustively audited; regional Describe permissions and permitted AMIs are broader than the specific lab.
- No runtime connectivity test or application deployment was performed. Empty security group rules do not block every AWS special-purpose network flow; the source description is shorthand.
- The latest matching AMI is not pinned. A second fresh rebuild was not performed.
- HashiCorp signing-key fingerprint was not independently verified.
- No CI checks were reported for the implementation PR.
- Final billing and independent health verification of existing workloads remain outstanding.
- Published screenshots are sanitized historical evidence; raw screenshots are excluded from the repository.
- Formal evaluator acceptance of the sandbox and competency remains unverified.

## Final Assessment

**Hands-on requirement: PASS based on observed provisioning and cleanup.** The implementation is merged and the verified results are documented. Sanitized visual evidence is published. Formal evaluator acceptance remains pending. This assessment does not claim a comprehensive security audit or formal authorization.
