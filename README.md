# DevOps Intern Final Assessment

**Submitted by:** Marriyam Rehman  
**Submission date:** December 17, 2026

[![CI Pipeline](https://github.com/marriyamrehman/devops-intern-final/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/marriyamrehman/devops-intern-final/actions/workflows/ci.yml)

## 1. Project Overview

This project implements an end-to-end CI/CD pipeline for a containerized NGINX application.

GitHub Actions performs linting, Docker image building and automated testing. Successful builds pushed to the main branch are published to GitHub Container Registry (GHCR) using both commit SHA and latest tags.

HashiCorp Nomad deploys the container, Consul performs service health checks, and Promtail collects application logs. Loki stores the logs, while Grafana provides log visualization and querying.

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
| HashiCorp Nomad | Container deployment |
| Consul | Service discovery and health checks |
| Promtail | Log collection |
| Loki | Log aggregation |
| Grafana | Log visualization |

## 4. Project Structure

```text
devops-intern-final/
├── .github/
│   └── workflows/
│       └── ci.yml
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
├── scripts/
│   ├── sysinfo.sh
│   └── healthcheck.sh
├── nomad/
│   └── nginx-app.nomad.hcl
├── monitoring/
│   ├── docker-compose.yaml
│   ├── loki-config.yaml
│   ├── promtail-config.yaml
│   └── loki_setup.md
├── docs/
│   └── screenshots/
├── .gitignore
└── README.md
```

## 5. Prerequisites

The following software and services are required:

- Ubuntu/Linux environment.
- Git and GitHub account.
- Docker Engine and Docker Compose.
- GitHub Actions enabled for the repository.
- Nomad agent.
- Consul agent.
- ShellCheck.
- Internet connectivity for downloading container images.

The project was developed and tested using Docker Engine 29.6.1. Other component versions are identified in their respective configurations where applicable.

## 6. Quick Start

Clone the repository:

```bash
git clone git@github.com:marriyamrehman/devops-intern-final.git
cd devops-intern-final
```

Build the Docker image:

```bash
docker build --build-arg BUILD_SHA=local -t devops-intern-final:local ./app
```

Run the container:

```bash
docker run -d --name nginx-demo -p 8080:8080 devops-intern-final:local
```

Test the application:

```bash
curl http://localhost:8080/
```

Check application health:

```bash
curl http://localhost:8080/healthz
```

Expected health response:

```text
healthy
```

Check container status:

```bash
docker ps
```

Stop and remove the test container:

```bash
docker rm -f nginx-demo
```

## 7. Docker Containerization

The application uses the pinned base image:

`nginxinc/nginx-unprivileged:1.27-alpine`

Container security and configuration:

- Runs as non-root user UID 101.
- Exposes port 8080.
- Includes a Docker HEALTHCHECK.
- Provides an application health endpoint at `/healthz`.
- Uses a BUILD_SHA build argument to identify the image version.

Build the image:

```bash
docker build \
  --build-arg BUILD_SHA=local \
  -t devops-intern-final:local \
  ./app
```

Inspect the image:

```bash
docker image inspect devops-intern-final:local \
  --format '{{.Size}} bytes'
```

The tested GHCR image reported a size of approximately 21 MB using Docker image inspection.

## 8. Automated CI/CD Pipeline

The workflow is located at:

`.github/workflows/ci.yml`

The pipeline is triggered by:

- Pushes to `main`.
- Pushes to `feature/**` branches.
- Pull requests targeting `main`.

### Pipeline stages

**1. Lint**

- ShellCheck validates `sysinfo.sh` and `healthcheck.sh`.
- Hadolint checks the Dockerfile.

**2. Build**

- Builds the NGINX Docker image.
- Passes the GitHub commit SHA as a build argument.
- Saves the image as a workflow artifact.

**3. Test**

- Loads the built Docker image.
- Starts the NGINX container.
- Tests the `/healthz` endpoint.
- Executes the health-check script.
- Verifies the BUILD_SHA value.

**4. Publish**

When changes are pushed to `main`, the workflow publishes two image tags to GHCR:

```text
ghcr.io/marriyamrehman/devops-intern-final:<commit-sha>
ghcr.io/marriyamrehman/devops-intern-final:latest
```

The publish job uses the GitHub Actions token with package write permission.

## 9. Nomad Deployment

The Nomad job configuration is:

`nomad/nginx-app.nomad.hcl`

The job defines:

- One NGINX task group.
- Docker task driver.
- Dynamic HTTP port mapped to container port 8080.
- CPU allocation: 100 MHz.
- Memory allocation: 64 MB.
- Consul service registration.
- HTTP health check on `/healthz`.
- Restart and rescheduling policies.
- Deployment update strategy with automatic rollback.

### Validate the job

```bash
sudo nomad job validate nomad/nginx-app.nomad.hcl
```

### Select the image version

After the documentation pull request has been merged and the main-branch CI pipeline has successfully published the image, retrieve the main commit SHA:

```bash
git fetch origin main
IMAGE_TAG=$(git rev-parse origin/main)
echo "$IMAGE_TAG"
```

### Plan deployment

```bash
sudo nomad job plan -var="image_tag=$IMAGE_TAG" nomad/nginx-app.nomad.hcl
```

### Deploy

```bash
sudo nomad job run -var="image_tag=$IMAGE_TAG" nomad/nginx-app.nomad.hcl
```

### Check deployment status

```bash
sudo nomad job status devops-nginx
```

### Check Consul health

```bash
curl -s http://localhost:8500/v1/health/service/devops-nginx
```

The NGINX service health check uses:

- Path: `/healthz`
- Interval: 10 seconds
- Timeout: 2 seconds

A passing check confirms that the service is responding successfully.

## 10. Logging and Monitoring

The monitoring stack consists of:

- Promtail 3.5.0
- Loki 3.5.1
- Grafana 12.1.0

Configuration files:

```text
monitoring/
├── docker-compose.yaml
├── loki-config.yaml
├── promtail-config.yaml
└── loki_setup.md
```

### Start monitoring

```bash
cd monitoring
docker compose up -d
```

Check the containers:

```bash
docker compose ps
```

Check Loki readiness:

```bash
curl http://localhost:3100/ready
```

Check Grafana:

```bash
curl http://localhost:3000/api/health
```

### Log collection

Promtail reads NGINX logs from the Nomad allocation directory:

`/var/log/nomad/alloc/*/alloc/logs/nginx.stdout.0`

The configured labels include:

- `job="nomad-nginx"`
- `service="devops-nginx"`
- `container="nginx"`

### Grafana access

Open Grafana:

`http://localhost:3000`

Select Explore and use Loki as the data source.

### LogQL queries

Display NGINX logs:

```logql
{job="nomad-nginx"}
```

Display HTTP 404 responses:

```logql
{job="nomad-nginx"} |= "404"
```

Filter using service and container labels:

```logql
{job="nomad-nginx", service="devops-nginx", container="nginx"}
```

Further monitoring instructions are available in [monitoring/loki_setup.md](monitoring/loki_setup.md).

## 11. Verification and Screenshots

The following screenshots document the Grafana monitoring interface and log verification.

### Grafana monitoring

![Grafana monitoring screenshot 1](docs/screenshots/grafana1.jpg)

![Grafana monitoring screenshot 2](docs/screenshots/grafana2.jpg)

![Grafana monitoring screenshot 3](docs/screenshots/grafana3.jpg)

### HTTP 404 log verification

![Grafana HTTP 404 log screenshot](docs/screenshots/grafana404.jpg)

### Tested results

| Component | Verification |
|---|---|
| Docker | Image built and container ran successfully |
| Application | HTTP 200 response |
| Health endpoint | `/healthz` returned healthy |
| GitHub Actions | Lint, build and test jobs passed |
| GHCR | Image published with SHA and latest tags |
| Nomad | Deployment successful |
| Consul | NGINX health check passing |
| Promtail | Allocation log files discovered |
| Loki | Logs received and searchable |
| Grafana | Logs visible through Explore |

A deliberate request to `/assessment-test-not-found` returned HTTP 404. The corresponding entry was successfully retrieved from Loki using the 404 LogQL filter.

## 12. Troubleshooting

The following issues were encountered and resolved during development.

### 1. Existing Docker container name conflict

**Problem:** Docker reported that a container name was already in use when starting another container with the same name.

**Resolution:** Checked existing containers and removed the conflicting stopped container before running a new test container.

### 2. Loki readiness delay

**Problem:** Loki initially reported that the ingester was not ready.

**Resolution:** Waited for the service initialization period and checked the readiness endpoint again.

### 3. Loki instant query error

**Problem:** Log searches using `/loki/api/v1/query` returned an error stating that log queries are not supported as instant queries.

**Resolution:** Changed the endpoint to `/loki/api/v1/query_range` and supplied start and end timestamps.

### 4. Promtail configuration update

**Problem:** The Promtail configuration initially did not expose all required labels.

**Resolution:** Updated the configuration with `job`, `service`, and `container` labels, corrected the mounted configuration paths, and recreated the Promtail container.

## 13. Known Limitations

- The monitoring stack uses local filesystem storage for Loki.
- The Nomad and Consul setup is a single-node development environment.
- Grafana uses basic local administrator credentials and should be secured before production deployment.
- The project is designed as an internship assessment and is not a production high-availability architecture.

## 14. Conclusion

This project demonstrates an end-to-end DevOps workflow covering containerization, automated CI/CD, image publishing, orchestration, service health monitoring, and centralized log management.

It integrates GitHub Actions, Docker, GHCR, Nomad, Consul, Promtail, Loki, and Grafana into one working project.
