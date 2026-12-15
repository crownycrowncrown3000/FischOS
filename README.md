# FischOS Frostfall — v1.1.0

**Windows desktop companion for Fisch · AutoHotkey v2**

FischOS returns with a rebuilt Frostfall command deck: active-state navigation, a live page breadcrumb, an icy session header, clearer module panels, and a more reliable Activity Log.

## What's new in v1.1.0

- Reworked the desktop shell with a deep-ocean sidebar, icy accent rail, active navigation states, live page breadcrumbs, and a clearer safe-mode footer.
- Refined button, panel, input, and status styling while keeping the existing FischOS modules and workflows intact.
- Fixed the Activity Log crash: `Gui.ListBox` does not expose `GetCount()`. FischOS now tracks the ListBox row count with its 250-entry log buffer and removes rows by tracked count.
- Clear Log now deletes the tracked rows safely, then records the clear event.
- Audited the GUI's count calls: `GetCount()` remains in the mutation `ListView`, where that method is supported.

## Earlier improvements retained from v1.0.3

- Fixes the P hotkey so it toggles Hunt Watch when that page is active and stops an active Hunt Watch instead of unexpectedly opening the fishing launcher.
- Prevents stale calibration points and out-of-screen duplicate-slot calculations from being used after a display or resolution change, including on multi-monitor setups.
- Makes duplicate swapping opt-in by default so appraisal does not unexpectedly require F7 slot calibration.
- Adds a Change V11 files control so saved macro/interpreter paths can be reset without manually editing FischOS.ini.
- Improves OCR helper error reporting and cleanup; the UI now accurately explains that OCR can still misread text.

- Adds Hunt Watch: configurable screen-region OCR keyword alerts with local sound and desktop notifications. It sends no game inputs.
- F11/F12 calibrate the Hunt Watch text region; F9/F10 remain dedicated to appraisal OCR.

- Start Fishing launches the official V11 .ahk file as a separate AutoHotkey v1 process.
- First launch prompts for the V11 script and AutoHotkey v1 executable, then saves both paths in FischOS.ini.
- The V11 source is not modified or bundled. Its original P (start/stop), O (reload), and M (exit) hotkeys remain with V11.
- FischOS disables its conflicting P/O/M shortcuts while V11 runs and restores them when V11 exits.
- Adds Stop V11 and Stop All controls. F8 is an emergency stop for all FischOS modules and the launched V11 process.
- Fishing startup preference toggles are stored locally for reference only; this build does not apply them to Roblox or modify V11.
- Keeps the Frostfall snow overlay, appraisal tools, OCR calibration and duplicate manager.

## Requirements

- Windows 10/11
- AutoHotkey v2 for FischOS
- AutoHotkey v1.1 for the original V11 macro
- Roblox Player with Fisch open
- Windows PowerShell 5.1 and Windows OCR language support for appraisal OCR

## Setup

1. Extract the ZIP with both `FischOS.ahk` and `FischOS_OCR.ps1` in the same folder.
2. Install AutoHotkey v2 and run FischOS.ahk.
3. Obtain Fisch Macro V11.ahk from Asphalt Cake's official Discord, in Old Fisch Macros.
4. Install AutoHotkey v1.1 separately.
5. Open Fisch, click Start Fishing, and select the official V11 script and the AutoHotkey v1 executable when prompted.
6. Use V11's original P, O, and M controls. Use Stop V11 in FischOS to stop its process.

## Credits

Fishing engine: Asphalt Cake — Fisch Macro V11. The original source is intentionally not included in this repository because redistribution permission has not been established. FischOS launches a local copy supplied by the user and does not modify it.

- Original distribution: Asphalt Cake Discord → Old Fisch Macros
- Creator YouTube: https://www.youtube.com/@AsphaltCake
- Creator GitHub profile: https://github.com/AsphaltCake

FischOS is an independent companion and is not affiliated with Asphalt Cake or Roblox. No IRUS or DeltaScriptBlox components are used.

## Appraisal and safety

The appraisal assistant uses calibrated screen coordinates and Windows OCR. It stops when OCR fails or the fish-name check does not match, but OCR can still misread text; it cannot guarantee mutation recognition. Test with inexpensive fish first and supervise every run. Appraise Anywhere requires ownership of the gamepass and its UI visible. Duplicate swapping relies on manually configured inventory layout and same-species fish. It stops if the calculated next slot is outside the current screen or the details panel cannot be verified. Check Roblox and game rules before using automation.

## Download

[Download the latest FischOS ZIP from GitHub](https://github.com/crownycrowncrown3000/FischOS/archive/refs/heads/main.zip) or visit the [Frostfall website](https://fischos.vercel.app/).

The ZIP contains FischOS only. Obtain Asphalt Cake's original V11 script separately from the creator's official Discord (Old Fisch Macros); it is intentionally not bundled.
