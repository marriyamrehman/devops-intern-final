# Loki Monitoring Setup

## 1. Overview

This monitoring stack collects NGINX application logs from the Nomad allocation and makes them searchable through Grafana.

**Architecture:**

Nomad NGINX Allocation → Promtail → Loki → Grafana

## 2. Components

- Loki 3.5.1: Log aggregation and storage.
- Promtail 3.5.0: Collects logs from Nomad allocation files.
- Grafana 12.1.0: Provides an interface for searching and viewing logs.

## 3. Configuration Files

- `monitoring/loki-config.yaml`: Loki server and storage configuration.
- `monitoring/promtail-config.yaml`: Promtail log collection and labels.
- `monitoring/docker-compose.yaml`: Starts the monitoring services.

Promtail collects the NGINX allocation log file:

`/var/log/nomad/alloc/*/alloc/logs/nginx.stdout.0`

The logs are assigned these labels:

- `job`: nomad-nginx
- `service`: devops-nginx
- `container`: nginx

## 4. Start Monitoring Stack

From the project directory:

```bash
cd monitoring
docker compose up -d
```

Check service status:

```bash
docker compose ps
```

Check Promtail logs:

```bash
docker logs --tail 30 promtail
```

Check Loki readiness:

```bash
curl http://localhost:3100/ready
```

Check Grafana health:

```bash
curl http://localhost:3000/api/health
```

## 5. Access Grafana

Open:

`http://localhost:3000`

Log in using the configured Grafana administrator credentials.

Open **Explore** and select Loki as the data source.

## 6. LogQL Queries

Display NGINX application logs:

```logql
{job="nomad-nginx"}
```

Filter HTTP 404 responses:

```logql
{job="nomad-nginx"} |= "404"
```

Filter using all three application labels:

```logql
{job="nomad-nginx", service="devops-nginx", container="nginx"}
```

## 7. Verification Results

The monitoring pipeline was tested successfully.

- Docker Compose configuration validated successfully.
- Loki and Promtail containers started successfully.
- Promtail discovered the Nomad NGINX allocation log files.
- Loki exposed the `job`, `service`, and `container` labels.
- An HTTP HEAD request returned status 200 and appeared in Loki.
- A deliberate request to `/assessment-test-not-found` returned HTTP 404.
- The LogQL query `{job="nomad-nginx"} |= "404"` returned the expected HTTP 404 log entry.

## 8. Architecture Summary

Nomad runs the NGINX container. Promtail reads its allocation log files and forwards entries to Loki. Grafana connects to Loki and provides a searchable interface for monitoring application logs.
