#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# En un equipo con ~11 GB de RAM + Jack server (4 GB), usar 6 hilos evita OOM al enlazar.
# Puedes sobreescribirlo: JOBS=8 ./scripts/build.sh
JOBS="${JOBS:-6}"
BUILD_VARIANT="${BUILD_VARIANT:-userdebug}"
TARGET="${TARGET:-bacon}"

"${ROOT_DIR}/scripts/shell.sh" bash -euo pipefail -c "
    cd /workspace/src

    if [ ! -f build/envsetup.sh ] || [ ! -d device/samsung/grandppltedx ]; then
        echo 'ERROR: El código fuente no está sincronizado. Ejecuta primero ./scripts/sync.sh'
        exit 1
    fi

    echo '==> Verificando/aplicando parches requeridos...'
    /workspace/scripts/patches.sh apply

    echo '==> Configurando ccache (50 GB)...'
    export USE_CCACHE=1
    export CCACHE_EXEC=/usr/bin/ccache
    export CCACHE_DIR=/workspace/ccache
    export CCACHE_COMPRESS=1
    ccache -M 50G

    echo '==> Configurando entorno de compilación (LC_ALL=C, OpenJDK 8, Jack 4GB)...'
    export USER=\$(whoami)
    export LC_ALL=C
    export LANG=C
    export JACK_SERVER_VM_ARGUMENTS='-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx4g'
    export ANDROID_JACK_VM_ARGS='-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx4g'

    # Reiniciar Jack server limpiamente si existe
    if [ -x prebuilts/sdk/tools/jack-admin ]; then
        ./prebuilts/sdk/tools/jack-admin kill-server || true
        ./prebuilts/sdk/tools/jack-admin start-server || true
    fi

    # build/envsetup.sh no es compatible con 'set -u'
    set +u
    source build/envsetup.sh
    lunch lineage_grandppltedx-${BUILD_VARIANT}
    echo \"==> Compilando objetivo '${TARGET}' con -j${JOBS}...\"
    make -j${JOBS} ${TARGET}

    echo ''
    echo '==> Compilación finalizada. Archivos generados:'
    ls -lh out/target/product/grandppltedx/lineage-14.1-*.zip 2>/dev/null || ls -lh out/target/product/grandppltedx/
"
