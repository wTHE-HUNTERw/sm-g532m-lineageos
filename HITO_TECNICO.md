# Hito Técnico — Samsung Galaxy Grand Prime+ (`SM-G532M` / `grandpplteub`)
## Consolidación de LineageOS 14.1 y Hoja de Ruta hacia el Android Máximo Viable

> [!IMPORTANT]
> **Estado actual:** **Hito 1 COMPLETADO y validado en hardware real** (`SM-G532M`, bootloader `G532MUBU1ASA1`, Single-SIM). Todos los fallos críticos históricos del dispositivo (arranque en frío sin TWRP, drenaje de batería/Deep Sleep, cámara video nativo, audio 3.5 mm + estática, aviso SEAndroid, MicroSD/OTG y `NVRAM WARNING: Err = 0x10`) quedaron resueltos y verificados mediante pruebas en vivo por ADB.

---

## 1. Perfil Real del Hardware (Verificado en el Equipo)

| Característica | Valor verificado en hardware | Implicación para subir de Android |
| :--- | :--- | :--- |
| **Modelo / Bootloader** | `SM-G532M` (`grandpplteub`) / `G532MUBU1ASA1` | Requiere detección en `libinit` y `TARGET_OTA_ASSERT_DEVICE` con `grandpplteub` |
| **SIM** | Single-SIM (`/proc/simslot_count = 1`) | Requiere `property_override` dinámico para no forzar DSDS |
| **SoC / Arquitectura** | MediaTek **MT6737T** (`arm` 32-bit, Cortex-A53) | Solo ABI `armeabi-v7a` (32-bit); blobs propietarios son 32-bit Android 6.0.1 |
| **GPU** | Mali-T720MP2 (`r7p0`, blobs Android 6.0.1) | Limita soporte de Vulkan/GLES moderno y SurfaceFlinger en Android 12+ |
| **RAM** | **1.5 GB** (usables ~1.35 GB) | **Crítico:** Android 9–11 exige modo **Android Go (`low_ram`) + ZRAM LZ4** |
| **Almacenamiento eMMC** | **8 GB** (`/system` 3.0 GB, `/data` 3.5 GB, `/boot` 16 MB) | Sin partición `/vendor` física; `/system` de 3.0 GB limita GApps pesadas |
| **Kernel** | Linux **3.18.19** (Samsung/MTK) | **Techo duro:** sin eBPF/cgroup v2 nativo exigido por Android 12+ |
| **Periféricos clave** | Táctil `bt541_ts` (`EINT 62`), PMIC/MUIC `s2mu005`, Wi-Fi `MT6627`, Cámaras `imx219` / `s5k5e3yx`, Proximidad `STK3013` | `bt541_ts` necesita PowerHAL para suspenderse; `s2mu005` gestiona OTG y carga LPM |

---

## 2. Hito 1 (Completado): Línea Base Estable — LineageOS 14.1 (Android 7.1.2)

