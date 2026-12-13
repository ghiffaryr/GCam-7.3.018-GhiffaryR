# WIP: Ultrawide (0.6x) Lens Distortion (Fisheye) - moto g57

Status: not fixed. The stock Moto camera corrects barrel distortion on the ultrawide; GCam shows fisheye.
Related pending work to the wide video noise branch, same vendor-engine family.

Base: v1 release, commit 19e641b. Package: `com.google.android.GoogleCamera.GhiffaryR`.
Repository: https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR

## Goal

Correct the ultrawide barrel distortion (fisheye) so 0.6x photos and video match the stock Moto camera.

## Current state

- Ultrawide photos and video in GCam show barrel distortion (fisheye).
- The device does NOT expose the standard Camera2 distortion correction:
  - No `android.distortionCorrection.availableModes` and no `android.distortionCorrection.mode`.
  - Only vendor or Moto-ArcSoft data is present: `com.lenovo.moto.sensor.info.arcsoft_distortion_correction` (`0x81050003`, byte[256]) and `android.lens.distortion` coefficients (`0x8000d`), `android.lens.distortionMaximumResolution` (`0x8000e`), plus intrinsic calibration.
- Gating vendor keys: `is_motcamera2`, `process_in_app`, `current_mode`, `night_request`, `zoomMethod`, `arcsoft_dual_calib_blob`.
- The stock Moto app applies ArcSoft lens distortion correction; third-party apps do not get it.

## Options

1. Root or vendor: replicate Moto's request vendor tags and/or enable the ArcSoft distortion correction for our package. Inspect Moto camera5 smali for the exact tag values.
2. Software undistort in the app pipeline using `android.lens.distortion` plus intrinsic calibration (`LensDistortionMapper` style). Large change; GCam 7.3 does not apply it here.
3. Mild crop or zoom on the ultrawide (present 0.6x with a slight digital crop) to hide the worst barrel edges. Not a true fix; it reduces the field of view.

## Key anchors

- Vendor tags above; `android.lens.distortion` values; `android.lens.intrinsicCalibration`.
- Camera characteristics: `adb shell dumpsys media.camera`.

## Help wanted

- Rooted device to capture Moto camera5's LDC vendor-tag values during ultrawide photo and video.
- Or a source build that applies lens distortion correction from calibration.
