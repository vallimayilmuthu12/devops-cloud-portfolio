#!/bin/bash

set -e

IMAGE="flask-ci-cd:jenkins"

echo "Step 1: Loading Docker image into Minikube..."
minikube image load "$IMAGE"

echo "Step 2: Applying Kubernetes manifests..."
minikube kubectl -- apply -f kubernetes/deployment.yaml
minikube kubectl -- apply -f kubernetes/service.yaml

echo "Step 3: Waiting for deployment rollout..."
minikube kubectl -- rollout status deployment/flask-app --timeout=120s

echo "Step 4: Checking running pods..."
minikube kubectl -- get pods

echo "Deployment completed successfully!"
