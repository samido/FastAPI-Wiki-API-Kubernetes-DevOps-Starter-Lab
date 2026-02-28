# FastAPI Wiki API – Kubernetes DevOps Starter Lab

A production-ready lab project that takes a simple FastAPI application and shows how to:

- Containerize it with Docker
- Run it on Kubernetes (k3d)
- Package it with Helm
- Add PostgreSQL as a real database backend
- Expose Prometheus metrics
- Visualize them in Grafana
- Run the entire Kubernetes cluster inside a single Docker container (Docker-in-Docker)

This project is designed to be a practical, end-to-end DevOps example that can be stood up in less than 10 minutes on a typical developer machine.

---

## Features

### Application

- FastAPI service with SQLAlchemy
- Create and retrieve users
- Create and retrieve posts
- Input validation with Pydantic
- PostgreSQL database (replaces the original SQLite)
- Prometheus metrics endpoint at `/metrics`
  - `users_created_total` – total number of users created
  - `posts_created_total` – total number of posts created

### Platform / DevOps

- Dockerfile for the FastAPI application (`wiki-service/Dockerfile`)
- Helm chart (`wiki-chart/`) that deploys:
  - FastAPI Deployment + Service
  - PostgreSQL Deployment + Service
  - Prometheus Deployment + Service
  - Grafana Deployment + Service
  - Ingress that exposes:
    - `/users`, `/posts`, `/metrics`, `/docs` → FastAPI
    - `/grafana/d/creation-dashboard-678/creation` → Grafana dashboard
- k3d Kubernetes cluster (lightweight K3s-in-Docker)
- Outer Dockerfile (root `Dockerfile`) that:
  - Runs a k3d cluster inside a container (Docker-in-Docker)
  - Installs Helm
  - Deploys the Helm chart automatically
  - Exposes everything on `http://localhost:8080`

---

## Repository Structure

The layout matches the assignment specification exactly.

```text

├── wiki-service/
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py         # FastAPI application and endpoints
│   │   ├── models.py       # SQLAlchemy models (User, Post)
│   │   ├── schemas.py      # Pydantic schemas
│   │   └── database.py     # Database configuration (PostgreSQL)
│   ├── Dockerfile          # Application image used by Kubernetes
│   ├── pyproject.toml
│   ├── uv.lock
│   ├── requirements.txt
│   └── README.md           # Optional app-level readme
│
├── wiki-chart/
│   ├── Chart.yaml
│   ├── values.yaml         # Contains fastapi.image_name, resources, etc.
│   └── templates/
│       ├── deployment-fastapi.yaml
│       ├── deployment-postgres.yaml
│       ├── deployment-prometheus.yaml
│       ├── deployment-grafana.yaml
│       ├── ingress.yaml
│       └── services.yaml
│
├── Dockerfile              # Part 2: runs k3d + Helm inside Docker
├── entrypoint.sh           # Cluster bootstrap logic for Part 2
└── README.md               # This file

```
## Prerequisites
For local development and Part 1 (Helm + k3d):

Docker

kubectl

k3d

Helm

Python 3.11+ (only if you want to run FastAPI directly without Kubernetes)

For Part 2 (cluster-in-a-container):

Docker (with --privileged support for DinD)

Option 1 – Run FastAPI Locally (No Kubernetes)
This is useful to quickly test the API logic alone.

Go into the wiki-service folder:

bash
Copy code
cd wiki-service
Create and activate a virtual environment (optional but recommended):

bash
Copy code
python -m venv .venv
source .venv/bin/activate          # Linux/macOS
# or
.venv\Scripts\activate             # Windows PowerShell
Install dependencies:

bash
Copy code
pip install -r requirements.txt
Start the server:

bash
Copy code
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
Test endpoints:

API root (docs):
http://localhost:8000/docs

Metrics:
http://localhost:8000/metrics

Option 2 – Part 1: Helm Chart on Local k3d Cluster
Part 1 of the assignment: package the environment as a Helm chart and deploy to a Kubernetes cluster.

2.1 Build the FastAPI Docker Image
From the repository root:

bash
Copy code
cd wiki-service

# Replace "samrabophala" with your Docker Hub username if desired
docker build -t wiki-fastapi:latest .
Push to a registry if needed, or use locally with k3d (k3d can import local images if configured; alternatively you can use k3d image import).

2.2 Create k3d Cluster
From the repository root:

bash
Copy code
k3d cluster create wiki-cluster \
  --servers 1 \
  --agents 2 \
  --api-port 6550 \
  -p "8080:80@loadbalancer"
This creates a lightweight K3s cluster and maps host port 8080 to the cluster load balancer on port 80.

Verify:

bash
Copy code
kubectl cluster-info
kubectl get nodes
2.3 Configure Helm Values
In wiki-chart/values.yaml you can control the FastAPI image:

yaml
Copy code
fastapi:
  image_name: "wiki-fastapi:latest"
  replicas: 2
You can also adjust resources, PostgreSQL credentials, and Prometheus/Grafana settings as needed.

2.4 Install the Helm Chart
From the repository root:

bash
Copy code
kubectl create namespace wiki

helm install wiki ./wiki-chart -n wiki
Check the deployed resources:

bash
Copy code
kubectl get pods -n wiki
kubectl get svc -n wiki
kubectl get ingress -n wiki
You should see:

FastAPI pods (wiki-wiki-service-…)

PostgreSQL pod (wiki-postgres-…)

Prometheus pod (wiki-prometheus-…)

Grafana pod (wiki-grafana-…)

