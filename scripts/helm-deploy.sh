#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

CHART_DIR="charts/eshop"
RELEASE_NAME=${1:-eshop}
NAMESPACE=${2:-eshop}

echo "Installing/upgrading Helm release '$RELEASE_NAME' in namespace '$NAMESPACE'"
helm upgrade --install "$RELEASE_NAME" "$CHART_DIR" -n "$NAMESPACE" --create-namespace

echo "Done. Run 'kubectl -n $NAMESPACE get all' to check resources."
