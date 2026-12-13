# GCam 7.3.018 - GhiffaryR (moto g57)

A Google Camera 7.3.018 mod (Urnyx05 2.6 base) tuned for the moto g57. The launcher name stays **Camera**. Package: `com.google.android.GoogleCamera.GhiffaryR`.

- Download: see the [Releases](https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR/releases).
- Source: this repository. In the app, use **Info -> Source code**.

## Features

- 2K (2560x1440) and FHD (1080p) video
- 1080p Time Lapse
- Wide 0.6x in Photo and Video (on by default), with switch debounce
- Slow motion removed
- Credits: Urnyx05 and GhiffaryR

## Install

1. Download the APK from [Releases](https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR/releases).
2. Install with adb:

   ```
   adb install -r -d GCam_7.3.018_GhiffaryR_g57_v1.0.apk
   ```

   Or open the APK on the phone and allow install from unknown sources if asked.

If you build from source, sign with your own key. Uninstall any differently signed copy first.

## Build

This repository is a decoded apktool project.

```
apktool b . -o raw.apk
zipalign -p -f 4 raw.apk aligned.apk
apksigner sign --ks <your.keystore> --out signed.apk aligned.apk
adb install -r -d signed.apk
```

## Known limitations

- Ultrawide (0.6x) video is noisy, and ultrawide photos show barrel distortion (fisheye). These are Moto/ArcSoft vendor features that are not exposed to third-party apps without root.
- Switching to 0.6x restarts the app (by design, required to switch lens).
- The aux bar also appears on the front camera.

## Work in progress

These branches carry the investigation and remaining work for pending features. Each has its own README with the current state and what is needed to finish.

- [wip/slow-motion](https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR/tree/wip/slow-motion): real slow motion (HFR 120 fps)
- [wip/wide-video-noise](https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR/tree/wip/wide-video-noise): ultrawide video denoise (Moto MFNR)
- [wip/ultrawide-ldc](https://github.com/ghiffaryr/GCam-7.3.018-GhiffaryR/tree/wip/ultrawide-ldc): ultrawide fisheye correction

## Credits

Based on Google Camera 7.3.018 and the Urnyx05 2.6 mod, with thanks to the GCam developer community (Arnova8G2, BSG, and others). Mod by GhiffaryR.

## Disclaimer

Unofficial mod for personal use. Google Camera is proprietary. Use at your own risk. Not affiliated with Google or Motorola.
