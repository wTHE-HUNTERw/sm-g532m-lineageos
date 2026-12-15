#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ODIN4="${ROOT_DIR}/tools/odin4"
TWRP_TAR="${ROOT_DIR}/tools/twrp-grandpplte.tar"

if [ ! -x "${ODIN4}" ] || [ ! -f "${TWRP_TAR}" ]; then
    echo "ERROR: Falta ${ODIN4} o ${TWRP_TAR}"
    exit 1
fi

if systemctl is-active --quiet ModemManager 2>/dev/null; then
    echo "==> Pausando ModemManager..."
    sudo systemctl stop ModemManager || true
fi

if lsmod | grep -q "^cdc_acm "; then
    echo "==> Descargando módulo cdc_acm (recomendado por Odin4 en Linux)..."
    sudo rmmod cdc_acm || true
fi

echo "==> Dispositivos detectados por Odin4:"
"${ODIN4}" -l

echo "==> Flasheando TWRP (${TWRP_TAR}) con Odin4 oficial..."
"${ODIN4}" -a "${TWRP_TAR}"

echo ""
echo "==> ¡TWRP flasheado! Mantén Volumen Arriba + Home + Power apenas reinicie para entrar directo a TWRP."