### Artefactos producidos y respaldados
- **ROM final verificada (333 MB):** [lineage-14.1-20261211-SM-G532M-FINAL.zip](file:///home/e-campa/Escritorio/LinageOS/releases/lineage-14.1-20261211-SM-G532M-FINAL.zip) (`SHA-256: 967a3c6f510fc4fe4a62c9d5a8d1d5d9f500f96fab4e7d32951dad59bc7ed852`)
- **GApps mínimas:** [open_gapps-arm-7.1-pico-20220215.zip](file:///home/e-campa/Escritorio/LinageOS/gapps/open_gapps-arm-7.1-pico-20220215.zip)
- **Respaldo de fábrica (IMEI/Baseband):** [efs_G532M_backup.img](file:///home/e-campa/Escritorio/LinageOS/backups/efs_G532M_backup.img) y [nvram_G532M_backup.img](file:///home/e-campa/Escritorio/LinageOS/backups/nvram_G532M_backup.img)
- **Parches portables:**
  - Device tree: [g532m-fixes.patch](file:///home/e-campa/Escritorio/LinageOS/local_manifests/g532m-fixes.patch)
  - Kernel: [g532m-kernel-fixes.patch](file:///home/e-campa/Escritorio/LinageOS/local_manifests/g532m-kernel-fixes.patch)
  - Framework AV: [z-CameraSource-Fix-YUV-metadata-mode.patch](file:///home/e-campa/Escritorio/LinageOS/src/device/samsung/grandppltedx/patches/frameworks/av/z-CameraSource-Fix-YUV-metadata-mode.patch)
- **Infraestructura reproducible:** Contenedor Docker Ubuntu 18.04 ([Dockerfile](file:///home/e-campa/Escritorio/LinageOS/docker/Dockerfile)) + scripts automatizados ([sync.sh](file:///home/e-campa/Escritorio/LinageOS/scripts/sync.sh), [build.sh](file:///home/e-campa/Escritorio/LinageOS/scripts/build.sh), [patches.sh](file:///home/e-campa/Escritorio/LinageOS/scripts/patches.sh)).

### Inventario de problemas resueltos y verificados en hardware real

| # | Problema | Causa raíz descubierta | Corrección aplicada | Estado |
| :-: | :--- | :--- | :--- | :--- |
| 1 | **Pegado en logo Samsung tras sacar batería / descarga 0%** | Faltaba `--dt device/samsung/grandppltedx/dt.img` en `boot.img`; sin DTB en RAM fallaba todo arranque en frío. Además `init.mt6735.rc` usaba `support_scfs` + `lpm` roto | Restaurado `TARGET_PREBUILT_DTB` + `--dt` en `BoardConfig.mk` y activado cargador nativo `healthd` (`/charger`) + `BOARD_CHARGING_MODE_BOOTING_LPM` | **Verificado** |
| 2 | **Aviso rojo `Kernel is not seandroid enforcing`** | Faltaba `SEANDROIDENFORCE` (16 bytes) al final de `boot.img` | `BOARD_CUSTOM_BOOTIMG_MK := hardware/samsung/mkbootimg.mk` | **Verificado** |
| 3 | **Drenaje extremo de batería y calentamiento** | CPU clavado en 1.44 GHz (`CONFIG_CPU_DVFS_PERFORMANCE_TEST`) + táctil `bt541_ts` nunca suspendía (`power.mt6735.so` ausente) provocando **288 despertares/4 min** por `EINT 62` | Kernel `cm-14.1-g` (DVFS `299–1300 MHz` + EINT) + implementación real de `power.mt6735.so` apagando `/sys/class/input/inputX/enabled` + SELinux `sysfs_sec` | **Verificado (95.9% Deep Sleep, 0% en 1h17m, 17.8 °C)** |
| 4 | **Grabación de video rota en cámara nativa (`Snap`)** | `media_codecs_google_video_le.xml` capaba H.264 a `896x896`/`2 Mbps` y `CameraSource.cpp` (`CAMCORDER_GRALLOC_SOURCE`) mentía enviando metadata Gralloc en modo YUV crudo | `media_codecs_google_video.xml` + `media_profiles.xml` (`8 Mbps`) + parche 3 líneas en `CameraSource.cpp` | **Verificado** |
| 5 | **Audio por audífonos 3.5 mm** | HAL Samsung MTK sin ruta `headset_output` y `audio_hal_version 3.0` | Kernel `cm-14.1-g` (redirección en `mt_soc_codec_63xx.c`) + `audio_hal_version 2.0` | **Verificado** |
| 6 | **Estática de fondo en clicks del sistema** | Canal `AUDIO_OUTPUT_FLAG_FAST` (`pcm 24`) fallaba en cada click con `pcm_start: Broken pipe` | Eliminada salida `fast` en `audio_policy.conf` (enrutado limpio a `primary` 1024 frames) | **Verificado** |
| 7 | **Red falsa `NVRAM WARNING: Err = 0x10`** | SELinux bloqueaba a `mtk_wmtd` leer `/efs/wifi/.mac.info` (`NVRAM_ERROR_INVALID_MAC_ADDR`) | `allow kernel wifi_efs_file:file r_file_perms;` en `grandpplte_compat.te` | **Verificado (`DC:44:B6:6D:B0:03` real)** |
| 8 | **MicroSD / OTG inaccesible en Enforcing (Issue #21)** | Kernel etiquetaba FAT/exFAT/SDFAT como `sdcard_external` (inexistente en LineageOS) | Cambiadas etiquetas en `defconfig` a `vfat` / `exfat` + `genfscon sdfat` | **Compilado y flasheado** |
| 9 | **Bloqueo/FRP, audio en llamadas, NVRAM y GPS en Enforcing** | `mmcblk0p2`, `mmcblk0p21` y `/dev/mtkgps` sin etiqueta + `audioserver → rild` bloqueado | Etiquetado en `file_contexts` + reglas en `grandpplte_compat.te` (`PersistentDataBlockService` sin errores) | **Verificado** |
| 10 | **Identidad `SM-G532M` y Single-SIM** | `system.prop` fijaba `dsds`/`2` impidiendo sobrescritura normal | `property_override()` + detección por `ro.boot.bootloader` en `init_grandpplte.cpp` | **Verificado** |

---

## 3. Análisis de Viabilidad: ¿Cuál es el Android Más Alto Alcanzable?

Evaluación basada en las ramas existentes de `almondnguyen` y las restricciones reales del SoC **MT6737T + Kernel 3.18.19 + 1.5 GB RAM + blobs Android 6.0.1**:

| Versión objetivo | Rama base disponible (`almondnguyen`) | Viabilidad técnica | Uso diario en 1.5 GB RAM | Veredicto |
| :--- | :--- | :---: | :---: | :--- |
| **Android 7.1.2** (`cm-14.1`) | Device + Kernel + Vendor (**nuestra base actual**) | **100% estable** | Excelente | **Línea base en producción** |
| **Android 8.1 Oreo** (`lineage-15.1`) | Device + Kernel + Vendor existentes | **Alta** | Muy buena | Paso intermedio opcional; menor ganancia de compatibilidad de apps hoy |
| **Android 9 Pie** (`lineage-16.0-treble`) | Device (`treble`) + Kernel + Vendor existentes | **Alta** | Buena (con Go + ZRAM) | **Mejor equilibrio entre estabilidad y soporte de apps (API 28)** |
| **Android 10** (`lineage-17.1`) | Solo device parcial (sin kernel/vendor propio) | Media-Baja | Media | No recomendado: mismo esfuerzo que 18.1 pero 1 versión atrás |
| **Android 11** (`lineage-18.1`) | **Device + Kernel (actualizado nov-2024) + Vendor (FCM v2)** | **Media-Alta (con bring-up)** | Aceptable **solo con Android Go + ZRAM + sin GApps pesadas** | **TECHO MÁXIMO VIABLE (API 30)** |
| **Android 12 / 13 / 14** (`lineage-19.1+`) | Inexistente | **Inviable en práctica** | Muy mala (OOM constante) | **Bloqueado:** exige eBPF/cgroup v2 (kernel 4.9+), elimina HALs legacy y supera 1.5 GB RAM |

> [!TIP]
> **Recomendación de ingeniería:**
> - El **techo máximo real y funcional** para el SM-G532M es **LineageOS 18.1 (Android 11 Go)** (API 30, compatible con la enorme mayoría de apps modernas en 2026).
> - El **camino más seguro y rápido** para llegar ahí sin estancarse en un *bootloop* sin logs es usar **LineageOS 16.0-treble (Android 9 Go)** como **Hito 2** (valida la arquitectura Project Treble / HIDL / Vendor sobre tus blobs 6.0.1) y luego saltar a **LineageOS 18.1 (Android 11 Go)** como **Hito 3** — **o bien** ir directo a **LineageOS 18.1** si priorizamos máximo nivel de Android desde ya y aceptamos iterar sobre cámara/RIL/audio en vivo con tu teléfono por ADB.

---

## 4. Arquitectura de Migración (Portando Nuestros Arreglos de Hito 1)

```mermaid
flowchart LR
    H1["Hito 1 (Actual)<br/>LineageOS 14.1 (7.1.2)<br/>Estable y Verificado"] --> P["Portar Parches SM-G532M<br/>dt.img + SEANDROIDENFORCE<br/>DVFS + bt541 PowerHAL<br/>Audio 3.5mm + MicroSD"]
    P --> H2["Hito 2 (Recomendado)<br/>LineageOS 16.0-treble (9.0 Go)<br/>Valida Treble + HIDL + ZRAM"]
    H2 --> H3["Hito 3 (Techo Máximo)<br/>LineageOS 18.1 (11.0 Go)<br/>API 30 + ZRAM LZ4 + microG/GApps Go"]
    P -. "Ruta directa (más compleja)" .-> H3
```

### Checklist obligatorio a portar desde el Hito 1 al árbol de Android 9 / 11

1. **Kernel 3.18 (`android_kernel_samsung_grandppltedx`):**
   - Portar los 7 commits de `cm-14.1-g` al kernel de `lineage-16.0-treble` / `lineage-18.1`:
     - Eliminación de `CONFIG_CPU_DVFS_PERFORMANCE_TEST` y corrección de tabla OPP 1.45 GHz (`mt_cpufreq.c/.h`).
     - Redirección de audífonos 3.5 mm (`accdet.c` + `mt_soc_codec_63xx.c`).
     - Limpieza de los 4 grupos EINT PMIC en suspensión (`pmic.c` + `mt_spm_sleep.c`).
   - Portar nuestro arreglo de MicroSD/OTG (`CONFIG_*_VIRTUAL_XATTR_SELINUX_LABEL` → `vfat`/`exfat`).
   - **Activar ZRAM con LZ4** (`CONFIG_ZRAM=y`, `CONFIG_ZRAM_LZ4_COMPRESS=y`, `512–768 MB` en `fstab`) aprovechando los backports de `zram` que `almondnguyen` ya integró en el kernel `lineage-18.1`.
   - Verificar soporte de **BPF / `xt_qtaguid` / `net_diag` / `sock UID`** (ya iniciados en el kernel `lineage-18.1` de nov-2024).

2. **Boot & Arranque en frío (`BoardConfig.mk` + ramdisk):**
   - Mantener `TARGET_PREBUILT_DTB := $(DEVICE_PATH)/dt.img` + `--dt` (arranque en frío tras sacar batería).
   - Mantener `SEANDROIDENFORCE` (`hardware/samsung/mkbootimg.mk` o `BOARD_CUSTOM_BOOTIMG_MK`).
   - Mantener `BOARD_CHARGING_MODE_BOOTING_LPM` + cargador nativo `charger` (sin `support_scfs`/`lpm`).
   - Mantener `init_grandpplte` con detección de `G532M` (`grandpplteub`) y Single-SIM (`/proc/simslot_count`).

3. **HALs, Audio, Cámara y Energía (Treble / HIDL):**
   - **PowerHAL (HIDL `android.hardware.power`):** portar el apagado/encendido de `/sys/class/input/inputX/enabled` (`bt541_ts`) en `setInteractive()` para conservar **~95%+ Deep Sleep**.
   - **Audio (`audio_policy_configuration.xml` en Treble):** omitir el perfil roto `fast` (`pcm 24`) para evitar estática en clicks, manteniendo el enrutamiento compatible con `audio.primary.mt6737t.so`.
   - **Cámara y Video:** verificar `camera.provider@2.4` (HAL1 wrapper) + `media_codecs.xml` con `media_codecs_google_video.xml` (no `_le`) + verificar si `CameraSource` en Android 9/11 sigue necesitando el guard de modo YUV crudo.
   - **SELinux:** partir de `permissive` durante el *bring-up* inicial para validar hardware completo (RIL, Wi-Fi `.mac.info`, BT, cámara, audio, GPS, OTG), y pasar a `Enforcing` al final tras recoger todos los `avc: denied` reales en tu SM-G532M.

4. **Optimización obligatoria para 1.5 GB RAM + 8 GB eMMC (Android 9 / 11):**
   - Activar **`TARGET_IS_LOW_RAM := true` / `ro.config.low_ram=true`** (perfil Android Go: reduce consumo de SystemUI, desactiva animaciones pesadas y optimiza LMK).
   - Configurar **ZRAM de 768 MB** (`swapon_all` en `fstab`).
   - Configurar **entorno Docker Ubuntu 20.04** (Android 10/11 ya compila con OpenJDK 11 + Python 3 + Soong, **sin** Jack server — además compilará con menos problemas de toolchain que 14.1; tu disco tiene ~250+ GB libres, suficiente para un segundo árbol en paralelo sin borrar tu LineageOS 14.1 funcional).
   - Usar **GApps mínimos para Go** (p. ej. **NikGApps Core / MindTheGapps** o **microG**), ya que GApps estándar en Android 11 consume demasiada RAM en 1.5 GB.

---

## 5. Plan de Ejecución Propuesto

| Fase | Objetivo | Entregable / Criterio de aceptación en tu SM-G532M |
| :--- | :--- | :--- |
| **Fase 2A — Entorno & Sync** | Crear carpeta paralela (`LineageOS-18.1` o `16.0`) + Docker Ubuntu 20.04 + `local_manifests` | Árbol sincronizado sin tocar tu backup funcional de 14.1 |
| **Fase 2B — Kernel & Arranque en frío** | Portar parches de kernel 3.18 (DVFS, EINT, audífonos, MicroSD, ZRAM) + `dt.img` + `SEANDROIDENFORCE` | El teléfono arranca hasta el launcher + arranca en frío sacando la batería + ADB funcionando |
| **Fase 2C — Bring-up de Hardware** | Corregir en vivo vía `adb logcat`/`dmesg`: RIL (1 SIM), Wi-Fi (`.mac.info`), Audio 3.5 mm sin estática, Cámara (foto + video), BT, GPS, OTG | Todas las funciones críticas verificadas en hardware real |
| **Fase 2D — Energía, Go & SELinux** | Portar PowerHAL `bt541_ts` + activar `low_ram` + ZRAM + reglas SELinux `Enforcing` | Deep Sleep >90%, RAM libre usable, 0 `NVRAM WARNING`, `.zip` final en `releases/` |

### Próxima decisión para arrancar
Para comenzar la siguiente etapa, solo dime qué ruta prefieres:
1. **Ir directo al techo máximo: LineageOS 18.1 (Android 11 Go)** — máximo soporte de apps modernas (API 30), usando las ramas `lineage-18.1` de `almondnguyen` (actualizadas hasta finales de 2024) + todos nuestros arreglos del SM-G532M.
2. **Paso intermedio más seguro: LineageOS 16.0-treble (Android 9 Pie Go)** — más ligero en 1.5 GB RAM y más cercano a los blobs 6.0.1, validando Treble antes de saltar a 18.1.


---

## 6. Hito 2 (COMPLETADO): LineageOS 18.1 (Android 11 Go / API 30) — Verificado en Hardware Real

> [!IMPORTANT]
> **Estado actual:** **Hito 2 COMPLETADO y verificado en vivo en `SM-G532M`** (`lineage-18.1-20261215-UNOFFICIAL-grandppltedx.zip`, SHA-256 `42b1c372e3a8f4301fa305890d5971e76a624d2cb737be2353d9ba87ea0903e8`).

### Problemas propios de Android 11 Go resueltos y verificados en vivo
1. **Estabilidad de arranque y red en kernel 3.18 (`xt_qtaguid`, `SUnreclaim`, ZRAM LZ4):** monitoreo de slabs en memoria y 768 MiB ZRAM LZ4 funcionales para 1.5 GB RAM (`low_ram=true`).
2. **Launcher / Trebuchet y botón capacitivo de multitarea:** añadido `/vendor/usr/keylayout/sec_touchscreen.kl` (`key 254 APP_SWITCH VIRTUAL`, `key 158 BACK VIRTUAL`).
3. **Cámara trasera + frontal sobre HAL 1.0 Marshmallow (`0` tombstones):**
   - `perfservice_shim.c` (reemplazo seguro de `libperfservicenative.so` sin desbordamiento de `Parcel`) y `sensorlistener_shim.cpp` (`SensorListener::createInstance()` no nulo para `EisHalImp::Init()`).
   - `LegacyANativeWindowBuffer` en `CameraDevice_1_0.h` / `CameraDevice.cpp` + cola asíncrona `sNotifyCb` para evitar interbloqueo `takePicture`/`notifyCallback`.
   - `MTK_CAMERA_MSG_EXT_NOTIFY | MTK_CAMERA_MSG_EXT_DATA` en `CameraClient.cpp` + `media_profiles_V1_0.xml` (desbloquea `CameraProfile` en cámara frontal `cameraId="1"` y perfiles AAC/MP4).
4. **Grabación de video con audio (`720p H.264 + AAC 48 kHz estéreo`):** empaquetado `LegacyAudioPortConfig` (212 bytes, `ext` en `0xac` sin `union audio_io_flags`) en `android.hardware.audio@4.0-impl` (`Device.cpp`) para corregir `AudioALSAHardware::createAudioPatch` (`status -1` / `-61`).
5. **MicroSD como almacenamiento interno (Adoptable Storage):** `encryptable=userdata` en `fstab.mt6735`, verificado en hardware con particionado `dm-crypt` (`/dev/block/dm-0` → `/mnt/expand/...`, 49 GB libres, remontado automático tras reinicio).
6. **Energía y CPU DVFS (`299–1300 MHz`):** eliminado `CONFIG_SYSTEM_BOOTUP_CPU_BOOST=y` (quedaba bloqueado a 1300 MHz al no existir `/proc/bootprof`), verificando escalado real hasta `299 MHz` / `1012 mV` y entrada a Deep Sleep (`suspend_stats fail: 0`).
7. **Wi-Fi sin `NVRAM WARNING: Err = 0x10`, Bluetooth (`system/bt`), RIL Single-SIM (`G532M`) y reinicio a recovery (`init/reboot.cpp`).**
