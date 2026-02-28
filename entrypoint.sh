#!/bin/sh
set -e

echo ">>> Starting Docker daemon (Docker-in-Docker)..."
/usr/local/bin/dockerd-entrypoint.sh dockerd &

# Wait for Docker daemon to be ready
echo ">>> Waiting for Docker daemon to be ready..."
until docker ps >/dev/null 2>&1; do
  echo "   ... still waiting for Docker ..."
  sleep 1
done
echo ">>> Docker is ready."

# Build the FastAPI app image INSIDE this container
echo ">>> Building wiki-service Docker image..."
docker build -t wiki-service:local ./wiki-service

# Create k3d cluster (only if not created yet)
# Expose k8s Ingress LoadBalancer port 80 -> container port 8080
echo ">>> Creating k3d cluster wiki-cluster (if not exists)..."
k3d cluster create wiki-cluster \
  --api-port 6550 \
  --servers 1 \
  --agents 1 \
  -p "8080:80@loadbalancer" || echo "Cluster already exists, continuing..."

# Set kubeconfig
export KUBECONFIG=/root/.kube/config
k3d kubeconfig get wiki-cluster > "$KUBECONFIG"

echo ">>> Verifying cluster..."
kubectl cluster-info

# Create namespace (idempotent)
kubectl create namespace wiki 2>/dev/null || echo "namespace wiki already exists"

# Install / upgrade Helm chart, pointing it at our local image
echo ">>> Installing Helm chart..."
helm upgrade --install wiki ./wiki-chart \
  --namespace wiki \
  --set fastapi.image_name=wiki-service:local

echo ">>> Waiting for pods in namespace wiki to be Ready..."
kubectl wait --namespace wiki \
  --for=condition=Ready pods --all \
  --timeout=180s || echo "Some pods may not have become Ready in time, check manually."

echo ">>> Cluster is up. Exposed endpoints (inside this container) on port 8080:"
echo "    - http://localhost:8080/users/"
echo "    - http://localhost:8080/posts/"
echo "    - http://localhost:8080/metrics"
echo "    - http://localhost:8080/grafana/d/creation-dashboard-678/creation"

# Keep container running
tail -f /dev/null
