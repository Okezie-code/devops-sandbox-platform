# DevOps Sandbox Platform

A lightweight self-service DevOps sandbox platform that allows users to:

- Create isolated temporary environments
- Route traffic dynamically with Nginx
- Monitor application health
- Simulate outages
- Stream logs
- Auto-destroy expired environments

Built with:

- Docker
- Docker Compose
- Nginx
- Bash
- Python Flask


# Architecture Diagram
                          ┌─────────────────────┐
                          │      User Browser   │
                          └──────────┬──────────┘
                                     │
                                     ▼
                          ┌─────────────────────┐
                          │    Nginx Reverse    │
                          │       Proxy         │
                          └──────────┬──────────┘
                                     │
                 ┌───────────────────┼───────────────────┐
                 │                   │                   │
                 ▼                   ▼                   ▼

       ┌────────────────┐ ┌────────────────┐ ┌────────────────┐
       │ Sandbox Env A  │ │ Sandbox Env B  │ │ Sandbox Env C  │
       │ Flask App      │ │ Flask App      │ │ Flask App      │
       └────────────────┘ └────────────────┘ └────────────────┘

                 │                   │                   │
                 └───────────────────┼───────────────────┘
                                     │
                                     ▼

                    ┌────────────────────────┐
                    │ Health Poller Monitor  │
                    │ /health Checks         │
                    └────────────────────────┘

                                     │
                                     ▼

                    ┌────────────────────────┐
                    │ Log Shipping System    │
                    │ app.log / health.log   │
                    └────────────────────────┘

                                     │
                                     ▼

                    ┌────────────────────────┐
                    │ Cleanup Daemon         │
                    │ TTL Auto Destruction   │
                    └────────────────────────┘

                                     │
                                     ▼

                    ┌────────────────────────┐
                    │ Flask Control API      │
                    │ Environment Management │
                    └────────────────────────┘





# Features

## Environment Lifecycle
- Create isolated temporary environments
- Automatic environment ID generation
- Dynamic Nginx routing
- Environment destruction and cleanup

## Auto Cleanup
- Background daemon checks expired environments
- Automatic destruction after TTL expiration

## Health Monitoring
- Polls /health endpoint every 30 seconds
- Tracks failures and latency
- Marks unhealthy environments as degraded

## Outage Simulation
Supports:
- crash
- pause
- network disconnect
- recover

## Log Shipping
- Live Docker log streaming
- Archived environment logs
- API log retrieval

## Control API
REST API for:
- environment creation
- destruction
- monitoring
- outage simulation
- log retrieval

## Makefile Automation
One-command platform operations using:
- make up
- make create
- make logs
- make simulate
- make destroy


# Project Structure
devops-sandbox/
├── platform/
│   ├── create_env.sh
│   ├── destroy_env.sh
│   ├── cleanup_daemon.sh
│   ├── simulate_outage.sh
│   └── api.py
│
├── monitor/
│   └── health_poller.sh
│
├── nginx/
│   ├── nginx.conf
│   └── conf.d/
│
├── logs/
├── envs/
├── demo-app/
├── docker-compose.yml
├── Makefile
└── README.md


# Prerequisites

Install the following on your Linux VM:

- Docker
- Docker Compose
- Python 3
- curl
- jq
- make

Ubuntu install example:

```bash
sudo apt update

sudo apt install -y \
docker.io \
docker-compose \
python3 \
python3-pip \
curl \
jq \
make



# Quick Start

Clone repository:

```bash
git clone <>
cd devops-sandbox


Start PLatform
make up

Create Environment
make create

Open generated URL in browser
http://server_ip/env-xxxx/

---


# FULL WALKTHROUGH


# 1. Start Platform

bash
make up



## 2. Create Environment
make create

Example:
Environment Name: testing
TTL Minutes: 5

Generated URL:
http://SERVER_IP/env-abc123/



## 3. Verify Health
make health



## 4. View Logs
make logs ENV=env-abc123



## 5. Simulate Crash
make simulate ENV=env-abc123 MODE=crash

Browser should show:
502 Bad Gateway



## 6. Recover Environment
./platform/simulate_outage.sh \
--env env-abc123 \
--mode recover



# 7. Destroy Environment
make destroy ENV=env-abc123



# 8. Automatic Cleanup

Create short-lived environment:
make create

TTL:
1

Cleanup daemon automatically destroys expired environments.


# API Endpoints

# Create Environment
POST /envs


# List Environments
GET /envs


# Destroy Environment
DELETE /envs/:id


## Retrieve Logs
GET /envs/:id/logs



# Retrieve Health Status
GET /envs/:id/health



# Simulate Outage
POST /envs/:id/outage


# Known Limitations

- Single-host deployment only
- No authentication layer
- Nginx reloads are local only
- Environment scaling is manual
- No persistent database storage

# Future Improvements

- Prometheus integration
- Grafana dashboards
- Kubernetes deployment
- Authentication and RBAC
- Persistent storage
- TLS/HTTPS support


# Author

Built for HNG Stage 5 DevOps Task.
