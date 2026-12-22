[한국어](README.md) · **English**

# AA-Custom — Android Auto (NBT-AAD), MINI custom

Makes the releases behind the MINI Custom App Installer's **Android Auto tab → 'MINI custom'** (split out of the installer repo on 2026-12-16).
It repacks the official Sq00ky/Supra-iDrive6-Android-Auto (NBT-AAD) releases **without rebuilding** into the app's AA payload format and puts the iDrive menu into Korean.

| Path | Contents |
|---|---|
| `.github/workflows/repack-aa-release.yml` | Repack and release (manual run: our version + official tag, empty = latest stable) → tag `aa-<version>`, name 'MINI Android Auto <version>' (official tag in the notes), `mini-aa-payload-<tag>.zip`. An existing version is refused (published releases are never changed) |
| `.github/workflows/import-releases.yml` | Moved the old `aa-v*` releases from the installer repo (used once) |

The Korean menu scripts (`patch/ko_aa_texts.py`, `patch/menu_location.py`) live in **Carplay_Hud_Custom**'s patch chain and are fetched at build time.

NBT-AAD is PolyForm Noncommercial 1.0.0 (personal and hobby use, not for sale).
Required Notice: Copyright (c) 2026 nanaisu - NBT-AAD (https://github.com/Sq00ky/Supra-iDrive6-Android-Auto)

## Updating from USB (AA HUD advanced settings → "Android Auto USB update")

A car with AA HUD advanced settings (AA HUD Wide View or AA HUD) can update Android Auto (MINI custom) from a USB stick, with no computer or phone app.

1. Unpack the release's `mini-aa-payload-<version>.zip` at the top of the stick (an `androidauto/` folder should be visible).
2. With the phone connected in Android Auto (the install runs inside Android Auto), plug in the stick and press ConnectedDrive → AA HUD advanced settings → **Android Auto USB update**.
3. When the tick shows briefly, it is done. The new version is used after the head unit restarts. The steps are logged on the stick as `mini_aa_update_<time>.log`.

It installs the same way as the app (Connected menu position, cluster and HUD settings off). If it fails, the previous version stays. Script: `tools/aa-usb.sh`.
