# ADR-002: Cloud Sandbox Isolation

- Date: 2026-12-11
- Status: Accepted (user approved)
- Scope: All DSO-TAP cloud labs

## Decision

Retain the local-first approach in [ADR-001](ADR-001-cloud-independent-devsecops.md). For competencies explicitly requiring cloud deployment, use a dedicated sandbox region, isolated network, restricted identity and independent infrastructure state. Regional separation supplements IAM controls; it is not an account-level security boundary.

## Mandatory Pre-Deployment Isolation Check

- [ ] Privately inventory existing workloads and verify the intended account and region.
- [ ] Select a region separate from production workloads and obtain user approval.
- [ ] Verify a dedicated IAM role, MFA and temporary credentials; do not use administrator credentials for provisioning.
- [ ] Restrict write permissions to the approved region and necessary sandbox resources. Prevent unauthorized retagging and modification of existing resources.
- [ ] Use a dedicated VPC and explicitly review connectivity and exposure.
- [ ] Configure project cost allocation tags and verify budget monitoring. Budgets are alerts, not hard spending caps.
- [ ] Isolate Terraform state and exclude credentials, state and sensitive plans from version control.
- [ ] Perform positive and negative authorization tests, including cross-region write denial and existing-resource protection.
- [ ] Review the deployment plan and obtain explicit approval before provisioning.
- [ ] Verify deployed resources and security controls; privately verify existing workload health.
- [ ] Review teardown, remove temporary resources, independently verify cleanup and review delayed billing data.

## Lessons Learned

The initial region selection was made before completing the workload inventory. This was discovered during plan review, before provisioning. The corrective action is to verify regional separation before configuring permissions or generating deployment plans, invalidate obsolete plans and repeat affected authorization tests after any policy change.

## Documentation and Evidence

Record sandbox-only architecture, sanitized test results, limitations and cleanup evidence. Keep unrelated workload identities, locations, identifiers and operational details out of public documentation. Record this checklist in the final DSO-TAP consistency audit.

## Implementation Status

This standard is approved. Sandbox region selection, final authorization, budget verification, deployment and cleanup remain subject to the checklist. This ADR does not authorize cloud spending or changes to existing workloads.
