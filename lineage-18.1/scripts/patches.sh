#!/usr/bin/env bash
set -euo pipefail

# Si se ejecuta en el host, relanzar dentro del contenedor Docker
if [ ! -d "/workspace/src" ]; then
    ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    exec "${ROOT_DIR}/scripts/shell.sh" /workspace/scripts/patches.sh "$@"
fi

ACTION="${1:-apply}"
ROOT_SRC="/workspace/src"
CUSTOM_PATCHES="/workspace/patches"
MARKER="${ROOT_SRC}/.repo/.grandppltedx_los18_patches_applied"

list_target_dirs() {
    [ -d "${CUSTOM_PATCHES}" ] || return 0
    find "${CUSTOM_PATCHES}" -type f -name '*.patch' -print0 \
        | xargs -0 -r -n1 dirname \
        | sort -u \
        | sed "s|^${CUSTOM_PATCHES}/||"
}

revert_all() {
    echo "==> Revirtiendo parches SM-G532M en repositorios modificados..."
    while IFS= read -r rel_dir; do
        [ -n "${rel_dir}" ] || continue
        if [ -d "${ROOT_SRC}/${rel_dir}/.git" ]; then
            echo "  - reset ${rel_dir}"
            git -C "${ROOT_SRC}/${rel_dir}" reset --hard -q
            git -C "${ROOT_SRC}/${rel_dir}" clean -fd -q
        fi
    done < <(list_target_dirs)
    rm -f "${MARKER}"
}

apply_dir_patches() {
    local rel_dir="$1"
    local patch_dir="${CUSTOM_PATCHES}/${rel_dir}"

    [ -d "${patch_dir}" ] || return 0
    shopt -s nullglob
    local patches=("${patch_dir}"/*.patch)
    shopt -u nullglob
    [ "${#patches[@]}" -gt 0 ] || return 0

    echo "==> Aplicando parches en ${rel_dir} (${#patches[@]} archivos)..."
    for p in "${patches[@]}"; do
        echo "  + $(basename "${p}")"
        git -C "${ROOT_SRC}/${rel_dir}" apply --whitespace=nowarn "${p}"
    done
    if [ -f "${patch_dir}/dt.img" ]; then
        echo "  + dt.img"
        cp -f "${patch_dir}/dt.img" "${ROOT_SRC}/${rel_dir}/dt.img"
    fi
}

case "${ACTION}" in
    revert)
        revert_all
        echo "==> Parches revertidos correctamente."
        ;;
    apply)
        if [ -f "${MARKER}" ]; then
            echo "==> Parches ya aplicados (marker presente). Usa 'reapply' para reaplicar desde limpio."
            exit 0
        fi
        while IFS= read -r rel_dir; do
            [ -n "${rel_dir}" ] || continue
            if [ -d "${ROOT_SRC}/${rel_dir}" ]; then
                apply_dir_patches "${rel_dir}"
            fi
        done < <(list_target_dirs)
        date -u +"%Y-%m-%dT%H:%M:%SZ" > "${MARKER}"
        echo "==> Todos los parches SM-G532M aplicados correctamente."
        ;;
    reapply)
        revert_all
        exec "$0" apply
        ;;
    status)
        if [ -f "${MARKER}" ]; then
            echo "Estado: APLICADOS ($(cat "${MARKER}"))"
        else
            echo "Estado: NO APLICADOS"
        fi
        ;;
    *)
        echo "Uso: $0 {apply|revert|reapply|status}"
        exit 1
        ;;
esac
