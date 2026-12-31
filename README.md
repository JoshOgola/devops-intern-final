# DevOps Intern Final Assessment

[![CI](https://github.com/JoshOgola/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/JoshOgola/devops-intern-final/actions/workflows/ci.yml)

**Author:** Joshua Elaye Ogola

**Assessment Date:** 9 December 2026

**Submission Date:** 12 December 2026

## Project Overview

This project demonstrates an end-to-end DevOps deployment pipeline for a containerised NGINX web application.

The implementation covers:

- Source Control with Git and GitHub
- Linux Shell Scripting
- Docker Containerisation
- Continuous Integration with GitHub Actions
- Application Orchestration with HashiCorp Nomad
- Log Aggregation with Grafana Loki
- Technical Documentation and Troubleshooting

## Project Status

Tasks 1–7 implemented. Final deployment, application health, and log aggregation verified successfully.

## Architecture

The pipeline connects source control, automated validation, image publishing, deployment and centralized logging.

```mermaid
flowchart TD
    A[Source Code - GitHub] --> B[GitHub Actions CI]
    B --> C[GitHub Container Registry - GHCR]
    C --> D[HashiCorp Nomad]
    D --> E[NGINX Application]
    E --> F[Nomad Allocation Logs]
    F --> G[Promtail]
    G --> H[Grafana Loki]
    H --> I[Grafana Explore]
```
## Prerequisites

The project was developed and tested in the following environment:

| Tool | Version |
|---|---|
| Operating System | Ubuntu on WSL2 |
| Docker Desktop | 4.97.0 |
| Docker Engine | 29.9.2 |
| Docker Compose | 5.6.1 |
| HashiCorp Nomad | 2.1.1 |
| HashiCorp Consul | 2.1.1 |
| ShellCheck | 0.11.0 |

GitHub Actions uses GitHub-hosted Ubuntu runners.

Docker is required to build and run the application. Nomad and Consul are required for the orchestration exercise. Docker Compose is used to run the monitoring stack.

## Quick Start

Follow these steps to clone the repository, build the application image and run the NGINX container locally.

**1. Clone the repository**

```bash
git clone https://github.com/JoshOgola/devops-intern-final.git
```
**2. Enter the project directory**

```bash
cd devops-intern-final
```
**3. Build the docker image**

```bash
docker build -f app/Dockerfile \
  --build-arg BUILD_SHA="$(git rev-parse --short HEAD)" \
  -t devops-intern-final:local .
```
**4. Start the application**

```bash
docker run -d --name devops-nginx -p 8080:8080 devops-intern-final:local
```
**5. Verify application health**

```bash
curl -i http://localhost:8080/healthz
```
Expected response:

```text
   HTTP/1.1 200 OK
   healthy
```
Open `http://localhost:8080/` in a browser to view the application.

For the complete CI/CD, Nomad deployment and centralized logging setup, follow the individual task sections below.


This Quick Start uses five main commands and deliberately starts with the local application. The later task sections document the complete deployment and monitoring pipeline.

## Tasks

1. Source Control
2. Linux Scripting
3. Containerisation
4. Continuous Integration
5. Nomad Orchestration
6. Grafana Loki
7. Documentation

## Task 1 — Source Control

### Repository

The project is maintained in a public GitHub repository:

- Repository: [devops-intern-final](https://github.com/JoshOgola/devops-intern-final)
- Owner: JoshOgola
- Default branch: `main`

### Git Workflow

Development followed an incremental feature-branch workflow. Changes were committed using conventional commit messages and merged into `main` through pull requests.

The following feature branches and pull requests were used:

| Feature branch | Pull request | Description |
|---|---|---|
| `feature/project-structure` | [PR #1](https://github.com/JoshOgola/devops-intern-final/pull/1) | Initial project structure and documentation |
| `feature/linux-scripts` | [PR #2](https://github.com/JoshOgola/devops-intern-final/pull/2) | Linux scripts, NGINX containerisation and CI pipeline |
| `feature/task7-documentation-and-final-verification` | [PR #3](https://github.com/JoshOgola/devops-intern-final/pull/3) | CI pipeline improvements, documentation and final verification |
| `feature/final-release-verification` | [PR #4](https://github.com/JoshOgola/devops-intern-final/pull/4) | Deployment verification and monitoring documentation |

### Commit History

The repository contains incremental commits documenting the implementation:

```text
30cd7ad chore: initialize devops assessment repository
391c939 docs: document assessment project structure
58a7b1b Merge pull request #1
0048655 feat: add system information script
a37c97f feat: add application health check script
6ee5ba3 feat: add non-root nginx application container
a8ba9a2 ci: add GitHub Actions build test and publish pipeline
926119f Merge pull request #2
781a823 feat: add Nomad nginx service deployment
525c34a feat: finalize CI pipeline and monitoring documentation
eeb1efa Merge pull request #3
974d22c docs: finalize deployment verification and monitoring
9fe9c01 Merge pull request #4
```

### Verification

Commands used to inspect the repository history and branches:

```bash
git branch -a
git log --oneline --decorate --graph --all
git status
```
## Task 2 — Linux System Administration and Scripting

### Implementation

Two executable shell scripts were created to demonstrate Linux system administration and application health monitoring.

**1. System Information — `scripts/sysinfo.sh`**

The script reports:

- Current user and effective UID.
- Hostname and Linux kernel release.
- System date and time in ISO 8601 format.
- Root filesystem disk usage.
- Available and used memory.
- Docker daemon availability and server version.

Run:

```bash
./scripts/sysinfo.sh
```

The script uses Bash strict mode (`set -euo pipefail`) and checks whether the required system utilities and Docker CLI are available before using them.

**2. Application Health Check — `scripts/healthcheck.sh`**

The health-check script is written for POSIX `sh`, uses `set -eu`, and accepts a URL argument. It defaults to `http://localhost:8080` when no URL is supplied.

It verifies that the application responds with HTTP 200 and returns a non-zero exit status when the application is unreachable or returns an unexpected status.

Run:

```bash
./scripts/healthcheck.sh
./scripts/healthcheck.sh http://localhost:8080/healthz
```

### Verification and Test Results

Both scripts were made executable and checked with ShellCheck.

The following checks were performed:

| Test | Expected result | Observed result |
|---|---|---|
| Shell script syntax validation | No syntax errors | Passed |
| ShellCheck | No warnings or errors | Passed |
| Health check against a reachable endpoint | HTTP 200 | Passed |
| Health check against an unavailable local port | Connection error and non-zero exit | Passed |

The health-check script was also verified to produce a diagnostic message when it cannot connect to the supplied URL.

### Result

The scripts provide reusable tools for inspecting the Linux environment and checking application availability. They are included in the repository under `scripts/`.

## Task 3 — Docker Containerisation

### Implementation

The application was containerised using a custom NGINX Docker image.

The Docker configuration is maintained in the repository:

- `app/Dockerfile`
- `app/index.html`
- `app/nginx.conf`

The implementation includes:

- Base image: `nginx:1.27.5-alpine3.21-slim`.
- Custom NGINX configuration listening on port `8080`.
- Non-root container execution using an unprivileged user.
- Custom `/healthz` endpoint returning HTTP 200.
- Docker `HEALTHCHECK` instruction to monitor container health.
- Build-time `BUILD_SHA` argument to identify the source revision in the served application page.
- NGINX access and error logs directed to standard output and standard error.

### Build the Docker Image

Build command:

```bash
docker build -f app/Dockerfile --build-arg BUILD_SHA="$(git rev-parse --short HEAD)" -t devops-intern-final:local .
```
The build argument embeds the current Git commit identifier in the application.

### Run the Container

```bash
docker run -d --name devops-nginx -p 8080:8080 devops-intern-final:local
```

### Application Verification

Check the application homepage:

```bash
curl -i http://localhost:8080/
```

Confirm the application title and embedded build revision:

```bash
curl -s http://localhost:8080/ | grep -E 'DevOps Intern Final Project|Build SHA'
```

Example output from the clean-clone verification:

```text
<title>DevOps Intern Final Project</title>
<h1>DevOps Intern Final Project</h1>
<p>Build SHA: <span id="build-sha">9fe9c01</span></p>
```

Check the health endpoint:

```bash
curl -i http://localhost:8080/healthz
```

The health endpoint returned:

```text
HTTP/1.1 200 OK
healthy
```

The application was also tested with an invalid path, which returned HTTP 404 as expected.

### Image Size and Container Health

The image size was inspected with:

```bash
docker images devops-intern-final
```

Observed image measurements:

| Measurement | Result |
|---|---:|
| Docker disk usage | 19.5 MB |
| Image content size | 5.46 MB |

The image disk usage was below the assessment's 60 MB limit. The container's Docker health status was also verified as healthy.

### Result

The NGINX application was successfully containerised using the specified NGINX Alpine slim image tag, non-root execution, custom health monitoring and build revision identification. The resulting image met the required size limit.

## Task 4 — Continuous Integration with GitHub Actions

### Implementation

A GitHub Actions workflow was created to automate code validation, Docker image building, application testing and publishing to GitHub Container Registry (GHCR).

Workflow file:

`.github/workflows/ci.yml`

The pipeline is triggered by:

- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

### Pipeline Jobs

**1. Lint Job**

- Shell script linting with ShellCheck.
- Dockerfile linting with Hadolint.

**2. Build, Test and Publish Job**

Builds the Docker image once using the GitHub commit SHA as the `BUILD_SHA` build argument. It starts a container from that image, checks application readiness, executes the health-check script and verifies the homepage.

On successful pushes to `main`, the same tested image is tagged and published to GHCR. Pull requests run validation and testing but do not publish images.

The workflow authenticates to GHCR using the repository's `GITHUB_TOKEN` and publishes:

- A commit-specific SHA tag.
- A `latest` tag.

The job has package write permission, while the login and publishing steps are restricted to pushes to `main`.

### Published Container Images

The workflow successfully published the application image to:

`ghcr.io/joshogola/devops-intern-final`

The final verified Nomad deployment used this immutable image tag:

- `sha-eeb1efaccbfd320166c4ae715d461ba07f78b2d0`

The workflow also generates a `latest` tag. The commit-specific SHA tag identifies the exact image revision used by the verified deployment, independently of the moving `latest` tag.

### Pipeline Verification

Pull-request validation confirmed that both the Lint job and the Build, Test and Publish job passed. The image publishing steps were skipped on pull requests by design because publishing is restricted to pushes to `main`. A successful main-branch run publishes the same image that passed testing to GHCR.

[View GitHub Actions workflow runs](https://github.com/JoshOgola/devops-intern-final/actions/workflows/ci.yml)

### Result

The CI/CD pipeline automates code quality checks, container build and application testing. Successful pushes to `main` publish version-identifiable Docker images to GHCR for deployment through Nomad.

## Task 5 — Orchestration with HashiCorp Nomad

### Implementation

Deployed the NGINX application from GitHub Container Registry (GHCR) using HashiCorp Nomad.

The job specification is located at:

`nomad/nginx-app.nomad.hcl`

The deployment uses:

- Job type: `service`
- Task group: `nginx` (one allocation)
- Task: `nginx`
- Driver: Docker
- Image: `ghcr.io/joshogola/devops-intern-final`
- Image tag: Configurable through the HCL variable `image_tag`
- CPU allocation: 100 MHz
- Memory allocation: 64 MiB
- Network: Dynamic host port named `http`, mapped to container port `8080`
- Consul service registration: `nginx-app`
- HTTP health endpoint: `/healthz`
- Health-check interval: 10 seconds
- Health-check timeout: 2 seconds
- Rolling deployment: `max_parallel = 1`
- Minimum healthy time: 10 seconds
- Healthy deadline: 2 minutes
- Automatic rollback: Enabled
- Restart and reschedule policies: Configured

### Validation

Command:

```bash
nomad job validate nomad/nginx-app.nomad.hcl
```

Observed result:

```text
Job validation successful
```

### Deployment planning

Command:

```bash
nomad job plan nomad/nginx-app.nomad.hcl
```

Initial planning result:

```text
+ Job: "nginx-app"
+ Task Group: "nginx" (1 create)
  + Task: "nginx" (forces create)

Scheduler dry-run:
- All tasks successfully allocated.
```

A subsequent plan showed that the existing deployment required no changes.

### Job submission

Command:

```bash
nomad job run -check-index 0 nomad/nginx-app.nomad.hcl
```

Observed result:

- Evaluation completed successfully.
- Allocation `35f88c71` was created.
- Deployment ID: `f133f41d`.
- Job version: `0`.

The `-check-index 0` option was used for the initial submission when the job's modify index was zero. For subsequent updates, use the current modify index reported by Nomad.

### Deployment status

Command:

```bash
nomad job status nginx-app
```

Observed result:

```text
Status      = running

Latest Deployment
ID          = f133f41d
Status      = successful
Description = Deployment completed successfully

Deployed
Task Group  Auto Revert  Desired  Placed  Healthy  Unhealthy
nginx       true         1        1       1        0
```

### Allocation status

Command:

```bash
nomad alloc status 35f88c71
```

Observed result:

```text
Client Status      = running
Deployment Health  = healthy

Allocation Addresses:
Label  Dynamic  Address
*http  yes      127.0.0.1:20507 -> 8080

Task Resources:
CPU        Memory
1/100 MHz  3.5 MiB/64 MiB

Total Restarts = 0
```

### Application health verification

Command:

```bash
curl -i http://127.0.0.1:20507/healthz
```

Observed result:

```text
HTTP/1.1 200 OK
Server: nginx/1.27.5
Content-Type: text/plain

healthy
```

This confirms that Nomad dynamically allocated host port `20507` and successfully routed traffic to port `8080` inside the NGINX container.

### Result

The Nomad job was validated, planned and deployed successfully. The deployment reached a healthy state with one running allocation, and the application's HTTP health endpoint returned `200 OK`.

The implementation is committed to the GitHub repository:

- Commit: `781a823`
- Commit message: `feat: add Nomad nginx service deployment`

### Final redeployment verification — 13 December 2026

After the latest changes were merged into `main`, the Nomad job was updated to deploy the published GHCR image:

```text
Image: ghcr.io/joshogola/devops-intern-final:sha-eeb1efaccbfd320166c4ae715d461ba07f78b2d0
```

The deployment completed successfully:

```text
Deployment ID = 3bbace9f
Status        = successful
Desired       = 1
Placed        = 1
Healthy       = 1
Unhealthy     = 0
```

The new allocation reached a healthy state:

```text
Allocation ID      = d515b2b4-4e0b-01be-85cb-20e97d6827bf
Client Status      = running
Deployment Health  = healthy
Dynamic Host Port  = 30667
Container Port     = 8080
Total Restarts     = 0
```

The application health endpoint returned `200 OK`:

```bash
curl -i http://127.0.0.1:30667/healthz
```

The deployed homepage also reported the expected build SHA:

```text
Build SHA: eeb1efaccbfd320166c4ae715d461ba07f78b2d0
```

The dynamic host port is assigned by Nomad and may differ after a future deployment.

## Task 6 — Log Aggregation with Loki, Promtail and Grafana

### Objective

Implement a centralized logging solution to collect, store, query and visualize NGINX application logs generated by the Nomad deployment.

### Architecture

```text
Nomad NGINX Application
          |
          v
Nomad Allocation Logs
          |
          v
       Promtail
          |
          v
         Loki
          |
          v
       Grafana
```

### Components and Versions

| Component | Version | Purpose |
|---|---|---|
| Grafana Loki | 3.5.0 | Log storage and querying |
| Grafana Promtail | 3.5.0 | Log collection and forwarding |
| Grafana | 11.6.0 | Log visualization and exploration |

### Implementation

The monitoring stack is defined in `monitoring/docker-compose.yaml`.

Configuration files:

- `monitoring/loki-config.yaml` — Loki storage, schema and retention configuration.
- `monitoring/promtail-config.yaml` — Promtail log collection, labels and Loki destination.
- `monitoring/docker-compose.yaml` — deployment of Loki, Promtail and Grafana.
- `monitoring/start-monitoring.sh` — validates the Nomad allocation directory and starts the monitoring stack.
- `monitoring/loki_setup.md` — detailed installation, configuration, verification and troubleshooting instructions.

Promtail collects NGINX stdout and stderr logs from the Nomad allocation log directory and forwards them to Loki.

The following labels are attached to collected logs:

| Label | Description |
|---|---|
| `job` | NGINX log job |
| `container` | NGINX container |
| `service` | Nomad service name |
| `stream` | stdout or stderr |

### Starting the Monitoring Stack

Set and validate the Nomad allocation directory:

```bash
export NOMAD_ALLOC_DIR="${NOMAD_ALLOC_DIR:-$HOME/.local/share/devops-intern-final/nomad/alloc}"
test -d "$NOMAD_ALLOC_DIR" && echo "Nomad allocation directory exists."
```

Validate the Docker Compose configuration:

```bash
docker compose -f monitoring/docker-compose.yaml config
```

Start the services:

```bash
./monitoring/start-monitoring.sh
```

Verify that all services are running:

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

### Log Ingestion and Query Verification

A request was deliberately sent to a nonexistent NGINX endpoint to generate an HTTP 404 access-log entry.

```bash
curl -i http://127.0.0.1:<NOMAD_DYNAMIC_PORT>/task6-test-missing
```

The application returned HTTP `404 Not Found`.

The following LogQL query was executed against Loki:

```logql
{job="nginx", stream="stdout"} |= " 404 "
```

The query successfully returned two matching access-log entries:

```text
GET /task6-test-missing HTTP/1.1" 404 153
GET /task6-test-missing HTTP/1.1" 404 153
```

This initial test verified that Promtail successfully collected the Nomad allocation logs and Loki stored and returned the matching entries.

### Portable Allocation Log Discovery

Promtail uses wildcard paths to discover NGINX stdout and stderr logs across Nomad allocation directories. This removes the need to hardcode a specific allocation ID in the log collection configuration.

The current verification query uses the labels configured in Promtail:

`{job="nginx", stream="stdout"} |= "loki-verification-test"`

The query can be used in Grafana Explore or Loki's HTTP API to locate matching NGINX access-log entries. Because the allocation ID is not currently attached as a Loki label, queries should filter using the configured labels and log content.

The earlier deployment verification dated 13 December 2026 used allocation ID `d515b2b4-4e0b-01be-85cb-20e97d6827bf`. That identifier is retained as historical deployment evidence, not as a current Promtail label.

### Grafana Verification

Grafana was accessed at:

`http://localhost:3000`

Loki was added as a Grafana data source using:

`http://loki:3100`

The connection test completed successfully.

The LogQL query was executed in Grafana Explore, and both HTTP 404 entries were displayed.

**Screenshot evidence:**

![Grafana Loki Explore](docs/screenshots/grafana-loki-explore.png)

Screenshot file: `docs/screenshots/grafana-loki-explore.png`

### Known Limitations

- Promtail reads from a configurable Nomad allocation directory using wildcard log-file paths, so it can discover recreated allocations without hardcoded allocation IDs.
- The host allocation directory must be accessible to Docker. Set `NOMAD_ALLOC_DIR` when the Nomad client uses a non-default data directory.
- Grafana uses demonstration credentials and local storage. Additional security and persistence configuration would be required for production.

### Detailed Documentation

See [Loki, Promtail and Grafana Setup](monitoring/loki_setup.md) for complete setup instructions, configuration details, LogQL queries, verification results and troubleshooting.

## Task 7 — Documentation and Troubleshooting

### Objective

Provide clear, reproducible documentation covering the project architecture, prerequisites, implementation, verification, troubleshooting and known limitations.

### Documentation Delivered

The project includes:

- A project overview and architecture diagram.
- Prerequisites with verified tool versions.
- A Quick Start guide for building and running the application.
- Implementation and verification instructions for Tasks 1–7.
- Troubleshooting guidance based on issues encountered.
- Screenshots demonstrating successful application and log verification.
- A dedicated monitoring setup guide at `monitoring/loki_setup.md`.

### Troubleshooting

The following issues were encountered and resolved during implementation.

**1. Docker container log directory unavailable in WSL**

Problem: The expected Docker container log directory was not accessible from the WSL environment.

Resolution: Nomad allocation stdout and stderr log files were used as the source for Promtail instead.

**2. Identifying the Nomad allocation log directory**

Problem: Promtail needed the correct Nomad client allocation log directory before it could collect application logs.

Resolution: The active allocation log directory was identified under the Nomad client's temporary data directory and mounted into Promtail as read-only.

**3. Grafana could not connect to Loki using localhost**

Problem: Using `localhost:3100` inside Grafana would point to the Grafana container itself rather than the Loki container.

Resolution: The Loki data source was configured using the Docker Compose service hostname:

```text
http://loki:3100
```
**4. Loki range query required a time range**

Problem: Querying the Loki /loki/api/v1/query_range endpoint without valid start and end timestamps did not return the expected log results.

Resolution: Unix timestamps were supplied for the query's start and end parameters.

### Known Project Limitations

The implementation is a development and assessment environment, not a production-ready deployment.
- Nomad and Consul were operated in development mode rather than a production cluster.
- Promtail uses a configurable host-side Nomad allocation directory. Alternative Nomad data-directory locations require setting `NOMAD_ALLOC_DIR`.
- Grafana uses demonstration credentials.
- Loki uses local filesystem storage without high availability or distributed replication.
- TLS, production authentication, access control and backup policies have not been implemented.

### Future Improvements

With additional development time, I would:
- Configure a persistent and predictable Nomad client data directory.
- Consider Nomad service discovery or a dedicated log agent for more production-grade log collection.
- Introduce production-grade Nomad and Consul clusters.
- Secure Grafana and Loki with proper authentication and TLS.
- Implement monitoring alerts, automated backups and log retention policies.
- Extend CI/CD with image vulnerability scanning and deployment automation.

### Assessment Evidence

The following files preserve the verification evidence collected during the assessment:

| Evidence file | What it demonstrates |
|---|---|
| `docs/evidence/sysinfo-output.txt` | WSL2 system information, disk and memory usage, and Docker daemon status. |
| `docs/evidence/application-health-check.txt` | NGINX application health endpoint returning HTTP 200 and `healthy`. |
| `docs/evidence/consul-health-check.json` | Consul service registration and passing NGINX HTTP health check. |
| `docs/screenshots/grafana-loki-explore.png` | Grafana Explore displaying the queried NGINX HTTP 404 access logs. |

These are retained assessment records from their respective verification dates; they are not a claim of current live service status.

### Final Verification

The project was tested through local Docker builds, application health checks, GitHub Actions, Nomad deployment and Grafana/Loki log queries.

The repository contains the implementation, configuration files, scripts and documentation required to understand and reproduce the assessment.


## Author

Joshua Elaye Ogola

