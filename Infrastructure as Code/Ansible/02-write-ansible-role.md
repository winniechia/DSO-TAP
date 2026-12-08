# 2) demonstarte ability to write an ansible role to reduce repetition in code

## Quick Navigation & Live Evidence

[Index](README.md) | [Requirement 1](01-run-ansible-playbook.md) | [Development](development.yml) | [Production](production.yml) | [Tasks](roles/webserver/tasks/main.yml) | [Defaults](roles/webserver/defaults/main.yml) | [Handler](roles/webserver/handlers/main.yml) | [Template](roles/webserver/templates/index.html.j2)

[PR #10](https://github.com/winniechia/DSO-TAP/pull/10) | [Implementation](https://github.com/winniechia/DSO-TAP/commit/82bf7a9) | [Merge](https://github.com/winniechia/DSO-TAP/commit/116dc5e)

CI workflow, registry and automated test reports: N/A for this local lab.

## Rebuild instructions

From the repository root, enter `Infrastructure as Code/Automation-Tools`. If the environment is absent, run:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/ansible-galaxy collection install -r requirements.yml -p ./collections
cd ../Ansible
```

From the Ansible directory, with Docker running and names/ports available:

```bash
docker run -d --name dso-tap-ansible-dev -p 127.0.0.1:8093:80 ubuntu:24.04 sleep infinity
docker run -d --name dso-tap-ansible-prod -p 127.0.0.1:8094:80 ubuntu:24.04 sleep infinity
../Automation-Tools/.venv/bin/ansible webservers -m ansible.builtin.raw -a 'command -v python3 || (apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y python3)'
../Automation-Tools/.venv/bin/ansible webservers -m ansible.builtin.ping
```

Run the requirement-specific commands below in order (standalone first, then roles). After both demonstrations, remove only the two lab containers:

```bash
docker rm -f dso-tap-ansible-dev dso-tap-ansible-prod
docker ps -a
```

The consolidated rebuild procedure was not independently rerun. Ubuntu tags and apt packages are not immutable.

## Third-Grade Analogy

A school prepares many classrooms using one standard instruction package. Each classroom supplies its own name rather than rewriting the entire manual.

| Term | Analogy |
|---|---|
| Role | Shared preparation package |
| Playbook | Classroom work order |
| Tasks | Shared instructions |
| Defaults | Standard settings |
| Overrides | Classroom-specific settings |
| Template | Reusable classroom sign |
| Handler | Update only when notified |
| Idempotency | Leave a prepared classroom unchanged |
| DRY | Maintain one instruction package |

## Steps Taken

1. Created roles/webserver with tasks, defaults, handlers and templates.
2. Defined package, service, document root, title and environment defaults.
3. Centralized installation, page deployment and service startup using variables.
4. Created one Jinja2 template using title, environment and inventory hostname.
5. Defined a reload handler using the service module.
6. Added server_tokens off in /etc/nginx/conf.d/dso-tap-security.conf with notify.
7. Added nginx -t with changed_when: false before the handler runs.
8. Created development.yml and production.yml referencing the same role and overriding title and environment.
9. Validated both playbooks, ran them, checked HTTP headers and content, then repeated execution.
10. Removed both lab containers and verified the original nine remained (two running, seven stopped).
11. Committed nine files, pushed the branch, merged PR #10 and verified clean synchronized main.

```bash
../Automation-Tools/.venv/bin/ansible-playbook development.yml production.yml --syntax-check
../Automation-Tools/.venv/bin/ansible-playbook development.yml production.yml
curl -fsS -i http://127.0.0.1:8093
curl -fsS -i http://127.0.0.1:8094
../Automation-Tools/.venv/bin/ansible-playbook development.yml production.yml
```

## Actual Evidence

| Metric | Development first | Production first | Development repeat | Production repeat |
|---|---:|---:|---:|---:|
| ok | 7 | 7 | 6 | 6 |
| changed | 3 | 5 | 0 | 0 |
| unreachable | 0 | 0 | 0 | 0 |
| failed | 0 | 0 | 0 | 0 |
| Handler executed | Yes | Yes | No | No |

All recaps reported zero skipped, rescued and ignored. Development already had Nginx installed and running; production required both changes. Both returned HTTP/1.1 200 OK and Server: nginx.

| Page field | Development | Production |
|---|---|---|
| Title | Development Web Server | Production Web Server |
| Environment | Development | Production |
| Server | dso-tap-ansible-dev | dso-tap-ansible-prod |

Both pages displayed Managed by a reusable Ansible Role.

## Code Repetition Reduction

Two hypothetical copies of five tasks would require ten task definitions. The implemented environment playbooks reference five shared definitions: 50% fewer task definitions in this illustrative comparison, not a measured reduction in total source lines. The standalone demonstration is retained separately.

## Lessons Learned

- DRY and modularity centralize maintenance.
- Play-level variables override role defaults; one template produces distinct pages.
- Changed configuration notifies a handler; unchanged configuration does not.
- nginx -t validates configuration before reload; HTML changes alone do not require reload.
- Zero changes on repeat demonstrates idempotency under the tested conditions.
- server_tokens off reduces version disclosure, not all server identification.

## How to Explain It to an Evaluator

I centralized five reusable configuration tasks into one webserver role. Two playbooks invoked that role with different variables and both returned HTTP 200 with environment-specific content. A handler reloaded Nginx following configuration changes. Repeated execution returned zero changes on both nodes without triggering the handler, demonstrating reusability and idempotency.

## Problems and Limitations

DSA deprecation warning persisted without failure. The lab reused the prior virtual environment and collections. Production is simulated locally. No pre-change HTTP header was recorded, no full security assessment was performed, and invalid configuration rollback was not implemented. The role is Nginx-specific despite parameterized package/service names. Default title/environment fallback was not separately executed. Existing container application functionality was not independently retested. No dedicated CI pipeline or fresh rebuild was verified.

## Acceptance Assessment

PASS: shared role executed successfully in two environments, variable overrides and HTTP responses verified, conditional reload and zero-change repeat observed, and lab containers removed.
