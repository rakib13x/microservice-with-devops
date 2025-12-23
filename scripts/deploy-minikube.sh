#!/usr/bin/env bash
set -euo pipefail

# Build images (prefer `minikube image build` if available) and apply k8s manifests
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SERVICES=(api-gateway auth-service product-service order-service admin-service admin-ui chatting-service kafka-service logger-service recommendation-service seller-service)
IMAGES=(eshop-api-gateway:local eshop-auth-service:local eshop-product-service:local eshop-order-service:local eshop-admin-service:local eshop-admin-ui:local eshop-chatting-service:local eshop-kafka-service:local eshop-logger-service:local eshop-recommendation-service:local eshop-seller-service:local)

echo "Building images for services: ${SERVICES[*]}"

if minikube image build --help >/dev/null 2>&1; then
  for i in "${!SERVICES[@]}"; do
    svc=${SERVICES[$i]}
    img=${IMAGES[$i]}
    echo "minikube image build -t $img -f apps/$svc/Dockerfile ."
    # Some apps use multi-stage builds and expect the repo root as context
    minikube image build -t "$img" -f "apps/$svc/Dockerfile" .
  done
else
  echo "minikube image build not available; using Docker inside minikube via eval"
  eval "$(minikube -p minikube docker-env)"
  for i in "${!SERVICES[@]}"; do
    svc=${SERVICES[$i]}
    img=${IMAGES[$i]}
    echo "docker build -t $img -f apps/$svc/Dockerfile ."
    docker build -t "$img" -f "apps/$svc/Dockerfile" .
  done
fi

echo "Applying Kubernetes manifests in k8s/ to namespace 'eshop'"
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/api-gateway-deployment.yaml
kubectl apply -f k8s/auth-service-deployment.yaml
kubectl apply -f k8s/product-service-deployment.yaml
kubectl apply -f k8s/order-service-deployment.yaml
kubectl apply -f k8s/admin-service-deployment.yaml
kubectl apply -f k8s/admin-ui-deployment.yaml
kubectl apply -f k8s/chatting-service-deployment.yaml
kubectl apply -f k8s/kafka-service-deployment.yaml
kubectl apply -f k8s/logger-service-deployment.yaml
kubectl apply -f k8s/recommendation-service-deployment.yaml
kubectl apply -f k8s/seller-service-deployment.yaml
kubectl apply -f k8s/ingress.yaml || true

echo "Waiting for pods to be ready (namespace: eshop)"
kubectl -n eshop wait --for=condition=available --timeout=120s deployment/api-gateway || true
kubectl -n eshop get all

echo "Done. If using Ingress, enable minikube addon ingress and add 'eshop.local' -> $(minikube ip) to /etc/hosts"
