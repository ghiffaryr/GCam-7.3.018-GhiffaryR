# WIP: Ultrawide (0.6x) Video Noise - moto g57

Status: not fixed. Recording works, but ultrawide (0.6x) video is noticeably noisy compared with the stock Moto camera.
This is a Moto/ArcSoft engine feature, not a simple app bug.

Base: v1 release, commit 19e641b. Package: `com.google.android.GoogleCamera.GhiffaryR`.
Repository: https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR

## Goal

Clean ultrawide (0.6x) video comparable to the stock Moto camera.

## Current state

- GCam records valid ultrawide video (up to 2K, upscaled) but with more noise than stock.
- The `main` build sets no `NOISE_REDUCTION_MODE` request key by default (GCam 7.3 does not set one).
- App-side experiment: set `CaptureRequest.NOISE_REDUCTION_MODE = HIGH_QUALITY (2)` in the video request (`caa.a(Bbym, previewSurface, recordSurface)`, next to video stabilization and OIS). Recordings stayed valid; the HAL supports NR modes `[0,1,2,3,4]`. The effect is limited because Moto's real denoise is the proprietary MCF/MFNR engine.
- Not included in `main` because it did not meaningfully match stock and the final build was kept close to the original.

## Root cause

- `/vendor/etc/camera/mot_engine_config.bin` (protobuf) configures Moto's MCF/MFNR per sensor and per app.
- Sensors in the config: `imx882`, `sc820cs`, `gc08a8`, `ov08f`. The ultrawide is `ov08f`.
- The third-party app MFNR list (`thirdAppMfnr`) is a whitelist. For the ultrawide it includes e.g. `com.whatsapp`, not GCam. Moto's own app gets `normalMfnr` / `hdrMfnr`. Third-party apps whose package is not in the whitelist get no MCF/MFNR.
- This is the same gating family as the slow-motion vendor behavior and cannot be enabled by a normal app through the Camera2 API.

## App-side options (non-root)

1. Set `NOISE_REDUCTION_MODE = HIGH_QUALITY (2)` on the video request. The exact key name is `CaptureRequest.NOISE_REDUCTION_MODE`; using `CONTROL_NOISE_REDUCTION_MODE` throws `NoSuchFieldError` and yields 0-byte files.
2. Try other supported NR modes (0..4) via the same key.
3. Do software denoise or NR in the app pipeline (large, not in this port).

Limitations: these cannot reproduce Moto's multi-frame MCF/MFNR.

## Root options (recommended for a real fix)

Goal: let the Moto engine treat our package like a whitelisted third-party app, or enable Moto MFNR for `ov08f`.

1. Back up `/vendor/etc/camera/mot_engine_config.bin`.
2. Decode the protobuf (it is a Motorola camera engine config). Locate the per-app MFNR section (`thirdAppMfnr` package name lists) and the `ov08f` sensor entry.
3. Add `com.google.android.GoogleCamera.GhiffaryR` to the third-party MFNR whitelist for the ultrawide, or enable `normalMfnr` / `hdrMfnr` for `ov08f` with care.
4. Remount `/vendor` read-write, replace the file, reboot. Prefer a Magisk module that overlays the file (safer, easy rollback).
5. Compare ultrawide video before and after.

Cautions:

- Editing vendor blobs can break the camera or boot. Keep a backup and a Magisk rollback.
- Verify the protobuf structure with a decoder before re-encoding. Do not guess field numbers.
- Confirm the package name exactly: `com.google.android.GoogleCamera.GhiffaryR`.

## Attempts that did not work

- Setting vendor keys `HDRVideoMode`, `EnableSHDR`, `enableMCTF` on the request: recording broke (0-byte files) or the keys were ignored.
- Standard NR modes alone: no match to stock because the Moto engine is still bypassed for our package.

## Key files and anchors

- Vendor: `/vendor/etc/camera/mot_engine_config.bin`, `/vendor/etc/camera/arcsoft_calibration_u_dc.bin`, `vidhance.lic`.
- App: `caa.a(Bbym, Surface, Surface)` (video request tag set), `FixBSG`, `cco`, `g57diag`.
- Vendor request keys seen: `com.lenovo.moto.clientapp.is_motcamera2`, `current_mode`, `night_request`, `process_in_app`.
- HAL NR modes: `[0,1,2,3,4]`.

## Build and test

- Build (this is a decoded apktool project):
  ```
  apktool b . -o raw.apk
  zipalign -p -f 4 raw.apk aligned.apk
  apksigner sign --ks <your.keystore> --out signed.apk aligned.apk
  adb install -r -d signed.apk
  ```
  Note: sign with your own key. The package is `com.google.android.GoogleCamera.GhiffaryR`; uninstall any differently signed copy first.
- Test: switch to 0.6x, record about 10 s, compare noise against the stock Moto camera in the same scene and lighting, inspect with `ffprobe` and a visual crop.

## Help wanted

- Rooted device to modify `mot_engine_config.bin` via a Magisk overlay and validate.
- Capture Moto camera5 request keys (`is_motcamera2`, `current_mode`, `process_in_app`) during ultrawide video to see if they alone unlock MFNR.
