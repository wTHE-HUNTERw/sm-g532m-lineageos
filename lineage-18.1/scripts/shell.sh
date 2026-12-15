#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE_NAME="los18-grandppltedx-builder:ubuntu20.04"

mkdir -p "${ROOT_DIR}/src" "${ROOT_DIR}/ccache" "${ROOT_DIR}/patches" "${ROOT_DIR}/releases"

if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
    echo "La imagen Docker ${IMAGE_NAME} no existe. Ejecutando setup-docker.sh..."
    "${ROOT_DIR}/scripts/setup-docker.sh"
fi

TTY_FLAGS="-i"
if [ -t 0 ] && [ -t 1 ]; then
    TTY_FLAGS="-it"
fi

exec docker run --rm ${TTY_FLAGS} \
    --name "los18-grandppltedx-$$" \
    --hostname "los18-builder" \
    -e USER="$(whoami)" \
    -v "${ROOT_DIR}/src:/workspace/src" \
    -v "${ROOT_DIR}/ccache:/workspace/ccache" \
    -v "${ROOT_DIR}/local_manifests:/workspace/local_manifests:ro" \
    -v "${ROOT_DIR}/patches:/workspace/patches:ro" \
    -v "${ROOT_DIR}/scripts:/workspace/scripts:ro" \
    -v "${ROOT_DIR}/releases:/workspace/releases" \
    -w /workspace/src \
    "${IMAGE_NAME}" "$@"
