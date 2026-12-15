#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SYNC_JOBS="${SYNC_JOBS:-4}"

mkdir -p "${ROOT_DIR}/src" "${ROOT_DIR}/ccache"

"${ROOT_DIR}/scripts/shell.sh" bash -euo pipefail -c "
    cd /workspace/src

    if [ ! -d .repo ]; then
        echo '==> Inicializando repositorio LineageOS 14.1 (cm-14.1)...'
        repo init -u https://github.com/LineageOS/android.git -b cm-14.1 --depth=1 --no-repo-verify
    else
        echo '==> Repositorio ya inicializado en /workspace/src/.repo'
    fi

    echo '==> Instalando local_manifests/grandppltedx.xml...'
    mkdir -p .repo/local_manifests
    cp -f /workspace/local_manifests/grandppltedx.xml .repo/local_manifests/grandppltedx.xml

    # Revertir parches antes de sincronizar si ya existen los directorios
    if [ -d device/samsung/grandppltedx/patches ] && [ -d frameworks/av ]; then
        echo '==> Revirtiendo parches locales antes de repo sync...'
        /workspace/scripts/patches.sh revert || true
    fi

    echo '==> Sincronizando código fuente (esto descarga ~25-40 GB, puede tardar bastante)...'
    repo sync -c --no-clone-bundle --no-tags --force-sync -j${SYNC_JOBS}

    if [ -d external/chromium-webview/prebuilt/arm ]; then
        echo '==> Descargando binario Git LFS de chromium-webview (arm)...'
        git -C external/chromium-webview/prebuilt/arm lfs pull
    fi

    echo '==> Aplicando parches del dispositivo grandppltedx...'
    /workspace/scripts/patches.sh apply

    echo '==> ¡Sincronización y parches completados!'
"
