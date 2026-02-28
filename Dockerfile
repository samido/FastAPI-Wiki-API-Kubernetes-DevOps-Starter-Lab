# Outer image: runs Docker-in-Docker + k3d + kube + helm
FROM docker:24-dind

# Install basic tools
RUN apk add --no-cache bash curl

# Install kubectl (version aligned with k3s)
RUN curl -L "https://dl.k8s.io/release/v1.27.4/bin/linux/amd64/kubectl" -o /usr/local/bin/kubectl \
    && chmod +x /usr/local/bin/kubectl

# Install k3d
RUN curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

# Install Helm 3
RUN curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Create working directory
WORKDIR /workspace

# Copy in service and chart
COPY wiki-service/ ./wiki-service/
COPY wiki-chart/ ./wiki-chart/

# Copy entrypoint script
COPY entrypoint.sh ./entrypoint.sh
RUN chmod +x ./entrypoint.sh

# This image will start Docker daemon and then set up k3d cluster + helm release
ENTRYPOINT ["./entrypoint.sh"]
