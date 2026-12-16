# LineageOS 18.1 (Android 11 Go) para Samsung Galaxy Grand Prime+ / J2 Prime (`SM-G532M`)

Entorno reproducible de compilación, portabilidad y correcciones de hardware para ejecutar **LineageOS 18.1 (Android 11 Go / API 30)** en el **Samsung Galaxy Grand Prime+ / J2 Prime (`SM-G532M`, codename `grandpplteub`, SoC MediaTek MT6737T)**, construido sobre la base técnica verificada en nuestro port previo de LineageOS 14.1.

## Especificaciones del Hardware Objetivo

| Componente | Especificación |
| :--- | :--- |
| **Modelo objetivo** | Samsung Galaxy Grand Prime+ / J2 Prime (`SM-G532M` / `grandpplteub`) |
| **SoC** | MediaTek MT6737T (4× Cortex-A53 @ 1.30 GHz, ARMv7-A 32-bit) |
| **GPU** | ARM Mali-T720 MP2 |
| **RAM** | 1.5 GB (optimizado con **Android 11 Go (`low_ram`)** + **768 MiB ZRAM LZ4**) |
| **Almacenamiento** | 8 GB eMMC + **MicroSD como almacenamiento interno (`dm-crypt`, Adoptable Storage)** |
| **Kernel** | Linux 3.18.22+ (DVFS 299–1300 MHz, ZRAM LZ4, Netd/eBPF-compat, energía y audio) |
| **Pantalla** | 5.0" qHD (540×960, hdpi) |

## Build Final Verificada

- **Archivo flasheable (TWRP):** `releases/lineage-18.1-20261215-UNOFFICIAL-grandppltedx.zip` (548 MB / 574,882,861 bytes)
- **SHA-256:** `d0a8540c023525863a295a506254345edbe43a26be587abb49914e2b96a69cd0`
- **Estado SELinux:** `Enforcing` nativo al arranque (verificado en dispositivo real y en LineageOS Trust)

## Estructura del Proyecto

```text
lineage-18.1/
├── docker/
│   └── Dockerfile                  # Entorno reproducible Ubuntu 20.04 LTS + OpenJDK 11 + git-lfs + repo
├── local_manifests/
│   └── grandppltedx.xml            # Manifiesto local (device, kernel, vendor, hardware/samsung)
├── patches/                        # 12 conjuntos de parches reproducibles + dt.img para SM-G532M
├── releases/                       # Artefactos finales (.zip excluido de Git) y checksum .sha256
└── scripts/
    ├── setup-docker.sh             # Construye la imagen Docker de compilación
    ├── shell.sh                    # Abre una terminal interactiva dentro del contenedor
    ├── sync.sh                     # Sincroniza LineageOS 18.1 (--depth=1) y pulls LFS
    ├── patches.sh                  # Aplica/revierte todos los parches de forma idempotente
    └── build.sh                    # Compila objetivos (bootimage, módulos, bacon) con ccache
```

## Correcciones Verificadas en Hardware Real (`SM-G532M`)

1. **Identificación `SM-G532M` (`grandpplteub`) + Single-SIM**: assert OTA actualizado, detección de bootloader `G532M` y soporte Single/Dual-SIM vía `/proc/simslot_count`.
2. **Arranque en frío tras descarga al 0% o retiro de batería**: inclusión de `dt.img` (`--dt`) en `boot.img` y modo cargador nativo (`healthd` `/charger`).
3. **SELinux Enforcing real & eliminación del aviso rojo `Kernel is not seandroid enforcing`**: corrección en `security/selinux/selinuxfs.c` (eliminación de `new_value = 0` forzado), política completa en `sepolicy/grandpplte_enforcing.te` + `genfs_contexts`/`file_contexts` (`/proc/ged`, `/proc/mtk_cmdq`, `msdc0`/`nvram_device`, `MAINAF`, `sw_sync`, SP-HALs, `IMtkGnss`), trailer `SEANDROIDENFORCE` en `boot.img` y fallback de reinicio a recovery en `init/reboot.cpp`.
4. **Cámara trasera, cámara frontal y grabación de video 720p con audio (`Snap`)**:
   - Shims propios (`libperfservicenative.so`, `libcam.utils.sensorlistener.so`) evitando desbordamientos de `Parcel` y `SensorListener::createInstance()` nulo.
   - Adaptador de buffers `LegacyANativeWindowBuffer`, callbacks asíncronos MTK en `camera.device@1.0-impl` / `CameraClient` y `media_profiles_V1_0.xml` completo (cámara frontal `cameraId="1"` y AAC/H.264).
   - Empaquetado `LegacyAudioPortConfig` (212 bytes, `ext` en `0xac`) en `android.hardware.audio@4.0-impl` para compatibilidad con `audio.primary.mt6737t.so` (`createAudioPatch` en grabación).
5. **MicroSD como almacenamiento interno (Adoptable Storage)**: bandera `encryptable=userdata` en `fstab.mt6735` con cifrado `dm-crypt` funcional (`/mnt/expand/...`).
6. **Energía, CPU DVFS y Deep Sleep**:
   - Desactivación de `CONFIG_SYSTEM_BOOTUP_CPU_BOOST` en el kernel (corrige bloqueo permanente en 1300 MHz y habilita escalado completo `299–1300 MHz` / `1012 mV`).
   - PowerHAL (`mtk/power`) enlazado y entrada al modo de suspensión profunda (`Deep Sleep`).
