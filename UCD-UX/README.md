# UCD/UX

## Quick Navigation & Live Evidence
[![Software Factory](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml/badge.svg)](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)

- [1) Explain what UCD/UX is and how it supports DevSecOps](01-ucd-ux-and-devsecops.md)
- [2) Demonstrate ability to create a Journey Map for a project's user experience](02-user-journey-map.md)
- [Application source and documentation](../CI-CD/Software-Factory/)
- [Workflow configuration](../.github/workflows/software-factory.yml)
- [Deployment configuration and script](../CI-CD/Continuous-Deployment/)
- [Workflow dashboard](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)
- [Deployment run](https://github.com/winniechia/DSO-TAP/actions/runs/46579682940)
- [Container registry](https://github.com/users/winniechia/packages/container/package/dso-tap-software-factory)
- [Implementation history](https://github.com/winniechia/DSO-TAP/commits/main/CI-CD/Software-Factory/)
- New application code or infrastructure: N/A for this competency.

## Third-Grade Analogy
A school designs a playground around children's needs, makes safety checks easy to follow and improves the experience after observing how children use it.

| Analogy | Technical term |
|---|---|
| Understanding children's needs | UCD |
| Experience of playing | UX |
| Playground equipment | UI |
| Entire visit | Journey Map |
| Safety throughout | DevSecOps |

## Steps Taken
Reviewed UCD and UX concepts, defined a developer persona, inspected the existing workflow and deployment script, corrected the actual stage sequence, created current and future journey maps, and proposed evaluation criteria. Reviewed learning outcomes before publication.

## Lessons Learned
Make the secure path easy to follow. Distinguish human experience from system process flow and observed evidence from design hypotheses. Use clear documentation, feedback and automation to reduce friction while preserving controls.

## How to Explain It to an Evaluator
UCD is an iterative design process; UX is the experience of using a system. I applied these concepts to the Software Factory by mapping the developer journey and identifying how automated checks and clear evidence can support secure delivery.

## 30-Second Demo
Open the journey map and show the eight stages. Open the workflow to demonstrate tests before build, Trivy scanning and conditional publication. Open the deployment script to show context, digest, rollout and health checks. Explain proposed improvements and unmeasured UX targets.

## Assessment
Both requirements: **PASS — learning and design demonstration (2/2)**. No new cloud resources or application changes. No formal user research, measured usability improvements or production deployment. Formal evaluator acceptance pending.
