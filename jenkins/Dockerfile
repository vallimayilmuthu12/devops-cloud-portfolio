
FROM jenkins/jenkins:2.580.3

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    docker.io \
    python3 \
    python3-venv \
    git \
    curl \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Copy Docker CLI from official Docker image
COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker


# Install kubectl
RUN KUBECTL_VERSION="$(curl -L -s https://dl.k8s.io/release/stable.txt)" && \
    curl -LO "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl" && \
    install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl && \
    rm kubectl

USER jenkins