7. **Botón capacitivo de multitarea (Recents)**: mapa de teclas `/vendor/usr/keylayout/sec_touchscreen.kl` (`key 254 APP_SWITCH VIRTUAL`, `key 158 BACK VIRTUAL`).
8. **Audio media (`primary output` + `deep_buffer`), 3.5 mm y eliminación de estática**: fusión de `AUDIO_OUTPUT_FLAG_DEEP_BUFFER` en `primary output` dentro de `audio_policy_configuration.xml` (corrige silencio en reproducción multimedia de YouTube/apps vía `AudioOut_D`), corrección de `accdet`/`mt_soc_codec_63xx` y enrutamiento limpio.
9. **Wi-Fi MAC real sin `NVRAM WARNING: Err = 0x10`, Bluetooth (`system/bt`), RIL y GPS**: lectura de MAC válida, correcciones HCI/controller BT y shims GPS/RIL.
10. **Optimización de rendimiento y respuesta para 1.5 GB RAM + 8 GB eMMC**:
   - Perfil Android 11 Go (`go_defaults.mk`), **768 MiB ZRAM LZ4** con `page-cluster=0` y `swappiness=100`, LMKD ajustado (`kill_heaviest_task=true`).
   - **PowerHAL (`power.mt6735`) con Touch Boost & App-Launch Boost reales** (`POWER_HINT_INTERACTION` y `POWER_HINT_LAUNCH`), HPS hotplug responsivo (`input_boost_enabled=1`, `rush_boost_enabled=1`) y reset limpio al apagar pantalla para no afectar Deep Sleep.
   - Planificador flash **`row`** (`read_ahead_kb=256`, `nr_requests=64`, `iostats=0`), **Dexpreopt AOT (`speed`)** en apps clave del sistema (`TrebuchetQuickStep`, `Settings`, `SystemUI`, `Snap`, `Dialer`, `Messaging`, `Contacts`, `DeskClock`, `LatinIME`) y kernel sin sobrecarga de depuración (`DEBUG_PREEMPT`/`SCHED_DEBUG`/`ZSMALLOC_STAT`/`DEBUG_INFO` desactivados).
11. **Aceleración por hardware de video, gráficos y bus EMI (verificado en `SM-G532M`)**:
   - **Decodificación y codificación de video por hardware MTK (`OMX.MTK.VIDEO.DECODER.*` y `OMX.MTK.VIDEO.ENCODER.AVC`)**: reactivación de `media_codecs_mediatek_video.xml`, permisos `0666` estables para `/dev/Vcodec`, `/dev/MTK_SMI` y `/dev/mtk_cmdq`, corrección doble en `libshim_gui.so` (`android::base::unique_fd::reset()` en `~Fence` contra abortos `fdsan`, y firma completa en `Fence::wait`), exclusión de `c2.android.av1.decoder` vía `<Variant name="slow-cpu" enabled="true" />` y reducción de logs VDEC (`mtk.omx.vdec.log=0`, `mtk.omx.vdec.perf.log=0`). Grabación Snap 720p H.264/AAC verificada por hardware (`~30 fps`).
   - **Ancho de banda LPDDR3/EMI (BWC) + Mali-T720 GED + `GuiExtService`**: habilitación de escritura `0666` en `/sys/bus/platform/drivers/mem_bw_ctrl/concurrency_scenario` y reglas SELinux Enforcing para `mediacodec` (`sysfs`, `GuiExtService`) y `system_server` (`proc_ged` ioctl), eliminando errores `[BWC E]` en reproducción y potenciando animaciones del sistema.
   - **HWUI Partial Update & SurfaceFlinger VSync Phase Pipelining**: activación de `debug.hwui.render_dirty_regions=true` y `debug.hwui.use_buffer_age=true`, incremento de cachés HWUI (`texture_cache_size=36`, `layer_cache_size=24`, `path_cache_size=8`, `r_buffer_cache_size=4`, `text_small_cache_width=1024`), y pipeline VSync (`vsync_event_phase_offset_ns=2000000`, `vsync_sf_event_phase_offset_ns=6000000`, `debug.sf.latch_unsignaled=1`) reduciendo el jank en UI al **2.17%** con **0 frames perdidos** en SurfaceFlinger/HWC.

## Guía Rápida de Compilación

```bash
# 1. Construir imagen Docker Ubuntu 20.04
./scripts/setup-docker.sh

# 2. Sincronizar fuentes de LineageOS 18.1 (descarga shallow --depth=1)
SYNC_JOBS=8 ./scripts/sync.sh

# 3. Aplicar parches
./scripts/patches.sh apply

# 4. Compilar ROM completa instalable por TWRP
JOBS=4 JAVA_HEAP=4g ./scripts/build.sh bacon
```

## Créditos y Licencias

Software libre bajo las licencias originales de sus componentes (Apache-2.0 para AOSP/LineageOS/Device Tree y GPLv2 para el Kernel Linux):
- **The LineageOS Project** (LineageOS 18.1 y `android_hardware_samsung`)
- **almondnguyen** (árbol base `grandppltedx` y backports del kernel 3.18)
- **Samsung Open Source Release Center** (código fuente base del kernel MT6737T)
