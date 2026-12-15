# FischOS Control Center — v2.0.3

**Windows desktop companion for Fisch · AutoHotkey v2**

FischOS v2.0.3 updates Auto Appraise to the 67 mutations marked appraisable in the December 4, 2026 cross-checked mutation table. It keeps published per-appraisal rates where available and shows `—` where no rate is published.

## What's new in v2.0.3

- Expanded Auto Appraise from 41 to **67 wiki-confirmed appraisable mutations**, including limited/event mutations.
- Sorted targets by their listed value multiplier and renamed the rate column to **Appraisal rate**.
- Kept exact published per-appraisal percentages for the 41 rows with listed rates; the other 26 show `—` rather than a guessed probability.
- Kept Shiny and Sparkling as separate attribute options; they are not mutation rows and are not removed by appraisal.
- Added a reminder that limited/event appraisal targets may be time/season dependent.

Sources: [Fisch mutation table (67 confirmed appraisable)](https://robloxguides.org/fisch-mutations.html) and [Rowikis appraisal-rate table (41 per-appraisal rates)](https://rowikis.com/fisch/mutations/).

## What's new in v2.0.2

- Fixed opaque black text-control backgrounds across all seven menus by applying `BackgroundTrans` to Text controls that do not request a solid background. Panels, buttons, and separators retain their explicit colors.
- Fixed cramped and clipped labels/checkboxes by keeping control heights at their designed size while retaining the wide-sidebar coordinate layout.
- Restored the desktop snowfall overlay at startup. It follows the FischOS window, adapts to its current dimensions, pauses when FischOS is not active, and remains click-through.
- Kept the CheckBox compatibility fix: the page builder strips unsupported `BackgroundTrans` from CheckBox controls before they are created.

## What's new in v2.0.1

- Fixed the startup crash caused by passing `BackgroundTrans` to AutoHotkey v2 CheckBox controls. The page builder now strips that unsupported option for CheckBoxes only.
- Reworked the desktop shell to match the compact screenshot: labelled left navigation, dashboard header/version, three local status cards, a wide Start Fishing action, and a supporting note panel.
- Repositioned the other six pages into the same main-content area so their controls remain reachable with the wider sidebar.
- Kept the seven modules, 41 mutation options, OCR tools, settings, launcher and Activity Log behavior intact.

## What's new in v2.0.0

- Rebuilt all seven desktop pages with a dark, flat visual system, vertical icon navigation, clearer spacing, and consistent controls.
- The Fishing page is now the startup page and follows the reference layout: Status, Statistics, and Configuration.
- Added live local dashboard values for the V11 process, selected macro/interpreter files, active FischOS modules, completed calibration groups, and Activity Log entries. These are local app metrics—not catch counts, success rates, or telemetry from Fisch.
- Reworked Hunt Watch, Auto Appraise, Fish Manager, Settings, and Activity Log layouts while retaining their existing features and safeguards.
- Kept the Activity Log fix: `Gui.ListBox` has no `GetCount()` method. The app tracks its ListBox rows with the 250-entry `LOG_LINES` buffer, and trims rows using that tracked count. `GetCount()` is retained only for the mutation `ListView`, where AutoHotkey supports it.
- Desktop snowfall runs as a click-through overlay that follows the window and pauses when FischOS is not active. The website retains its custom Fisch cursor and subtle snowfall effect.

## Features

- **Fishing:** launches a user-supplied copy of Asphalt Cake's original V11 macro as a separate AutoHotkey v1 process.
- **Hunt Watch:** scans a selected on-screen region for comma-separated keywords and raises local sound/desktop alerts. It sends no game inputs.
- **Auto Appraise:** 67 wiki-verified appraisable mutation targets, Keep Shiny / Keep Sparkling attribute options, optional confirmation clicks, calibrated screen coordinates, and OCR fish-name checks.
- **Fish Manager:** optional duplicate-slot navigation with manual inventory counts and screen-bound checks.
- **Settings:** stores calibration coordinates and saved-only fishing preferences in `FischOS.ini`.
- **Activity Log:** records recent module, calibration, and safety events; keeps the latest 250 entries.

## Requirements

- Windows 10/11
- AutoHotkey v2 for FischOS
- AutoHotkey v1.1 for Asphalt Cake's original V11 macro
- Roblox Player with Fisch open
- Windows PowerShell 5.1 and a Windows OCR language pack for OCR features

## Setup

1. Download and extract the ZIP. Keep `FischOS.ahk` and `FischOS_OCR.ps1` in the same folder.
2. Install AutoHotkey v2 and run `FischOS.ahk`.
3. Obtain Fisch Macro V11 from Asphalt Cake's official Discord, in Old Fisch Macros. It is not included in this repository.
4. Install AutoHotkey v1.1 separately.
5. Open Fisch and click **Start Fishing**. Select the V11 script and AutoHotkey v1 executable when prompted. **Change Files** clears those saved paths if you need to select different files.
6. For Auto Appraise, show the fish details panel. Hover the Appraise button and press F5; optionally hover the confirmation button and press F6.
7. Calibrate the fish-details OCR region with F9 (top-left) and F10 (bottom-right). Enter the exact fish name and choose the mutations and attributes to keep.
8. For duplicate-slot handling, configure the manual inventory counts/grid and press F7 over the first slot. Duplicate swapping is off by default.
9. For Hunt Watch, use F11/F12 to mark the visible announcement/chat text region, enter keywords, and start the watcher.

## Hotkeys

| Key | Action |
|---|---|
| P | Start/stop the current page's module, or stop an active module |
| O | Reload FischOS |
| M | Exit FischOS |
| F8 | Emergency stop for active modules and the launched V11 process |
| F5 | Capture Appraise button |
| F6 | Capture confirmation button |
| F7 | Capture first duplicate slot |
| F9 / F10 | Capture appraisal OCR region corners |
| F11 / F12 | Capture Hunt Watch region corners |

FischOS's P/O/M shortcuts are disabled while V11 is running so the original V11 controls keep working.

## Fishing engine and credits

FischOS launches a user-supplied copy of Asphalt Cake's original Fisch Macro V11 in a separate AutoHotkey v1.1 process. The original V11 source is not bundled, modified, or redistributed by this project.

- Original distribution: Asphalt Cake Discord → Old Fisch Macros
- Creator YouTube: https://www.youtube.com/@AsphaltCake
- Creator GitHub: https://github.com/AsphaltCake

FischOS is independent and is not affiliated with Asphalt Cake or Roblox. No IRUS or DeltaScriptBlox components are used.

## OCR and safety limitations

- Keep `FischOS_OCR.ps1` beside `FischOS.ahk`; OCR features will fail if the helper is missing.
- Auto Appraise and Hunt Watch share the OCR helper and cannot run simultaneously.
- Appraisal stops on OCR errors, invalid screen regions, or a fish-name mismatch. OCR can still misread text, and text-based mutation matching is not a guarantee against accidental rerolls.
- Supervise every appraisal run and test with inexpensive fish. Do not rely on OCR as perfect protection. Limited/event targets may only be available during their relevant season or event.
- Recalibrate after changing display resolution, scaling, or the Roblox window layout. Screen regions are checked against individual monitors.
- Hunt Watch reads only the selected screen region and sends local alerts; it does not automate hunt interactions.
- FischOS does not read Roblox memory, inject into Roblox, or invoke game remotes. Normal screen automation may still be restricted by Roblox or Fisch rules.

## Download

[Download the latest FischOS ZIP from GitHub](https://github.com/crownycrowncrown3000/FischOS/archive/refs/heads/main.zip) or visit the [FischOS website](https://fischos.vercel.app/).

The ZIP contains FischOS only. Obtain Asphalt Cake's original V11 script separately from the creator's official Discord (Old Fisch Macros); it is intentionally not bundled.
