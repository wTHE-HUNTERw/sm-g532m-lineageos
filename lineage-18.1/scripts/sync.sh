#!/usr/bin/env bash
set -euo pipefail

# Si se ejecuta en el host, relanzar dentro del contenedor Docker
if [ ! -d "/workspace/src" ]; then
    ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    exec "${ROOT_DIR}/scripts/shell.sh" env SYNC_JOBS="${SYNC_JOBS:-8}" APPLY_PATCHES="${APPLY_PATCHES:-0}" /workspace/scripts/sync.sh "$@"
fi

SYNC_JOBS="${SYNC_JOBS:-8}"
APPLY_PATCHES="${APPLY_PATCHES:-0}"

cd /workspace/src

echo "==> [1/4] Inicializando repo de LineageOS 18.1 (shallow --depth=1)..."
repo init \
    -u https://github.com/LineageOS/android.git \
    -b lineage-18.1 \
    --git-lfs \
    --depth=1

echo "==> [2/4] Instalando local_manifests/grandppltedx.xml..."
mkdir -p .repo/local_manifests
cp -f /workspace/local_manifests/grandppltedx.xml .repo/local_manifests/grandppltedx.xml

echo "==> [3/4] Sincronizando fuentes con -j${SYNC_JOBS}..."
repo sync -c --force-sync --no-clone-bundle --no-tags -j"${SYNC_JOBS}"

echo "==> [4/4] Verificando binario Git LFS de chromium-webview (arm)..."
if [ -d "external/chromium-webview/prebuilt/arm" ]; then
    git -C external/chromium-webview/prebuilt/arm lfs pull || true
    ls -lh external/chromium-webview/prebuilt/arm/webview.apk || true
fi

if [ "${APPLY_PATCHES}" = "1" ]; then
    /workspace/scripts/patches.sh apply
fi

echo "==> Sincronizacion de LineageOS 18.1 completada."
