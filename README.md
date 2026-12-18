# DevOps Intern Final Assessment

**Submitted by:** Marriyam Rehman  
**Submission date:** December 18, 2026

[![CI Pipeline](https://github.com/marriyamrehman/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/marriyamrehman/devops-intern-final/actions/workflows/ci.yml)

## 1. Project Overview

This project implements an end-to-end CI/CD pipeline for a containerized NGINX application.

The pipeline uses GitHub Actions to perform shell-script linting, Dockerfile linting, image building, and automated container testing. When changes are pushed to the `main` branch and all required checks pass, the Docker image is published to GitHub Container Registry (GHCR), tagged with the commit SHA and `latest`.

HashiCorp Nomad is used to deploy the container. Consul performs service health checks, while Promtail collects NGINX logs and sends them to Loki. Grafana provides a visual interface for exploring and querying those logs.

The project demonstrates practical experience with version control, CI/CD automation, containerization, infrastructure deployment, service discovery, and centralized logging.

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

- Git
- Docker Engine
- A Linux environment or equivalent container environment

### Clone the repository

```bash
git clone git@github.com:marriyamrehman/devops-intern-final.git
cd devops-intern-final
```

### Build the Docker image

```bash
docker build -t devops-intern-final:local ./app
```

### Run the container

```bash
docker run -d --name devops-nginx -p 8080:8080 devops-intern-final:local
```

### Test the application

```bash
curl http://localhost:8080
```

The command returns the NGINX application homepage.

### Test the health endpoint

```bash
curl http://localhost:8080/healthz
```

Observed output:

```text
healthy
```

### Check container status

```bash
docker ps
```

### Stop and remove the container

```bash
docker rm -f devops-nginx
```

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
| Build | Builds the Docker image |
| Test | Starts the container and verifies the application |
| Publish | Publishes the image to GHCR after successful checks on `main` |

### Automated checks

The lint stage checks the shell scripts and Dockerfile.

The test stage:

- Builds and starts the application container.
- Checks the `/healthz` endpoint.
- Runs the health-check script.
- Verifies the application contains the expected build SHA.
- Cleans up the test container.

### GHCR image publishing

After successful CI checks on the `main` branch, the workflow publishes two image tags:

```text
ghcr.io/marriyamrehman/devops-intern-final:latest
ghcr.io/marriyamrehman/devops-intern-final:<commit-sha>
```

The publishing job uses the minimum required GitHub permissions, including `packages: write`.

### Observed CI results

Main-branch GitHub Actions run: [50099260690](https://github.com/marriyamrehman/devops-intern-final/actions/runs/50099260690)

| Job | Result |
|---|---|
| Build Docker Image | Success |
| Lint Shell Scripts and Dockerfile | Success |
| Test Docker Container | Success |
| Publish Image to GHCR | Success |

Both the `latest` image and the commit-SHA image were successfully pulled from GHCR.

### Pull the published image

```bash
docker pull ghcr.io/marriyamrehman/devops-intern-final:latest
```

To pull a specific build, use its commit SHA tag:

```bash
docker pull ghcr.io/marriyamrehman/devops-intern-final:<commit-sha>
```

## 8. Nomad Deployment

The Nomad job specification is located at:

```text
nomad/nginx-app.nomad.hcl
```

The job deploys one NGINX container using the Docker task driver.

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
sudo nomad job validate nomad/nginx-app.nomad.hcl
```

### Preview the deployment

```bash
sudo nomad job plan nomad/nginx-app.nomad.hcl
```

### Deploy the application

```bash
sudo nomad job run -var="image_tag=latest" nomad/nginx-app.nomad.hcl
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
consul health checks devops-nginx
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
http://192.168.15.128:22924/assessment-test-not-found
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
- Creating the `v1.0.0` release tag.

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
v1.0.0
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
