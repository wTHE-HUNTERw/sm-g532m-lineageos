# LineageOS 14.1 (Android 7.1.2) — Samsung Galaxy Grand Prime+ / J2 Prime (`SM-G532M` / `grandpplteub`)

Entorno local y compilación completada de **LineageOS 14.1 (Android 7.1.2 Nougat)** basada en el hilo oficial de XDA:
- **Hilo de XDA:** https://xdaforums.com/t/rom-g532x-7-1-2-beta-lineageos-14-1-for-galaxy-j2-prime.3946388/
- **Modelo objetivo:** Samsung Galaxy Grand Prime+ / J2 Prime **SM-G532M** (`grandpplteub`), compatible también con `SM-G532G` (`grandppltedx`), `SM-G532F` (`grandpplteser`) y `SM-G532MT` (`grandppltedtvvj`).
- **SoC:** MediaTek MT6737T

---

## ROM compilada

Archivo flasheable por TWRP:
```text
src/out/target/product/grandppltedx/lineage-14.1-20261211-UNOFFICIAL-grandppltedx.zip
```

---

## Correcciones incluidas respecto a las builds originales de XDA

1. **Carga apagada / bug de quedarse trabado en el logo al descargarse a 0%** (`BoardConfig.mk`, `rootdir/init.mt6735.rc`):
   - Se eliminó el montaje inválido `support_scfs` y el binario `lpm` de Android 6.0 que fallaba al arrancar en modo cargador.
   - Se activó `BOARD_CHARGING_MODE_BOOTING_LPM := /sys/class/power_supply/battery/batt_lp_charging`, `BOARD_CHARGER_ENABLE_SUSPEND := true`, `BOARD_CHARGER_SHOW_PERCENTAGE := true` y el servicio nativo `service charger /charger` (`/sbin/healthd` en ramdisk con `cm_battery_scale.png`).
2. **Adaptación completa para SM-G532M (`grandpplteub`) Single-SIM y Dual-SIM** (`init/init_grandpplte.cpp`, `lineage.mk`):
   - Detección automática de variante por `ro.boot.bootloader` (`G532M` → `SM-G532M` / `grandpplteub`).
   - Uso de `property_override` (`__system_property_update`) para que `/proc/simslot_count` sobrescriba correctamente `ro.multisim.simslotcount` y `persist.radio.multisim.config` tanto en modelos de 1 SIM como de 2 SIM.
3. **Grabación de video en cámara nativa (`Snap`)** (`configs/media/media_codecs.xml`, `configs/media/media_profiles.xml`):
   - Sustituido `media_codecs_google_video_le.xml` (que limitaba `OMX.google.h264.encoder` a `896x896` y `2 Mbps`) por `media_codecs_google_video.xml` (habilita hasta `1920x1088` y `12 Mbps`, además de mejor soporte HEVC/VP9).
   - Ajustado el bitrate 720p a `8 Mbps` y `maxBitRate="12000000"` para el codificador H.264 por software.
4. **Audio 3.5 mm, batería, CPU DVFS, Deep Sleep, SELinux y USB/ADB** (rama `cm-14.1-g` de `almondnguyen` + fix de cierre de llaves en `configs/audio/audio_policy.conf`):
   - Redirección de audio a audífonos 3.5 mm con silenciado del altavoz y `audio_hal_version 2.0`.
   - Eliminación de `CONFIG_CPU_DVFS_PERFORMANCE_TEST` (CPU trabada a 1.44 GHz) + tabla OPP MT6737T + fix de tormenta EINT (2.2/s) en suspensión.
   - Re-disparo del gadget USB al finalizar el arranque y etiquetas SELinux de daemons en `/system/bin`.
5. **Entorno de compilación local en Ubuntu 24.04 mediante Docker (`ubuntu:18.04`)**:
   - OpenJDK 8 con `TLSv1`/`TLSv1.1` habilitados para Jack server, `USER` exportado para Jack, Python 2.7 + Python 3.8 (`repo`), `git-lfs` (descarga real de `webview.apk` de 80 MB) y `ccache` (50 GB).

---

## Instalación recomendada en tu SM-G532M (vía TWRP)

1. Haz un **Backup completo (Nandroid)** en TWRP (incluyendo **`EFS`**, **`Boot`**, `System` y `Data`).
2. Haz **Wipe** → *Dalvik / ART Cache*, *System*, *Data* y *Cache*.
3. Flashea `lineage-14.1-20261211-UNOFFICIAL-grandppltedx.zip`.
4. *(Opcional)* Si quieres Google Play, flashea **OpenGApps ARM 7.1 Pico** (o Nano) justo después de la ROM.
5. Reinicia a sistema (el primer arranque tarda 3–6 minutos).

---

## Comandos para recompilar o modificar en local

```bash
# Recompilación incremental rápida (~1-10 min gracias a ccache y out/):
./scripts/build.sh

# Abrir terminal dentro del contenedor de compilación:
./scripts/shell.sh

# Verificar/aplicar/revertir parches de frameworks:
./scripts/patches.sh status
./scripts/patches.sh apply
./scripts/patches.sh revert
```
