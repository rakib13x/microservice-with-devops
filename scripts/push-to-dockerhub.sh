#!/usr/bin/env bash
set -euo pipefail

# Build all service images and push to Docker Hub
# Usage:
#   export DOCKERHUB_USER=youruser
#   export DOCKERHUB_PASS=yourpassword   # optional if you'll run `docker login` manually
#   ./scripts/push-to-dockerhub.sh --prefix myrepo --tag v1.0.0

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SERVICES=(
  api-gateway
  auth-service
  product-service
  order-service
  admin-service
  admin-ui
  chatting-service
  kafka-service
  logger-service
  recommendation-service
  seller-service
  seller-ui
  user-ui
)

DOCKERHUB_USER=${DOCKERHUB_USER:-}
REPO_PREFIX=""
TAG="latest"

print_usage() {
  cat <<EOF
Usage: $0 [--prefix PREFIX] [--tag TAG]

Environment variables:
  DOCKERHUB_USER   Docker Hub username (required)
  DOCKERHUB_PASS   Docker Hub password (optional; if set the script will login)

Options:
  --prefix PREFIX  Optional repo prefix (images will be pushed as USER/PREFIX-SERVICE:TAG)
  --tag TAG        Image tag to push (default: latest)
EOF
}

# parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --prefix)
      REPO_PREFIX="$2"; shift 2;;
    --tag)
      TAG="$2"; shift 2;;
    -h|--help)
      print_usage; exit 0;;
    *)
      echo "Unknown arg: $1"; print_usage; exit 1;;
  esac
done

if [[ -z "$DOCKERHUB_USER" ]]; then
  echo "ERROR: DOCKERHUB_USER is not set"
  print_usage
  exit 1
fi

if [[ -n "${DOCKERHUB_PASS:-}" ]]; then
  echo "Logging in to Docker Hub as $DOCKERHUB_USER"
  echo "$DOCKERHUB_PASS" | docker login --username "$DOCKERHUB_USER" --password-stdin
else
  echo "Note: DOCKERHUB_PASS not set. Make sure you are logged in locally (docker login) or set DOCKERHUB_PASS."
fi

push_image() {
  local svc="$1"
  local img_name
  if [[ -n "$REPO_PREFIX" ]]; then
    img_name="$DOCKERHUB_USER/${REPO_PREFIX}-${svc}:$TAG"
  else
    img_name="$DOCKERHUB_USER/${svc}:$TAG"
  fi

  echo "\nBuilding $svc -> $img_name"
  docker build -t "$img_name" -f "apps/$svc/Dockerfile" .

  echo "Pushing $img_name"
  docker push "$img_name"
}

echo "Starting build+push for ${#SERVICES[@]} services with tag '$TAG'"
for svc in "${SERVICES[@]}"; do
  # Skip services without Dockerfile
  if [[ ! -f "apps/$svc/Dockerfile" ]]; then
    echo "Skipping $svc: Dockerfile not found at apps/$svc/Dockerfile"
    continue
  fi
  push_image "$svc"
done

echo "\nAll done. Images pushed with tag: $TAG"
