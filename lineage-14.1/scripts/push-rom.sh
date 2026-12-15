#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROM_ZIP="$(ls -t "${ROOT_DIR}"/src/out/target/product/grandppltedx/lineage-14.1-*-UNOFFICIAL-grandppltedx.zip 2>/dev/null | head -n 1 || true)"

if [ -z "${ROM_ZIP}" ] || [ ! -f "${ROM_ZIP}" ]; then
    echo "ERROR: No se encontró el .zip de la ROM compilada."
    exit 1
fi

echo "==> Esperando dispositivo en TWRP (adb)..."
adb devices
echo "==> Copiando $(basename "${ROM_ZIP}") a /sdcard/..."
adb push "${ROM_ZIP}" /sdcard/
echo "==> ¡Listo! Ya puedes flashearla desde Install en TWRP."
