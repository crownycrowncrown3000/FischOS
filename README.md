# FischOS v0.4.0 — Midnight Snow

**Windows desktop companion for Fisch · AutoHotkey v2**

FischOS v0.4.0 replaces the Midnight Rain visual treatment with a cool midnight-snow theme: drifting snow particles on the download website and a lightweight animated snowfall overlay on the AutoHotkey window. The Fisch-shaped custom website cursor remains.

## What's new in v0.4.0

- Replaced the website rain canvas with a drifting snow particle field.
- Added a click-through snowfall layer to the desktop AHK window. It follows the FischOS window and pauses when the app is not focused or is minimized.
- Updated the interface palette to icy blue, slate, and snow-white.
- Kept the custom Fisch cursor on the website.
- Added **Start Fishing** above **Start Appraise** on the Overview page.

## Current features

- Overview, Fishing, Auto Appraise, Fish Manager, Settings, and Activity Log tabs.
- Auto Appraise configuration with 41 mutation choices, Keep Shiny, and Keep Sparkling.
- User-calibrated screen controls and Windows OCR region capture.
- Manually configured duplicate-slot handling.
- Local settings persistence in `FischOS.ini`.
- Emergency stop and activity log.

## Requirements

- Windows 10/11
- AutoHotkey v2 (not v1)
- Roblox Player desktop app (`RobloxPlayerBeta.exe`)
- Windows PowerShell 5.1 and an installed Windows OCR language pack for appraisal OCR

## Download

Visit the [FischOS website](https://fischos.vercel.app/) or download [FischOS_Starter.zip](https://raw.githubusercontent.com/crownycrowncrown3000/FischOS/main/FischOS_Starter.zip).

## Setup

1. Install AutoHotkey v2.
2. Extract the ZIP and run `FischOS.ahk`.
3. For appraisal, open Fisch and show a fish details panel. In Settings, hover over the Appraise button and press F5. If applicable, capture confirmation with F6. Capture the OCR region with F9 (top-left) and F10 (bottom-right).
4. In Auto Appraise, enter the exact fish name, choose mutation targets, and set Keep Shiny / Keep Sparkling preferences. Test with inexpensive fish first.
5. For duplicate handling, configure the count and inventory grid, then capture the first slot with F7.

## Hotkeys

| Key | Action |
|---|---|
| P | Start/stop current module |
| O | Reload FischOS |
| M | Exit FischOS |
| F8 | Emergency stop |
| F5 | Capture Appraise button |
| F6 | Capture confirmation button |
| F7 | Capture first duplicate slot |
| F9 / F10 | Capture OCR region corners |

## Fishing module status

The **Start Fishing** button is included in the UI, but the actual Asphalt Cake V11 fishing module is not bundled or enabled yet. The official V11 source file and permission to adapt/redistribute it are still required. FischOS does not include IRUS or any unrelated third-party macro.

- Official V11 page: https://www.asphaltcake.com/fisch/fisch-macro-v11
- Creator GitHub: https://github.com/AsphaltCake

FischOS is an independent project and is not affiliated with Asphalt Cake. This release does not contain Asphalt Cake's V11 code.

## Safety and limitations

The appraisal assistant uses calibrated screen coordinates and OCR; it does not read Roblox memory, inject into the process, or invoke game remotes. OCR can misread text, and screen coordinates need recalibration after changing window position, resolution, or scaling. Duplicate swapping assumes adjacent, same-species fish and relies on manually entered inventory counts/grid spacing.

The snowfall layer is visual only. It uses a transparent, click-through overlay, hides while FischOS is not the active window, and is destroyed on exit. The website animation observes `prefers-reduced-motion` and caps device-pixel ratio for performance.

FischOS is experimental. Verify Roblox and game-specific rules before using automation.
