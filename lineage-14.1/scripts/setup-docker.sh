#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE_NAME="los14-grandppltedx-builder:ubuntu18.04"

echo "==> Construyendo imagen Docker: ${IMAGE_NAME}"
docker build \
    --build-arg USER_ID="$(id -u)" \
    --build-arg GROUP_ID="$(id -g)" \
    --build-arg USERNAME="$(whoami)" \
    -t "${IMAGE_NAME}" \
    -f "${ROOT_DIR}/docker/Dockerfile" \
    "${ROOT_DIR}/docker"

echo "==> Imagen Docker lista: ${IMAGE_NAME}"
