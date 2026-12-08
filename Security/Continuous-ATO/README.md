# Continuous ATO

## Demonstration Requirement
Explain what ATO approvals are and why they are needed?

## Quick Navigation & Live Evidence
- [ATO definition](#ato-definition)
- [Why approvals are needed](#why-approvals-are-needed)
- [Continuous ATO](#continuous-ato)
- [Related security evidence](../Automated-Security-Testing/README.md)
- [Software Factory](../../CI-CD/Software-Factory/README.md)
- [NIST RMF reference](https://csrc.nist.gov/pubs/sp/800/37/r2/final)

Dedicated application source, tests, workflow badge, run records and registry: N/A for this conceptual competency. Related lab evidence is illustrative, not an authorization package.

## Third-Grade Analogy
A new school needs permission to open. Safety inspectors check doors, alarms and exits. An authorized official reviews remaining risks and decides whether the school may open. Ongoing inspections help keep the school safe. Continuous ATO resembles maintaining current safety evidence rather than relying solely on an earlier inspection.

| Term | Analogy |
|---|---|
| System | School |
| Security controls | Safety equipment |
| STIG | Safety handbook |
| SAST | Blueprint inspection |
| DAST | Finished building inspection |
| Authorizing Official (AO) | Authorized decision-maker |
| ATO | Permission to open |
| Residual risk | Remaining safety concerns |
| Continuous monitoring | Ongoing inspections |
| cATO | Continued authorization supported by current evidence |

## ATO Definition
Authorization to Operate (ATO) is a formal risk-based decision by an Authorizing Official to permit an information system to operate under specified conditions. The official evaluates security and privacy risks and accepts residual risk within their authority. An ATO does not certify that a system has zero risk.

## Why Approvals Are Needed
- Security: evaluate the adequacy of controls.
- Compliance: address applicable government requirements.
- Risk management: identify, assess and manage residual risk.
- Accountability: establish responsibility for risk acceptance.
- Mission assurance: protect mission operations.
- Authorization: formally permit operation within the authorized scope and conditions.

## Risk Management Framework
NIST RMF comprises Prepare, Categorize, Select, Implement, Assess, Authorize and Monitor. Authorization is a risk decision informed by assessment evidence; monitoring continues after authorization. Typical evidence includes a system security plan, assessment results and plans of action and milestones where applicable.

## Continuous ATO
Continuous Authorization to Operate (cATO) uses continuous monitoring, current security evidence and ongoing risk assessment to support continued operation and frequent software delivery within authorized boundaries and conditions. In DoD contexts, continuous monitoring, active cyber defense and secure software supply chain practices are important considerations. Automation supports evidence collection but does not replace the AO or authorize unrestricted changes.

| Aspect | Traditional authorization | Continuous authorization |
|---|---|---|
| Evidence | Formal assessment packages and monitoring records | Continuously refreshed evidence |
| Monitoring | Required ongoing monitoring | Greater emphasis on timely visibility and automation |
| Changes | Subject to authorization and change procedures | Frequent changes within approved conditions |
| Accountability | AO risk decision | AO risk decision remains necessary |

## Connection to Completed Labs
Software Factory, CI/CD, GitOps, automated builds, unit tests, deployment verification, TDD and SAST provide examples of evidence-producing practices. The Bandit lab recorded three initial findings and zero findings after remediation. These separate educational demonstrations are not an integrated cATO environment or proof of compliance.

## Steps Taken
Reviewed ATO terminology, purpose, RMF steps, continuous authorization and the relationship to previously completed labs. Reviewed and approved the conceptual explanation before publishing this document.

## Lessons Learned
Authorization is risk acceptance, not a guarantee of security. Continuous monitoring is important in both approaches. Automated evidence supports but does not replace human accountability. Changes outside authorized conditions may require additional review.

## How to Explain It
An ATO is a formal decision by an Authorizing Official to permit system operation based on assessment and acceptance of residual risk. It supports security, compliance, accountability and mission assurance. Continuous ATO uses current evidence and ongoing risk assessment to support continued operation and delivery within authorized conditions.

## References
- [NIST SP 800-37 Rev. 2](https://csrc.nist.gov/pubs/sp/800/37/r2/final)
- [NIST Risk Management Framework](https://csrc.nist.gov/projects/risk-management/about-rmf)
- [DoD CIO](https://dodcio.defense.gov/)

## Scope and Limitations
Conceptual demonstration only. No actual authorization request, approval, compliance assessment, cATO implementation or cloud provisioning was performed. Organization-specific policies and current internal requirements were not verified. No technical troubleshooting was required.

## Checkpoint
**PASS — the single conceptual demonstration requirement was addressed and the learning review approved.** This is a learning checkpoint, not an official authorization or evaluator certification.
