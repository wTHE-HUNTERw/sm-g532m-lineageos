#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE_NAME="los18-grandppltedx-builder:ubuntu20.04"

echo "==> Construyendo imagen Docker ${IMAGE_NAME} (Ubuntu 20.04 LTS + OpenJDK 11 + git-lfs + repo)..."
docker build \
    --build-arg UID="$(id -u)" \
    --build-arg GID="$(id -g)" \
    --build-arg USERNAME="$(whoami)" \
    -t "${IMAGE_NAME}" \
    -f "${ROOT_DIR}/docker/Dockerfile" \
    "${ROOT_DIR}/docker"

echo "==> Imagen Docker ${IMAGE_NAME} lista."
