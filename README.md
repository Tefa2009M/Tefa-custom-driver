# Tefa-custom-driver

Custom Mesa Turnip (Freedreno Vulkan) driver builds for Adreno 722 (Snapdragon 7 Gen 4, vivo V60 / OriginOS), packaged as an AdrenoTools-style zip for Eden Emulator and FauxVkTest.

Repository: https://github.com/Tefa2009M/Tefa-custom-driver

## Build

1. Open https://github.com/Tefa2009M/Tefa-custom-driver/actions
2. Select **Build Turnip (Adreno 722 / aarch64-android)** and tap **Run workflow**.
3. Leave `mesa_ref` at its default (Mesa commit `34c83ff13b3b1d914280c8902d170b60f1e3b161`) and `api_level` at `34`.
4. Download the `turnip-a722-<sha>` artifact and unzip it once: the inner `turnip-a722-<mesa version>-<sha>.zip` is the driver.

## Install and test

1. FauxVkTest: Drivers > Add a driver from a ZIP file, select the inner zip, then Run > Check the driver (validate).
2. Eden: import the same zip in Eden's GPU driver setting. Importing in one app does not add it to the other.

## Patches

`patches/*.patch` are applied in filename order against the Mesa checkout with `git apply --check` first. A patch that does not apply fails the build.

- `01-kgsl-lost-diagnostics.patch`: logs the errno and submit size when a KGSL submit fails, and the GPU reset status when the GPU faults. It changes no rendering behaviour. After a device loss, take a Full bug report and look for lines containing `tu/kgsl`.

## Releases

```
git tag v1
git push origin v1
```

A tag push attaches the zip to https://github.com/Tefa2009M/Tefa-custom-driver/releases
