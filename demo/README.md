# Kubernetes manifests for local Minikube deployment

This folder contains a minimal set of Kubernetes manifests and a helper script to deploy a subset of the `eshop` microservices to Minikube.

Included resources:
- `namespace.yaml` - creates the `eshop` namespace
- `configmap.yaml` - basic `NODE_ENV` config map (add secrets for sensitive data)
- `api-gateway-deployment.yaml` - Deployment + NodePort Service for the API gateway (exposes nodePort `30080`)
- `auth-service-deployment.yaml` - Deployment + ClusterIP Service
- `product-service-deployment.yaml` - Deployment + ClusterIP Service
- `order-service-deployment.yaml` - Deployment + ClusterIP Service
- `ingress.yaml` - Ingress mapping `eshop.local` -> `api-gateway` (requires ingress controller)
- `deploy-minikube.sh` - helper to build images and apply manifests

Quick start (tested with Minikube):

1. Start minikube and enable ingress addon (optional but recommended):

```bash
minikube start --driver=docker
minikube addons enable ingress
```

2. From the repo root, run the deploy script:

```bash
chmod +x k8s/deploy-minikube.sh
./k8s/deploy-minikube.sh
```

3. If using the Ingress, add an /etc/hosts entry for `eshop.local` pointing to `$(minikube ip)`:

```bash
echo "$(minikube ip) eshop.local" | sudo tee -a /etc/hosts
```

4. Verify:

```bash
kubectl -n eshop get all
curl http://<minikube-ip>:30080/   # NodePort
curl http://eshop.local/           # Ingress (if configured)
```

Notes and next steps:
- These manifests are intentionally minimal. Services that rely on databases (Postgres/Prisma), Redis, Kafka, or external secrets will need Secrets, ConfigMaps, and appropriate Services/StatefulSets.
- For Kafka, Postgres, Redis and other stateful components consider using Bitnami/official Helm charts instead of hand-rolled manifests.
- Update `k8s/configmap.yaml` or create Secrets for credentials and connection strings.
