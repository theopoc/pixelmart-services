#!/usr/bin/env bash
# Build and push the 3 Pixelmart images to floci's ECR.
# Usage: scripts/push-images.sh <tag>      (requires: labenv)
set -euo pipefail

TAG="${1:?usage: $0 <tag>}"
: "${AWS_ENDPOINT_URL:?AWS_ENDPOINT_URL is not set: run 'labenv' first}"

REGISTRY="000000000000.dkr.ecr.us-east-1.localhost:4566"
SERVICES=(catalog-api order-worker web-frontend)

cd "$(dirname "$0")/.."

aws ecr get-login-password --endpoint-url "$AWS_ENDPOINT_URL" \
  | docker login --username AWS --password-stdin "$REGISTRY"

for service in "${SERVICES[@]}"; do
  image="$REGISTRY/pixelmart/$service:$TAG"
  echo "==> $image"
  docker build -t "$image" "services/$service"
  docker push "$image"
done

echo "Pushed ${#SERVICES[@]} images with tag $TAG"

