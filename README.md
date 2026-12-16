# LineageOS para Samsung Galaxy Grand Prime+ / J2 Prime (`SM-G532M` / `grandpplteub`)

Repositorio completo y reproducible con nuestros dos puertos compilados y verificados en hardware real (**SM-G532M / MT6737T**):

1. **[lineage-14.1/](lineage-14.1/README.md) — LineageOS 14.1 (Android 7.1.2 Nougat):** línea base ultraestable y ligera.
2. **[lineage-18.1/](lineage-18.1/README.md) — LineageOS 18.1 (Android 11 Go / API 30):** techo máximo viable sobre Kernel 3.18 + blobs Marshmallow, con soporte completo de apps modernas, cámara trasera/frontal, video 720p con audio, microSD como almacenamiento interno (`dm-crypt`), DVFS y Deep Sleep.

> Consulta [HITO_TECNICO.md](HITO_TECNICO.md) para el análisis técnico completo, causas raíz y registro de ingeniería de ambos hitos.

---

## Resumen Comparativo de Builds Verificadas (`SM-G532M`)

| Versión | Estado | Archivo Release (SHA-256) | Highlights |
| :--- | :---: | :--- | :--- |
| **LineageOS 14.1 (Android 7.1.2)** | Completada y verificada | [`lineage-14.1-20261211-SM-G532M-FINAL.zip.sha256`](lineage-14.1/releases/lineage-14.1-20261211-SM-G532M-FINAL.zip.sha256) (`967a3c6f...`) | Carga LPM tras 0%, PowerHAL `bt541_ts` (95.9% Deep Sleep), audio 3.5 mm sin estática, video H.264 8 Mbps, Wi-Fi sin `NVRAM WARNING`, MicroSD/OTG Enforcing |
| **LineageOS 18.1 (Android 11 Go)** | Completada y verificada | [`lineage-18.1-20261215-UNOFFICIAL-grandppltedx.zip.sha256`](lineage-18.1/releases/lineage-18.1-20261215-UNOFFICIAL-grandppltedx.zip.sha256) (`d0a8540c...`) | Android 11 Go + 768 MiB ZRAM LZ4, **SELinux Enforcing**, **PowerHAL Touch/Launch Boost + tuning E/S/HPS/ART**, **audio media (`deep_buffer` -> `primary output`)**, **decodificación/codificación de video por hardware MTK (`MtkOmxVdecEx`/`MtkOmxVenc` + `libshim_gui` Fence fix)**, **BWC EMI DDR unlock + HWUI dirty regions + VSync phase tuning (`2.17%` jank / `0` missed frames)**, cámara trasera + frontal + video 720p AAC, `APP_SWITCH` multitarea, MicroSD Adoptable (`dm-crypt`), DVFS 299–1300 MHz |

---

## Principales Correcciones de Ingeniería Incluidas

- **Boot & Cold-Boot (`dt.img` + `SEANDROIDENFORCE`):** restauración de Device Tree blob (`--dt`) para arranque en frío tras descarga al 0%, modo cargador `healthd` y firma `SEANDROIDENFORCE`.
- **Cámara & Video en Android 11 sobre HAL 1.0 Marshmallow (`SM-G532M`):**
  - Shims propios `libperfservicenative.so` y `libcam.utils.sensorlistener.so`.
  - Adaptador `LegacyANativeWindowBuffer` con offsets exactos de 32-bit para `libcam.client.so` y cola asíncrona de callbacks MTK (`camera.device@1.0-impl` + `CameraClient`).
  - `media_profiles_V1_0.xml` para habilitar la cámara frontal (`cameraId="1"`) y perfiles AAC/MP4.
  - Empaquetado `LegacyAudioPortConfig` (212 bytes, `ext` en `0xac`) en `android.hardware.audio@4.0-impl` para corregir `AudioALSAHardware::createAudioPatch` en grabación de video.
- **Almacenamiento & Energía:** MicroSD adoptable como memoria interna cifrada (`encryptable=userdata` + `dm-crypt`), corrección de `CONFIG_SYSTEM_BOOTUP_CPU_BOOST` en el kernel para destrabar DVFS (`299–1300 MHz`) y Deep Sleep funcional.
- **Botón de multitarea & Sistema:** keylayout `sec_touchscreen.kl` (`APP_SWITCH` / `BACK`), Wi-Fi sin `NVRAM WARNING`, Bluetooth (`system/bt`), RIL Single-SIM (`G532M`) y fallback de reinicio a recovery.

---

## Reproducir Cualquiera de las Dos ROMs

Cada carpeta (`lineage-14.1/` y `lineage-18.1/`) es autocontenida con su propio `Dockerfile`, `local_manifests/`, parches y scripts (`setup-docker.sh`, `sync.sh`, `patches.sh`, `build.sh`). Consulta el `README.md` dentro de cada subcarpeta.

## Créditos y Licencias

Software libre bajo las licencias originales **Apache-2.0** (AOSP / LineageOS / Device Tree) y **GPLv2** (Kernel Linux):
- **The LineageOS Project**
- **almondnguyen** (árbol base `grandppltedx` y backports del kernel 3.18)
- **Samsung Open Source Release Center**
