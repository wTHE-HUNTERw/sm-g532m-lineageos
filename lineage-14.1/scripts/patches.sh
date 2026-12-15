#!/usr/bin/env bash
set -euo pipefail

# Script idempotente para aplicar/revertir/verificar los parches requeridos por grandppltedx
# Puede ejecutarse directamente desde el host o dentro del contenedor.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ACTION="${1:-apply}"

if [ -d "/workspace/src" ]; then
    SRC_DIR="/workspace/src"
else
    SRC_DIR="${ROOT_DIR}/src"
fi

PATCH_ROOT="${SRC_DIR}/device/samsung/grandppltedx/patches"
MARKER_FILE="${SRC_DIR}/.repo/.grandppltedx_patches_applied"
DIRS=("frameworks/av" "frameworks/base" "frameworks/native")

if [ ! -d "${PATCH_ROOT}" ]; then
    echo "ERROR: No se encontró ${PATCH_ROOT}. Ejecuta primero ./scripts/sync.sh"
    exit 1
fi

is_patched() {
    [ -f "${MARKER_FILE}" ] || return 1
    for dir in "${DIRS[@]}"; do
        [ -n "$(git -C "${SRC_DIR}/${dir}" status --porcelain 2>/dev/null)" ] || return 1
    done
    return 0
}

apply_patches() {
    if is_patched; then
        echo "==> Todos los parches de grandppltedx ya están aplicados."
        return 0
    fi

    # Asegurar árbol limpio antes de aplicar en orden (varios parches tocan el mismo archivo)
    revert_patches

    for dir in "${DIRS[@]}"; do
        target="${SRC_DIR}/${dir}"
        pdir="${PATCH_ROOT}/${dir}"
        if [ ! -d "${target}" ]; then
            echo "ERROR: No existe el directorio fuente ${target}"
            exit 1
        fi
        echo "==> Aplicando parches para ${dir}..."
        for patch in "${pdir}"/*.patch; do
            [ -e "${patch}" ] || continue
            pname="$(basename "${patch}")"
            echo "  [+] ${pname}"
            git -C "${target}" apply --verbose "${patch}"
        done
    done
    touch "${MARKER_FILE}"
    echo "==> Todos los parches de grandppltedx están aplicados."
}

revert_patches() {
    for dir in "${DIRS[@]}"; do
        target="${SRC_DIR}/${dir}"
        if [ -d "${target}" ]; then
            echo "==> Revirtiendo cambios en ${dir}..."
            git -C "${target}" reset --hard
            git -C "${target}" clean -f -d
        fi
    done
    rm -f "${MARKER_FILE}"
    echo "==> Parches revertidos."
}

status_patches() {
    if is_patched; then
        echo "==> Estado: TODOS los parches de grandppltedx están aplicados."
        exit 0
    else
        echo "==> Estado: Parches PENDIENTES o incompletos."
        exit 1
    fi
}

case "${ACTION}" in
    apply)  apply_patches ;;
    revert) revert_patches ;;
    status) status_patches ;;
    *)
        echo "Uso: $0 [apply|revert|status]"
        exit 1
        ;;
esac
