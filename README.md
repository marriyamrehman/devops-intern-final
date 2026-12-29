
# DevOps Intern Final Assessment

**Submitted by:** Marriyam Rehman  
**Submission date:** December 18, 2026

[![CI Pipeline](https://github.com/marriyamrehman/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/marriyamrehman/devops-intern-final/actions/workflows/ci.yml)

## 1. Project Overview

This project implements an end-to-end CI/CD pipeline for a containerized NGINX application.

The pipeline uses GitHub Actions to perform shell-script linting, Dockerfile linting, Docker image building, and automated container testing.

When changes are pushed to the `main` branch and all required checks pass, the tested Docker image is published to GitHub Container Registry (GHCR). The image is tagged with its full Git commit SHA, allowing each published build to be identified and deployed consistently.

HashiCorp Nomad is used to deploy and manage the container. Consul provides service discovery and health checks. Promtail collects NGINX container logs and forwards them to Loki for centralized logging. Grafana provides a visual interface for exploring and querying those logs.

The project demonstrates practical experience with:

- Git and GitHub version control.
- GitHub Actions CI/CD automation.
- Docker containerization.
- HashiCorp Nomad job deployment.
- Consul service discovery and health monitoring.
- Promtail and Loki centralized logging.
- Grafana log visualization and querying.
- Linux shell scripting and automation.

## 2. Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions CI]
    C --> D[ShellCheck and Hadolint]
    D --> E[Docker Build]
    E --> F[Automated Container Tests]
    F --> G[GitHub Container Registry]
    G --> H[HashiCorp Nomad]
    H --> I[NGINX Container]
    I --> J[Consul Health Check]
    I --> K[Promtail]
    K --> L[Loki]
    L --> M[Grafana]
```

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Ubuntu Server | Development environment |
| Git and GitHub | Version control and source repository |
| GitHub Actions | CI/CD automation |
| Docker | Containerization |
| NGINX | Web server |
| ShellCheck | Shell script linting |
| Hadolint | Dockerfile linting |
| GitHub Container Registry | Container image storage |
| HashiCorp Nomad | Container orchestration and deployment |
| Consul | Service discovery and health checks |
| Promtail | Log collection |
| Grafana Loki | Log aggregation |
| Grafana | Log visualization and exploration |

### Tested tool versions

The project was developed and tested using the following versions:

- Docker Engine 29.6.1
- Nomad v2.1.1
- Consul v2.1.1
- ShellCheck 0.11.0
- Promtail 3.5.0
- Loki 3.5.1
- Grafana 12.1.0

## 4. Repository Structure

```text
devops-intern-final/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
│
├── scripts/
│   ├── healthcheck.sh
│   └── sysinfo.sh
│
├── nomad/
│   └── nginx-app.nomad.hcl
│
├── monitoring/
│   ├── docker-compose.yaml
│   ├── loki-config.yaml
│   ├── promtail-config.yaml
│   ├── loki/
│   │   └── loki-config.yaml
│   ├── promtail/
│   │   └── promtail-config.yaml
│   ├── grafana/
│   │   └── provisioning/
│   │       └── datasources/
│   │           └── loki-datasource.yaml
│   └── loki_setup.md
│
├── docs/
│   └── screenshots/
│       ├── grafana1.jpg
│       ├── grafana2.jpg
│       ├── grafana3.jpg
│       └── grafana404.jpg
│
├── .gitignore
└── README.md
```


## 5. Quick Start: Build and Run the Application

### Prerequisites

The following tools are required:

- Git
- Docker Engine
- A Linux environment or equivalent container environment

### Clone the repository

Clone the repository using HTTPS:

```bash
git clone https://github.com/marriyamrehman/devops-intern-final.git
cd devops-intern-final
```

### Build the Docker image

Build the application image locally:

```bash
docker build -t devops-intern-final:local ./app
```

### Run the container

Start the NGINX application container:

```bash
docker run -d --name devops-nginx -p 8080:8080 devops-intern-final:local
```

### Test the application

Access the application homepage:

```bash
curl http://localhost:8080
```

The command returns the NGINX application homepage.

### Test the health endpoint

Check the application's health endpoint:

```bash
curl http://localhost:8080/healthz
```

Expected output:

```text
healthy
```

### Check container status

Verify that the container is running:

```bash
docker ps
```

### Stop and remove the container

Stop and remove the application container:

```bash
docker rm -f devops-nginx
```


## Shell Scripts

The project includes two Bash scripts.

### 1. System information script

File: `scripts/sysinfo.sh`

Displays the current user, hostname, kernel version, date, disk usage, memory usage, and Docker daemon status.

Run:

```bash
./scripts/sysinfo.sh

```

### 2. Application health-check script

File: `scripts/healthcheck.sh`

Checks whether the application is reachable and returns HTTP 200. It accepts an optional target URL. The default is `http://localhost:8080`.

Run against the deployed application:

    ./scripts/healthcheck.sh http://192.168.15.128:29616

Observed output:

    Checking application: http://192.168.15.128:29616
    SUCCESS: Application returned HTTP 200.

The script exits successfully for HTTP 200 and reports an error if the application is unreachable or returns another status.

## 6. Docker Image

The application uses the official unprivileged NGINX Alpine image:

```dockerfile
FROM nginxinc/nginx-unprivileged:1.27-alpine
```

The Dockerfile follows these security and operational practices:

- Uses a pinned NGINX base image instead of `latest`.
- Runs the application as non-root user UID 101.
- Exposes port 8080.
- Provides a `/healthz` endpoint.
- Includes a Docker HEALTHCHECK instruction.
- Accepts a `BUILD_SHA` build argument to identify the source commit.

### Build command

```bash
docker build \
  --build-arg BUILD_SHA=local \
  -t devops-intern-final:local \
  ./app
```

### Run command

```bash
docker run -d \
  --name devops-nginx \
  -p 8080:8080 \
  devops-intern-final:local
```

### Verify container health

```bash
docker inspect --format='{{.State.Health.Status}}' devops-nginx
```

Observed result:

```text
healthy
```

### Image size

The inspected GHCR image size was:

```text
20,983,395 bytes
Approximately 21 MB
```

This is below the assessment's 60 MB image-size requirement.

## 7. GitHub Actions CI/CD Pipeline

The GitHub Actions workflow is located at:

```text
.github/workflows/ci.yml
```

The workflow runs on:

- Pushes to `main`.
- Pushes to branches matching `feature/**`.
- Pull requests targeting `main`.

### Pipeline stages

| Stage | Description |
|---|---|
| Lint | Runs ShellCheck and Hadolint |
| Build | Builds the Docker image using the commit SHA |
| Test | Loads and tests the built Docker image |
| Publish | Publishes the tested image to GHCR after successful checks on `main` |

### Automated checks

The lint stage checks the shell scripts and Dockerfile.

The build stage:

- Builds the NGINX Docker image.
- Injects the Git commit SHA using the `BUILD_SHA` build argument.
- Tags the image with the full commit SHA.
- Saves the image as a workflow artifact.

The test stage downloads and loads that image artifact. It then:

- Starts the application container.
- Checks the `/healthz` endpoint.
- Runs the health-check script.
- Verifies that the application contains the expected build SHA.
- Removes the test container.

### GHCR image publishing

The publishing job runs only after successful checks on pushes to `main`.

It downloads the same Docker image artifact that was built and tested. It does not rebuild the image.

The image is published to GitHub Container Registry using its full commit SHA:

```text
ghcr.io/marriyamrehman/devops-intern-final:<commit-sha>
```

The workflow does not publish a `latest` tag.

The publishing job uses the minimum required GitHub permissions, including `packages: write`.

### Observed CI results

The reviewer-feedback feature branch and pull request checks completed successfully:

| Check result | Count |
|---|---:|
| Successful | 6 |
| Failed | 0 |
| Cancelled | 0 |
| Skipped | 2 |

The two skipped jobs are expected because GHCR publishing is restricted to successful pushes to `main`.

### Pull the published image

After merging into `main` and confirming that the publishing job succeeds, pull the image using its actual commit SHA:

```bash
docker pull ghcr.io/marriyamrehman/devops-intern-final:ACTUAL_COMMIT_SHA
```

Replace `ACTUAL_COMMIT_SHA` with the full published commit SHA.
## 8. Nomad Deployment

The Nomad job specification is located at:

```text
nomad/nginx-app.nomad.hcl
```

The job deploys one NGINX container using the Docker task driver.

### Start Nomad and Consul services

Nomad uses Consul for service discovery and health checks. Start Consul before Nomad.

Start Consul:

    sudo systemctl start consul
    sudo systemctl is-active consul

Start Nomad:

    sudo systemctl start nomad
    sudo systemctl is-active nomad

Both services should report `active`.

Verify Nomad:

    nomad status

Verify Consul membership:

    consul members

### Deployment configuration

| Setting | Configuration |
|---|---|
| Job name | devops-nginx |
| Job type | service |
| Task driver | Docker |
| Task count | 1 |
| CPU | 100 MHz |
| Memory | 64 MB |
| Container port | 8080 |
| Service provider | Consul |
| Health endpoint | `/healthz` |

The job includes:

- Dynamic port allocation.
- Consul HTTP health checks.
- Restart and rescheduling policies.
- Rolling update configuration.
- Automatic rollback when an update is unhealthy.

### Validate the Nomad job

Run from the repository root:

```bash
nomad job validate -var="image_tag=ACTUAL_COMMIT_SHA" nomad/nginx-app.nomad.hcl
```

### Preview the deployment

```bash
nomad job plan -var="image_tag=ACTUAL_COMMIT_SHA" nomad/nginx-app.nomad.hcl
```

### Deploy the application

```bash
nomad job run -var="image_tag=ACTUAL_COMMIT_SHA" nomad/nginx-app.nomad.hcl
```

### Check job status

```bash
sudo nomad job status devops-nginx
```

### Check allocations

```bash
sudo nomad job allocs devops-nginx
```

### Check Consul health

```bash
curl -sS "http://127.0.0.1:8500/v1/health/service/devops-nginx?passing" | python3 -m json.tool
```

### Observed deployment result

The deployment was successfully validated and run.

Observed Nomad status:

```text
ID                         = devops-nginx
Status                     = running
Latest Deployment Status   = successful
```

One NGINX allocation was healthy, and the Consul HTTP health check returned:

```text
HTTP GET /healthz
200 OK
```

## 9. Centralized Logging with Loki and Promtail

The monitoring configuration is located in:

```text
monitoring/
```

The monitoring stack uses Docker Compose to run:

- Grafana Loki for log storage and querying.
- Promtail for collecting NGINX container logs.
- Grafana for log exploration and visualization.

### Promtail prerequisites

Before starting the monitoring stack:

1. Ensure Docker, Consul, and Nomad are running.
2. Ensure the NGINX application is deployed through Nomad.
3. Confirm that Nomad has created an allocation log directory under:

       /opt/nomad/data/alloc/

Promtail is configured to read NGINX allocation logs from this directory. The directory is mounted read-only inside the Promtail container at `/var/log/nomad/alloc`.

Promtail runs as root (`0:0`) in the Docker Compose configuration so it can read the Nomad allocation logs.

Promtail forwards collected logs to Loki using the following endpoint:

    http://loki:3100/loki/api/v1/push

Start Loki before relying on Promtail log delivery. Allow Loki time to become ready before checking for incoming logs.

### Start the monitoring stack

From the repository root:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

### Check monitoring containers

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

Grafana, Loki, and Promtail were observed running successfully.

### Log collection

Promtail reads the NGINX allocation logs from the Nomad allocation log directory and forwards them to Loki.

The configured labels include:

| Label | Value |
|---|---|
| job | nomad-nginx |
| service | devops-nginx |
| container | nginx |

These labels make it possible to identify and filter the application's logs.

### Verify logs in Loki

The following LogQL query retrieves NGINX application logs:

```logql
{job="nomad-nginx"}
```

To filter HTTP 404 responses:

```logql
{job="nomad-nginx"} |= "404"
```

### Test a 404 response

A deliberate request was made to a nonexistent application path:

```bash
curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" \
http://192.168.15.128:29616/assessment-test-not-found
```

Observed output:

```text
HTTP Status: 404
```

The following LogQL query returned the matching NGINX log entry:

```logql
{job="nomad-nginx"} |= "404"
```

Observed log entry:

```text
GET /assessment-test-not-found HTTP/1.1" 404
```

The range query returned application log entries, including NGINX startup and HTTP request logs. The 404 filter successfully identified the deliberately generated error request.

### Grafana

Grafana provides the interface for querying and exploring logs from Loki.

The Loki data source is configured through:

```text
monitoring/grafana/provisioning/datasources/loki-datasource.yaml
```

The Grafana screenshots are included below.

#### Grafana: Loki data source and log exploration

![Grafana screenshot 1](docs/screenshots/grafana1.jpg)

#### Grafana: NGINX application logs

![Grafana screenshot 2](docs/screenshots/grafana2.jpg)

#### Grafana: Log queries

![Grafana screenshot 3](docs/screenshots/grafana3.jpg)

#### Grafana: HTTP 404 log verification

![Grafana screenshot 4](docs/screenshots/grafana404.jpg)

Additional monitoring instructions and configuration details are available in:

```text
monitoring/loki_setup.md
```

## 10. Git Workflow and Release

The project uses feature branches and pull requests to keep development changes separate from the main branch.

The workflow included:

- Creating feature branches.
- Making incremental commits.
- Using conventional commit messages.
- Reviewing and merging pull requests.
- Running GitHub Actions checks before merging.
- Creating the `v1.0.1` release tag.

### Example Git commands

```bash
git checkout -b feature/my-change

git add .
git commit -m "feat: describe the change"

git push -u origin feature/my-change
```

Pull requests are created against `main` and merged after the required checks pass.

### Release tag

```text
v1.0.1
```

## 11. Troubleshooting

The following issues were encountered and resolved during development.

### 1. Docker container name conflict

**Problem:** Docker reported that a container with the requested name already existed.

**Cause:** A previous container was still present.

**Resolution:**

```bash
docker ps -a
docker rm -f devops-nginx
```

The container was then created again.

### 2. Loki readiness delay

**Problem:** Loki initially reported that the ingester was not ready.

**Cause:** Loki needed additional startup time to initialize its components.

**Resolution:** Waited for the service to become ready and checked its status before querying logs.

### 3. Loki instant query error

**Problem:** A log query sent to the instant-query endpoint returned an error indicating that log queries were not supported as instant queries.

**Cause:** LogQL log queries require a range query.

**Resolution:** Used the Loki range-query endpoint and Grafana Explore to retrieve log entries.

### 4. Promtail configuration update

**Problem:** Promtail did not initially collect the expected NGINX logs after configuration changes.

**Cause:** The log path and label configuration needed to match the Nomad allocation log structure.

**Resolution:** Verified the allocation log files, corrected the Promtail configuration, and restarted the monitoring stack.

## 12. Known Limitations and Future Improvements

This project was developed as an internship assessment and uses a local development environment.

Current limitations include:

- Nomad and Consul are configured for a single-node development environment.
- Loki uses local storage rather than production-grade distributed storage.
- Grafana uses basic development-environment authentication settings.
- The monitoring setup does not include production alerting or long-term retention management.
- The deployment has not been tested in a multi-node production environment.

### Improvements with more development time

- Deploy Nomad and Consul across multiple nodes for high availability.
- Configure TLS, ACLs, and secure secret management.
- Use persistent object storage, retention policies, and backups for Loki.
- Strengthen Grafana authentication and access controls.
- Update GitHub Actions dependencies to versions compatible with Node.js 24.
- Add more automated integration and deployment tests.
- Introduce monitoring alerts for application failures and resource usage.

## 13. Conclusion

This project demonstrates an end-to-end DevOps workflow, starting with application source code in GitHub and progressing through automated CI, Docker image creation, GHCR publishing, Nomad deployment, Consul health checks, and centralized logging with Promtail, Loki, and Grafana.

The assessment provided practical experience in integrating development, automation, deployment, and monitoring tools into a working pipeline.

**Repository:** https://github.com/marriyamrehman/devops-intern-final

### Final deployment verification — v1.0.1

The successfully published and deployed Docker image used commit SHA:

`9dbfd1a74e97d7db8de644aaed93f9b9c84c5397`

- Image digest: `sha256:0ed9fdd855be072a82b938dc211877b044318754cd8d239071643c349c996cbc`
- Nomad deployment ID: `ba62e422`
- Running allocation: `305c6dbc`
- Nomad status: running
- Healthy allocations: 1
- Unhealthy allocations: 0
- Consul health check: passing
- Application health endpoint: HTTP 200
- Application service port: `29616`

The image was deployed using its immutable commit SHA rather than the `latest` tag.
