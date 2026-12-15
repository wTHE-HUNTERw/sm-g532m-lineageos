#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE_NAME="los14-grandppltedx-builder:ubuntu18.04"

mkdir -p "${ROOT_DIR}/src" "${ROOT_DIR}/ccache"

if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
    echo "La imagen Docker ${IMAGE_NAME} no existe. Ejecutando setup-docker.sh..."
    "${ROOT_DIR}/scripts/setup-docker.sh"
fi

TTY_FLAGS="-i"
if [ -t 0 ] && [ -t 1 ]; then
    TTY_FLAGS="-it"
fi

exec docker run --rm ${TTY_FLAGS} \
    --name "los14-grandppltedx-$$" \
    -e USER="$(whoami)" \
    -v "${ROOT_DIR}/src:/workspace/src" \
    -v "${ROOT_DIR}/ccache:/workspace/ccache" \
    -v "${ROOT_DIR}/local_manifests:/workspace/local_manifests:ro" \
    -v "${ROOT_DIR}/scripts:/workspace/scripts:ro" \
    -w /workspace/src \
    "${IMAGE_NAME}" "$@"
