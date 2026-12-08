# Packer

## Competency Requirement

Demonstrate ability to use packer to customize image

**Technical demonstration: PASS (local Docker lab, December 8, 2026).**

## Quick Navigation & Live Evidence

- [Packer template](image.pkr.hcl)
- [Shell provisioner](scripts/provision.sh)
- [Customized HTML](files/index.html)
- [Implementation pull request #11](https://github.com/winniechia/DSO-TAP/pull/11)
- [Implementation commit](https://github.com/winniechia/DSO-TAP/commit/8db58c0)
- [Merge commit](https://github.com/winniechia/DSO-TAP/commit/dbb771e)
- [Cloud-independent architecture decision](../../docs/architecture-decisions/ADR-001-cloud-independent-devsecops.md)

CI workflow, dynamic status badge, automated test dashboard and registry: N/A for this local lab. The image was deleted after testing; the evidence below records observed terminal results rather than a live service.

## Third-Grade Analogy

Imagine a school preparing backpacks for 100 students. Instead of filling each empty backpack individually, a factory follows a blueprint to manufacture backpacks already containing books, pencils and a name card. Each student receives a ready-to-use backpack. Packer is the factory that creates preconfigured images.

| Analogy | Technical term | Lab example |
|---|---|---|
| Factory | Packer | Packer 1.16.3 |
| Manufacturing machine | Builder plugin | Docker 1.1.5 |
| Empty backpack | Base image | Ubuntu 24.04 |
| Blueprint | HCL template | image.pkr.hcl |
| Adding books and pencils | Shell provisioner | Install Nginx |
| Adding a name card | File provisioner | Custom HTML |
| Product label | Post-processor | Docker tag |
| Completed backpack | Customized image | dso-tap-packer-nginx:1.0.0 |
| Distributing backpacks | Deployment | Two containers |
| Checking contents | Functional testing | HTTP 200 and expected HTML |

## Steps Taken

1. Checked Packer availability; the executable was initially missing.
2. Installed prerequisites, imported the HashiCorp APT signing key, inspected its fingerprint and checked Ubuntu 26.04 (resolute) repository metadata availability using HTTPS. The metadata returned HTTP 200.
3. Configured the APT repository with signed-by, ran sudo apt-get update without reported signature errors, checked apt-cache policy packer and installed packer=1.16.3-1. Verified packer version.
4. Created the iac/packer-image-customization branch and lab directories.
5. Created the HCL template with the Ubuntu 24.04 Docker builder, shell and file provisioners, image commit, runtime CMD, exposed port 80 and docker-tag post-processor.
6. Created the shell script to install Nginx, run nginx -t and clean package caches. Created the customized HTML.
7. Ran packer init . and installed Docker plugin 1.1.5.
8. Ran packer fmt . and packer validate .; validation returned "The configuration is valid."
9. Ran packer build .; provisioning, HTML upload, image commit and tagging succeeded in 12.781 seconds.
10. Inspected image metadata and confirmed the expected CMD, port and image ID.
11. Started two independent containers on loopback ports 8095 and 8096 without additional software installation.
12. Inspected both containers and verified running status and identical image IDs.
13. Used curl to verify HTTP 200 and expected HTML on both endpoints.
14. Removed both lab containers, checked the remaining container inventory and deleted the customized image.
15. Committed and pushed three implementation files (66 insertions), created PR #11 and merged it into main. GitHub reported CLEAN and MERGEABLE with no CI checks.
16. Verified local and remote feature branch deletion and clean local main tracking origin/main.

## Actual Technical Evidence

| Metric | Observed result |
|---|---|
| Packer | 1.16.3 |
| Docker plugin | 1.1.5 |
| Base image | ubuntu:24.04 |
| Base pull digest | sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391 |
| Nginx package | 1.24.0-2ubuntu7.21 |
| Build duration | 12.781 seconds |
| Image size reported by inspect | 32,256,656 bytes |
| Image tag | dso-tap-packer-nginx:1.0.0 |
| Image ID | sha256:2351bef272cc543840ac215637dd2db111492fce671c2536a69c93446111b1ac |
| Architecture / OS | amd64 / linux |
| CMD | nginx -g 'daemon off;' |
| Exposed port | 80/tcp |
| Container status | Both running |
| Image identity | Both matched the full build image ID |
| HTTP tests | 2/2 HTTP 200 OK |
| HTML | Expected customized content, 379 bytes on both |
| Cleanup | Both test containers and temporary build container absent; customized image deleted |
| Remaining inventory | Nine previously recorded containers present, two running and seven stopped |
| Implementation | 8db58c0; PR #11; merge dbb771e |

## Rebuild and Verify

Prerequisites: Packer, running Docker engine, network access and available loopback ports 8095 and 8096. Use unique lab names and check for existing resources before running these commands. Run from the repository root:

```bash
cd "Infrastructure as Code/Packer"
packer version
packer init .
packer fmt .
packer validate .
packer build .
docker image inspect dso-tap-packer-nginx:1.0.0
docker run -d --name dso-tap-packer-web1 -p 127.0.0.1:8095:80 dso-tap-packer-nginx:1.0.0
docker run -d --name dso-tap-packer-web2 -p 127.0.0.1:8096:80 dso-tap-packer-nginx:1.0.0
docker inspect --format 'Name={{.Name}} Status={{.State.Status}} ImageID={{.Image}}' dso-tap-packer-web1 dso-tap-packer-web2
curl -fsS -i http://127.0.0.1:8095/
curl -fsS -i http://127.0.0.1:8096/
```

Check both responses for HTTP 200 and the heading "DSO-TAP Packer Customized Image". Compare both container image IDs with the newly built image ID, not necessarily the historical ID above.

Remove only resources created by this lab:

```bash
docker rm -f dso-tap-packer-web1 dso-tap-packer-web2
docker ps -a
docker image rm dso-tap-packer-nginx:1.0.0
```

The base image, tools and source files are retained. These rebuild instructions have not been independently rerun after cleanup.

## Problems Encountered and Resolution

| Observation | Explanation and response |
|---|---|
| Packer command not found | Installed Packer through HashiCorp APT. |
| Ubuntu repository compatibility uncertain | Checked resolute metadata and package availability before installation. |
| apt-utils warning | Minimal container environment; package installation completed. |
| policy-rc.d denied execution of start | Automatic service startup was blocked during provisioning. The image CMD starts Nginx at runtime; both HTTP tests passed. |

No fatal image build errors occurred.

## Lessons Learned

- **Build once, deploy many times:** Install and configure software during image creation, then reuse the artifact for multiple deployments.
- **Build time versus runtime:** Packer installs Nginx and copies HTML; Docker starts Nginx and serves requests.
- **Immutable infrastructure:** Replacing instances with newly built images can reduce configuration drift. Containers themselves are not necessarily immutable.
- **Tag versus image ID:** Tags can be reassigned. Comparing actual image IDs establishes that both containers originated from the same image artifact.
- **Validation versus functional testing:** init installs plugins, fmt standardizes formatting, validate checks configuration, build creates an artifact, inspect verifies metadata and curl checks actual HTTP behavior.
- **Scoped cleanup:** Remove only lab resources rather than pruning shared Docker infrastructure.

## Terraform vs. Ansible vs. Packer

| Tool | Primary purpose | AWS example | Analogy |
|---|---|---|---|
| Terraform | Provision infrastructure | Create VPC and EC2 | Build the school |
| Ansible | Configure and maintain systems | Configure EC2 | Organize backpacks |
| Packer | Build preconfigured images | Create customized AMI | Manufacture ready-to-use backpacks |

One possible workflow is Packer builds an image, Terraform provisions infrastructure using that image, and Ansible applies additional configuration or maintenance. Packer can also use Ansible as a provisioner. The tools complement each other.

## How to Explain It to an Evaluator

I demonstrated image customization using HashiCorp Packer with a Docker builder, shell provisioner and file provisioner. I installed and validated Nginx, included customized web content and tagged the resulting image. I launched two independent containers from the same image, confirmed their identical image IDs and verified HTTP 200 with the expected content without additional software installation. This demonstrated automated image customization and consistent deployment.

## 30-Second Demo Summary

I used Packer to build a customized Ubuntu Docker image with Nginx and a custom webpage. The build completed in 12.781 seconds. Two independent containers used the identical image ID and both returned HTTP 200 with the expected webpage. I cleaned up the lab resources and merged the implementation through PR #11.

## Scope and Limitations

- Local Docker demonstration only; no AWS AMI or AWS resources created.
- Formal evaluator acceptance of Docker-based image customization is unconfirmed.
- No automated CI testing, vulnerability scan or production security assessment.
- APT accepted signed repository metadata, but independent verification of the imported GPG fingerprint was not completed.
- Base image tag, plugin version range and Nginx package are not fully pinned; identical rebuilds are not guaranteed.
- No independent fresh rebuild after cleanup.
- Existing container inventory was compared with the previous lab, not a fresh pre-build snapshot; existing application functionality was not retested.
- The image is a functional demonstration, not a hardened production artifact.

## Final Technical Assessment

**PASS:** The local technical demonstration satisfies the stated image customization objective within the documented scope. Hands-on verification completed 14/14 checkpoints. Formal evaluator acceptance remains pending.
