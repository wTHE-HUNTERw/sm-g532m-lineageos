#!/usr/bin/env bash
set -euo pipefail

# Si se ejecuta en el host, relanzar dentro del contenedor Docker
if [ ! -d "/workspace/src" ]; then
    ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    exec "${ROOT_DIR}/scripts/shell.sh" env \
        JOBS="${JOBS:-6}" \
        CLEAN="${CLEAN:-0}" \
        CCACHE_SIZE="${CCACHE_SIZE:-30G}" \
        JAVA_HEAP="${JAVA_HEAP:-4g}" \
        /workspace/scripts/build.sh "$@"
fi

TARGET="${1:-bacon}"
JOBS="${JOBS:-6}"
CLEAN="${CLEAN:-0}"
CCACHE_SIZE="${CCACHE_SIZE:-30G}"
JAVA_HEAP="${JAVA_HEAP:-4g}"

export USER="${USER:-$(whoami)}"
export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache
export CCACHE_DIR=/workspace/ccache
export CCACHE_COMPRESS=1
export LANG=C.UTF-8
export LC_ALL=C.UTF-8
export JAVA_TOOL_OPTIONS="-Xmx${JAVA_HEAP}"
export ANDROID_JACK_VM_ARGS="-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx${JAVA_HEAP}"

cd /workspace/src

ccache -M "${CCACHE_SIZE}" >/dev/null 2>&1 || true

# Aplicar parches si no estan marcados
if [ ! -f "/workspace/src/.repo/.grandppltedx_los18_patches_applied" ]; then
    /workspace/scripts/patches.sh apply
fi

set +u
source build/envsetup.sh
lunch lineage_grandppltedx-userdebug

if [ "${CLEAN}" = "1" ]; then
    echo "==> Ejecutando mka clean..."
    mka clean
fi

echo "==> Compilando objetivo '${TARGET}' con -j${JOBS} (JAVA_HEAP=${JAVA_HEAP})..."
mka -j"${JOBS}" "${TARGET}"
set -u

OUT_DIR="/workspace/src/out/target/product/grandppltedx"
if [ "${TARGET}" = "bacon" ] && [ -d "${OUT_DIR}" ]; then
    ZIP_FILE="$(ls -t "${OUT_DIR}"/lineage-18.1-*-grandppltedx.zip 2>/dev/null | head -n1 || true)"
    if [ -n "${ZIP_FILE}" ]; then
        mkdir -p /workspace/releases
        DEST="/workspace/releases/$(basename "${ZIP_FILE}")"
        cp -f "${ZIP_FILE}" "${DEST}"
        sha256sum "${DEST}" > "${DEST}.sha256"
        echo "==> ROM copiada a: ${DEST}"
        cat "${DEST}.sha256"
    fi
fi
