# WIP: Slow Motion (High Frame Rate) - moto g57

Status: not shipped. Slow Motion is removed from the More modes list in `main`.
This branch documents the investigation and the remaining work so others (ideally with a rooted device or a GCam source build) can finish it.

Base: v1 release, commit 19e641b. Package: `com.google.android.GoogleCamera.GhiffaryR`.
Repository: https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR

## Goal

Enable real slow motion on the moto g57 in this GCam 7.3.018 port:

- Record at 120 fps on the main back camera, encode or play back at 30 fps (4x slow), 1280x720 (the device HFR ceiling).
- Optional 2x (60 fps) if the HAL and session support it.

## Current state (what was achieved)

- Best result so far: the Slow Motion UI shows a LIVE preview and records a valid H.264 1280x720 file.
  BUT the content is normal speed: `SENSOR_FRAME_DURATION = 33333333 ns` and `CONTROL_AE_TARGET_FPS_RANGE = [30,30]`, so it is effectively 1x (30 fps), not 120 fps.
- Fastest working path: route the slow-motion session through `CameraDevice.createCaptureSessionByOutputConfigurations(...)` instead of the QTI `createCustomCaptureSession(...)`. This lets GCam's deferred preview surface finalize, so preview is live and files are valid.
- All attempts to get true 120 fps (constrained high-speed session) failed: black preview, frozen frame, `onConfigureFailed`, and sometimes `Camera 0 fatal error (4)`.
- `main` therefore removes the Slow Motion tile in `jjo.a()` so the feature is absent rather than broken.

## Root cause

GCam 7.3's slow-motion pipeline (`mfs` / `mhg` / `mhf` -> `mjb.c` custom session, type `0xf008` or `0x40000`) uses a DEFERRED viewfinder `OutputConfiguration`. On this device, constrained high-speed (HFR) capture requires NON-deferred, real Surfaces.

- Framework logs (no root needed):
  - `CAM_SurfaceMap: Surface(...) is valid but deferred streams are not yet available`
  - `CAM_SimpleReqProcessor: Failed to add Stream-5 ... surface is not yet available`
  - `CAM_CaptureSessionState: ... Deferred config is not part of this session`
- Passing a deferred config to `SessionConfiguration(SESSION_HIGH_SPEED, ...)` throws `NullPointerException: SurfaceUtils.getSurfaceFormat(null)` because HS requires real surfaces.
- The clean GCam path exists (`mfo` -> `mfn`: wait for surfaces, wrap in non-deferred OutputConfigurations, call `createConstrainedHighSpeedCaptureSession`), but the slow-motion code uses `mfs` / `mhg`, not that path.

## What Moto Camera5 does (reference)

Decoded `/product/priv-app/MotCamera5/MotCamera5.apk`:

- Flattens `OutputConfiguration.getSurfaces()` to REAL surfaces.
- For HFR: `createConstrainedHighSpeedCaptureSession(getSurfaces())`, or `SessionConfiguration(type=SESSION_HIGH_SPEED(1), mOutputConfigurations, executor, cb)` plus `setSessionParameters(request)`.
- Sets vendor request keys `com.lenovo.moto.clientapp.is_motcamera2` (Byte=1) and `com.lenovo.moto.clientapp.current_mode` (Integer=3 for slow motion).
- Working reference session (from dumpsys): 2 streams 1280x720, 120 fps, AE target fps range `[120,120]` (120, not 240).

## Attempts (summary)

- Forced slow-mo agent, gated 2K, forced 720p: HAL fatal.
- Vendor tags `is_motcamera2=1`, `current_mode=3` set OK on the builder: still black.
- Constrained-HS reroute with 1 surface at session create (recorder surface missing): transient bright frame only.
- Session type `0x40000`: stale or frozen frame, black.
- Deferred-finalize logs pinpointed the ordering bug.
- Routing the session through `createCaptureSessionByOutputConfigurations` gave the best result: live preview plus 720p recording, but 30 fps.
- An `mfn`-style resolved-surface HS attempt inside the obfuscated `mhg` hit `VerifyError`, `IllegalAccessError`, and a register/verifier anomaly (base list read as null); not reliable under apktool re-assembly.

## Remaining work (to finish)

Preferred: rewire the slow-motion session to the constrained-HS, non-deferred-surface path.

1. Provide non-deferred, real Surfaces for both preview and recorder before creating the HS session. Ensure the recorder (MediaCodec input) surface exists at session creation (GCam currently creates the session before the recorder surface exists).
2. Use `createConstrainedHighSpeedCaptureSession(List<Surface>)` (or `SessionConfiguration(SESSION_HIGH_SPEED, outputs)`) with the real surfaces.
3. Set `CONTROL_AE_TARGET_FPS_RANGE = [120,120]` and the matching `SENSOR_FRAME_DURATION`; make sure the capture request uses the HS (batch) builder.
4. Encoder: pick a Codec2 AVC encoder that accepts the OPAQUE (0x22) HFR surface, or feed a compatible format. Earlier `QC2V4l2Codec` rejected OPAQUE (`OPAQUE is not a supported pixel format`, `OMX service is not available`). A MediaCodec plus MediaMuxer recorder that consumes the surface correctly may be required.
5. Validate output fps (`SENSOR_FRAME_DURATION` about 8.33 ms) and the resulting file duration or slow factor.

Alternative: use a GCam base or version whose slow-motion pipeline already uses the constrained-HS path (`mfn`), then port the g57 device tweaks.

## Key code anchors (v1 base, obfuscated)

- Enums: `Ljys;->f` = SLOW_MOTION, `Ljys;->c` = VIDEO, `Ljys;->n` = TIME_LAPSE; `Ljpm;->f` = FPS_120_HFR_4X, `Ljpm;->e` = FPS_60_HFR_2X, `Ljpm;->c` = FPS_30; `Lfvh`.
- Stream creation and sizes: `mhv.<init>` (w/h/fmt), `cco.a`, `lqc.b` (Llpp profile), `lpp`, `lqm`.
- Session: `mjb.c` (createCustomCaptureSession), `mjb.b` (constrained-HS), `mfs`, `mhg.a`, `mhf`, `mox`, `mge`, `mfn` / `mfo` (clean HS path), `mgf`.
- FPS request: `iqv.D` (default `Llpm.c`), `irx.a`.
- App state: `FixBSG.sMode`.
- Tile registration: `jjo.a()` (Slow Motion tile removed in `main`).

## Build and test

- Build (this is a decoded apktool project):
  ```
  apktool b . -o raw.apk
  zipalign -p -f 4 raw.apk aligned.apk
  apksigner sign --ks <your.keystore> --out signed.apk aligned.apk
  adb install -r -d signed.apk
  ```
  Note: sign with your own key. The package is `com.google.android.GoogleCamera.GhiffaryR`; uninstall any differently signed copy first.
- Test: launch GCam -> More -> Slow Motion; check preview luma (frame diff > 0); record about 10 s; verify with `ffprobe` and check `SENSOR_FRAME_DURATION` in logcat.
- Useful non-root logs: `adb logcat | grep -E "CAM_|G57|SENSOR_FRAME_DURATION|FPS_RANGE"`.

## Help wanted

- Rooted device with vendor camera verbose logs (`CamX`, `chi`, `configureStreams`, HFR batch) to compare GCam against Moto.
- Or a GCam 7.3 source build to change the slow-motion session lifecycle safely.
