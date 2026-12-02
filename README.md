# Tefa-custom-driver

Custom Mesa Turnip (Freedreno Vulkan) driver builds for Adreno 722 (Snapdragon 7 Gen 4, vivo V60 / OriginOS), packaged for Eden Emulator and FauxVkTest. The driver shows as "Tefa2009M driver".

Repository: https://github.com/Tefa2009M/Tefa-custom-driver

## Build

1. Open https://github.com/Tefa2009M/Tefa-custom-driver/actions
2. Select **Build Turnip (Adreno 722 / aarch64-android)** and tap **Run workflow**.
3. Leave `mesa_ref` at its default (Mesa commit `34c83ff13b3b1d914280c8902d170b60f1e3b161`) and `api_level` at `34`.
4. Two artifacts are produced. Download each and unzip it once; the inner zip is the driver:
   - `Tefa2009M-driver-<sha>` contains `Tefa2009M-driver.zip` (base build).
   - `Tefa2009M-driver-SYSMEM-<sha>` contains `Tefa2009M-driver-SYSMEM.zip` (base build plus a sysmem-first autotune default, for A/B testing).

## Install and test

1. FauxVkTest: Drivers > Add a driver from a ZIP file, select the inner zip, then Run > Check the driver (validate) and the speed test.
2. Eden: import the same zip in Eden's GPU driver setting. Importing in one app does not add it to the other.

## Patches

`patches/*.patch` apply to every variant, in filename order, with `git apply --check` first. Files in `patches/variants/<name>/` apply only to that variant. A patch that does not apply fails the build.

- `01-kgsl-lost-diagnostics.patch`: logs the errno and submit size when a KGSL submit fails, and the GPU reset status on a GPU fault.
- `02-gralloc-layout-diagnostics.patch`: logs the layout gralloc reports for each swapchain buffer.
- `03-vk-device-lost-diagnostics.patch`: logs the reason and source line whenever Mesa marks the device or a queue lost.
- `04-u_gralloc-always-use-ubwc-detection.patch`: reads the UBWC flag from newer Qualcomm gralloc buffers (fixes corrupted swapchain output). Author: whitebelyash.
- `variants/sysmem/01-tu-autotune-prefer-sysmem.patch`: sysmem-first autotune default. Same change as patch 36 of sherft2607/turnip-adreno722-duo.

After a crash, take a Full bug report and look for lines containing `device-lost-diag`, `queue-lost-diag`, `tu/kgsl` and `gralloc-diag`.

## Releases

```
git tag v1
git push origin v1
```

A tag push attaches both zips to https://github.com/Tefa2009M/Tefa-custom-driver/releases
