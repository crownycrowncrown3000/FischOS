# FischOS Frostfall — v1.1.0

**Windows desktop companion for Fisch · AutoHotkey v2**

FischOS is a Frostfall-themed desktop companion with a refreshed icy command deck, active-state navigation, a calibrated screen-based appraisal assistant, OCR keyword alerts, settings, duplicate-slot helpers, and a launcher for a user-supplied copy of Asphalt Cake's original V11 macro.

## Current features

- Overview, Fishing, Hunt Watch, Auto Appraise, Fish Manager, Settings, and Activity Log tabs.
- Frostfall desktop snowfall overlay, icy-blue panels, redesigned sidebar, active menu states, and live page breadcrumb.
- Auto Appraise configuration with 41 mutation choices, Keep Shiny, and Keep Sparkling.
- Screen-coordinate calibration and Windows OCR through `FischOS_OCR.ps1`.
- Hunt Watch: local alerts for keywords in a user-selected screen region.
- Manually configured duplicate-slot navigation with screen-bound checks.
- Local settings persistence in `FischOS.ini` and an emergency stop.
- Start Fishing launches a separately supplied V11 script through AutoHotkey v1.1.

## Requirements

- Windows 10/11
- AutoHotkey v2 for FischOS
- AutoHotkey v1.1 for Asphalt Cake's original V11 macro
- Roblox Player desktop app (`RobloxPlayerBeta.exe`)
- Windows PowerShell 5.1 and an installed Windows OCR language pack for OCR features

## Download

Download the current source package from [GitHub ZIP](https://github.com/crownycrowncrown3000/FischOS/archive/refs/heads/main.zip) or visit the [FischOS website](https://fischos.vercel.app/).

## Setup

1. Extract the ZIP. Keep `FischOS.ahk` and `FischOS_OCR.ps1` together in the same folder.
2. Install AutoHotkey v2 and run `FischOS.ahk`.
3. For fishing, obtain Fisch Macro V11 from Asphalt Cake's official Discord (Old Fisch Macros) and install AutoHotkey v1.1 separately.
4. Open Fisch and click **Start Fishing**. Select the V11 script and AutoHotkey v1 executable when prompted. Use **Change V11 files** on the Fishing page to reset those saved paths later.
5. For Auto Appraise, open Fisch and display the fish details panel. Hover the Appraise button and press F5; optionally calibrate the confirmation button with F6.
6. Calibrate the fish-details OCR region with F9 (top-left) and F10 (bottom-right). Enter the exact fish name and choose the mutations and attributes to keep.
7. For duplicate-slot handling, enable the duplicate-swap checkbox, configure the manual inventory counts/grid, and press F7 over the first slot. Duplicate swapping is off by default.
8. For Hunt Watch, use F11/F12 to mark the on-screen announcement/chat region, enter comma-separated keywords, and start the watcher.

## Hotkeys

| Key | Action |
|---|---|
| P | Start/stop the current page's module (or stop an active module) |
| O | Reload FischOS |
| M | Exit FischOS |
| F8 | Emergency stop for active modules and the launched V11 process |
| F5 | Capture Appraise button |
| F6 | Capture confirmation button |
| F7 | Capture first duplicate slot |
| F9 / F10 | Capture appraisal OCR region corners |
| F11 / F12 | Capture Hunt Watch region corners |

## Fishing module and credits

FischOS launches a user-supplied copy of Asphalt Cake's original Fisch Macro V11 in a separate AutoHotkey v1.1 process. The original V11 source is not bundled, modified, or redistributed by this project. Its original P/O/M controls remain with V11.

- Original distribution: Asphalt Cake Discord → Old Fisch Macros
- Creator YouTube: https://www.youtube.com/@AsphaltCake
- Creator GitHub: https://github.com/AsphaltCake

FischOS is independent and is not affiliated with Asphalt Cake or Roblox. No IRUS or DeltaScriptBlox components are used.

## OCR and safety limitations

- Keep `FischOS_OCR.ps1` beside `FischOS.ahk`; OCR features will fail if the helper is missing.
- Auto Appraise and Hunt Watch share the OCR helper and cannot run simultaneously.
- Appraisal stops on OCR errors, an invalid screen region, or a fish-name mismatch. OCR can still misread text, and text-based mutation matching is not a guarantee against accidental rerolls.
- Supervise every appraisal run and test with inexpensive fish. Do not rely on OCR as perfect protection.
- Recalibrate after changing screen resolution, display scaling, or the Roblox window layout. Screen regions are validated against individual monitors.
- Hunt Watch only reads the selected screen region and sends local alerts; it does not automate hunt interactions.
- FischOS does not read Roblox memory, inject into Roblox, or invoke game remotes. Normal screen automation may still be restricted by Roblox or Fisch rules.

## v1.1.0 fixes and UI refresh

- Rebuilt the desktop shell with a deeper ocean palette, glowing frost accent rail, active page highlighting, and a live workspace header.
- Fixed the Activity Log crash by removing unsupported `Gui.ListBox.GetCount()` calls. The ListBox stays synchronized with the 250-entry `LOG_LINES` buffer.
- Clear Log removes the tracked ListBox rows and writes a fresh clear event.

## Earlier v1.0.3 fixes

- Fixed a startup crash caused by the Activity Log ListBox receiving an empty string instead of an array.

- P now toggles Hunt Watch on its page and stops an active Hunt Watch instead of unexpectedly opening the fishing launcher.
- Fixed-size desktop layout avoids controls being clipped or misaligned when resizing the window.
- Saved OCR and click coordinates are checked against the current screen before use.
- Duplicate slot calculations outside the current screen are rejected.
- Added **Change V11 files** to reset saved macro/interpreter paths.
- Improved OCR helper error reporting and resource cleanup.