Ingress (wiki-ingress) routing FastAPI and Grafana

2.5 Access Services via Ingress
Because of the -p "8080:80@loadbalancer" mapping, all ingress paths are exposed on http://localhost:8080.

Users API:
http://localhost:8080/users/

Posts API:
http://localhost:8080/posts/

Metrics:
http://localhost:8080/metrics

Swagger UI:
http://localhost:8080/docs

Grafana Dashboard (after login):
http://localhost:8080/grafana/d/creation-dashboard-678/creation

Grafana credentials:

text
Copy code
username: admin
password: admin
Option 3 – Part 2: Full Cluster Inside a Single Docker Container
Part 2 of the assignment: run the whole k3d cluster, Helm chart, and app inside a single Docker container, using Docker-in-Docker.

3.1 Build the Outer Docker Image
From the repository root (where the root Dockerfile and entrypoint.sh are located):

bash
Copy code
docker build -t fastapi-k8s-lab .
This image will contain:

Docker daemon (DinD)

k3d

kubectl

Helm

The wiki-chart and wiki-service build context

An entrypoint that:

Starts Docker inside the container

Creates a k3d cluster

Installs the Helm chart

Waits until all pods in the wiki namespace are ready

3.2 Run the Container
Run the container with --privileged and port 8080 exposed:

bash
Copy code
docker run --rm --privileged -p 8080:8080 fastapi-k8s-lab
The container will:

Start Docker in Docker.

Create a k3d cluster.

Install the wiki Helm chart into the cluster.

Wait for:

wiki-wiki-service

wiki-postgres

wiki-prometheus

wiki-grafana
pods to be ready.

Keep running, exposing everything on http://localhost:8080.

When the logs show that all pods are ready, you can access the endpoints from your host machine.

API Endpoints
Once the FastAPI service is running (either locally on 8000 or through the cluster on 8080), the core endpoints are:

POST /users
Create a new user.

Request:

json
Copy code
{
  "name": "John Doe"
}
Example:

bash
Copy code
curl -X POST "http://localhost:8080/users" \
  -H "Content-Type: application/json" \
  -d '{"name": "John Doe"}'
Expected response:

json
Copy code
{
  "id": 1,
  "name": "John Doe",
  "created_time": "2025-11-04T10:30:00"
}
POST /posts
Create a new post under an existing user.

Request:

json
Copy code
{
  "user_id": 1,
  "content": "This is my first post!"
}
Example:

bash
Copy code
curl -X POST "http://localhost:8080/posts" \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "content": "This is my first post!"}'
Expected response:

json
Copy code
{
  "post_id": 1,
  "content": "This is my first post!",
  "user_id": 1,
  "created_time": "2025-11-04T10:35:00"
}
GET /user/{id}
Fetch a user by ID.

Example:

bash
Copy code
curl "http://localhost:8080/user/1"
Response:

json
Copy code
{
  "id": 1,
  "name": "John Doe",
  "created_time": "2025-11-04T10:30:00"
}
GET /posts/{id}
Fetch a post by ID.

Example:

bash
Copy code
curl "http://localhost:8080/posts/1"
Response:

json
Copy code
{
  "post_id": 1,
  "content": "This is my first post!",
  "user_id": 1,
  "created_time": "2025-11-04T10:35:00"
}
GET /metrics
Prometheus metrics endpoint for monitoring.

Example:

bash
Copy code
curl "http://localhost:8080/metrics"
Exposed metrics include:

users_created_total

posts_created_total

Additional Python and process metrics (CPU, memory, GC, etc.)

Prometheus and Grafana
Prometheus
Prometheus is deployed inside the cluster and configured to scrape the FastAPI /metrics endpoint.

A typical scrape configuration (already managed by Helm) would look like:

yaml
Copy code
scrape_configs:
  - job_name: "wiki_fastapi"
    static_configs:
      - targets: ["wiki-wiki-service.wiki.svc.cluster.local:8000"]
    metrics_path: "/metrics"
You can port-forward Prometheus if you want to see the UI directly:

bash
Copy code
kubectl port-forward svc/wiki-prometheus -n wiki 9090:9090
Then open http://localhost:9090.

Grafana
Grafana is deployed with an initial dashboard at:

Path in cluster: /d/creation-dashboard-678/creation

Exposed externally through ingress as:

http://localhost:8080/grafana/d/creation-dashboard-678/creation

Default credentials:

text
Copy code
username: admin
password: admin
The dashboard plots the rate of:

users_created_total

posts_created_total

over time in a single graph.

Changing the FastAPI Image Name
The Helm chart allows you to change the FastAPI service image via values.yaml:

yaml
Copy code
fastapi:
  image_name: "your-docker-username/wiki-fastapi:latest"
  replicas: 2
After editing values.yaml, upgrade the release:

bash
Copy code
helm upgrade wiki ./wiki-chart -n wiki
Resource Footprint
The cluster is designed to run comfortably within:

At most 2 CPUs

4 GB RAM

5 GB disk

Each component (FastAPI, PostgreSQL, Prometheus, Grafana) is configured with modest resource requests and limits (tunable in the Helm values).

Summary
This project demonstrates a complete DevOps path:

Start with a simple FastAPI app.

Containerize with Docker.

Replace SQLite with PostgreSQL.

Add Prometheus metrics.

Visualize metrics in Grafana.

Deploy everything with Helm onto k3d.

Package the entire Kubernetes cluster into a single Docker image using Docker-in-Docker.

It is intentionally simple, but it uses the same patterns you would apply in production systems, making it a strong portfolio piece and a practical reference project.