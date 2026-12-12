# 2) Demonstrate ability to create a Journey Map for a project's user experience

## Quick Navigation & Live Evidence
- [Competency index](README.md)
- [Workflow](../.github/workflows/software-factory.yml)
- [Software Factory](../CI-CD/Software-Factory/README.md)
- [Deployment script](../CI-CD/Continuous-Deployment/deploy.sh)
- [Workflow runs](https://github.com/winniechia/DSO-TAP/actions/workflows/software-factory.yml)
- [Successful deployment run](https://github.com/winniechia/DSO-TAP/actions/runs/46579682940)

## Third-Grade Analogy
A student makes a toy, submits it for testing, packs it, passes a safety inspection and receives confirmation that it arrived in the correct classroom. A journey map describes what the student needs and feels, not just what the school does.

| Analogy | Technical term |
|---|---|
| Student | Persona |
| Classroom visit | Journey |
| Confusing instructions | Pain point |
| Teacher's feedback | Touchpoint |
| Easier next visit | Future-state design |

## Steps Taken
1. Defined a hypothetical developer persona familiar with coding and Git but learning DevSecOps.
2. Identified the goal: deliver working, secure code with clear feedback.
3. Inspected the workflow and deployment script and corrected the sequence to test before build.
4. Mapped current actions, needs, potential pain points and estimated emotions.
5. Designed a future-state journey and proposed measurable success criteria.

## Current-State Journey Map
Emotions and pain points are hypotheses, not interview findings.

| Stage | Action / touchpoint | Need | Potential pain | Estimated emotion | Implemented support |
|---|---|---|---|---|---|
| Develop | Edit source | Clear requirements | Ambiguous acceptance | Positive | Source and documentation |
| Commit | Git commit | Correct files | Accidental inclusion | Positive | Version control |
| Push / PR | GitHub | Predictable validation | Authentication or trigger confusion | Neutral | Workflow triggers |
| Test | Actions logs | Understand failures | Unclear test errors | Concerned | pip check and pytest |
| Build | Docker logs | Reproducible artifact | Dependency errors | Neutral | Automated build and export |
| Scan | Trivy output | Understand risk | Difficult remediation | Concerned | HIGH/CRITICAL gate |
| Publish and deploy | GHCR and kind | Correct release and environment | Deployment failure | Neutral | Verified artifact, digest and context checks |
| Verify | Rollout and smoke test | Confidence | Hard-to-find evidence | Positive | Configured digest comparison, HTTP 200 and healthy response |

PRs run validation; publishing and deployment occur only on pushes to main. The temporary Kubernetes cluster is cleaned up afterward. The workflow uploads the scanned image archive and loads it for publication rather than rebuilding it.

## Future-State Journey Map
| Stage | Proposed experience | Security consideration | Expected emotion |
|---|---|---|---|
| Develop | Guided requirements and onboarding | Secure coding guidance | Positive |
| Commit | Clear checklist and secret detection | Prevent sensitive commits | Positive |
| Push / PR | Clear trigger and status guidance | Access controls | Confident |
| Test | Actionable failure summaries | Required quality checks | Confident |
| Build | Troubleshooting guidance | Controlled build | Confident |
| Scan | Prioritized remediation guidance | Vulnerability gate retained | Confident |
| Publish and deploy | Visible release status | Digest and environment checks | Confident |
| Verify | Easy evidence navigation | Rollout and health checks | Positive |

Automated tests, builds, scanning, publication, deployment and health checks already exist. Enhanced onboarding, secret detection and remediation guidance are proposals, not newly implemented features.

## Proposed Success Criteria
| Metric | Target |
|---|---|
| Onboarding time | At most 30 minutes |
| Identify failure cause | At most 2 minutes |
| Locate evidence | At most 1 minute |
| Required checks executed | 100% |
| Failed required checks block release | 100% |
| Task completion | At least 95% |
| Satisfaction | At least 4/5 |

Measure through representative user tasks, observation, workflow logs and feedback. None of these targets has been measured.

## Lessons Learned
A process flow describes system actions; a journey map describes human experience across touchpoints. Security and usability can reinforce each other. Evidence accessibility and actionable errors matter. Iterate using real feedback rather than treating assumed emotions as findings.

## How to Explain It to an Evaluator
I created current-state and future-state journey maps for the Software Factory developer experience, from code development through deployment verification. I identified needs, potential pain points, estimated emotions, security controls and improvement opportunities. I proposed measurable criteria while distinguishing demonstrated capabilities from unvalidated design assumptions.

## Assessment
**PASS — journey-map demonstration.** No formal interviews, usability tests or measured UX improvements. Deployment is a temporary test environment, not production. The script compares the configured deployment image digest, not an independently inspected runtime image ID. A previously demonstrated temporary branch ruleset is not claimed to remain active. Formal evaluator acceptance is pending.
