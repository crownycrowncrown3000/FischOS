# FischOS v0.4.0 — Frostfall

**Windows desktop companion for Fisch · AutoHotkey v2**

FischOS v0.4.0 replaces the previous rainfall look with a winter/snow theme. The website uses the provided snow texture with a high-density animated snow canvas and a Fisch-shaped custom cursor. The desktop AHK window uses a lightweight click-through overlay of drifting snowflakes.

## What's new in v0.4.0

- Frostfall icy navy/blue palette across the desktop UI and download website.
- Click-through desktop snowfall overlay with varied snowflake sizes, slow fall, and gentle drift. It pauses while minimized and is destroyed on exit.
- Website snow texture based on the user's uploaded snow image, plus animated snow particles.
- Fisch-shaped custom cursor with icy-blue glow on desktop pointers.
- Start Fishing button remains above Start Appraise.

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

The **Start Fishing** button is present, but the actual Asphalt Cake V11 fishing module is not bundled or enabled yet. The official V11 source and permission to adapt/redistribute are required before integrating third-party code. FischOS does not include IRUS or DeltaScriptBlox.

- Official V11 page: https://www.asphaltcake.com/fisch/fisch-macro-v11
- Creator GitHub: https://github.com/AsphaltCake

FischOS is independent and is not affiliated with Asphalt Cake. The current release does not contain Asphalt Cake's V11 code.

## Safety / limitations

The snow overlay is decorative and click-through; it follows the FischOS window, pauses when minimized, and is removed when the app exits. The appraisal assistant uses calibrated screen coordinates and OCR; it does not read Roblox memory, inject into the process, or invoke game remotes. OCR may misread text, and screen coordinates need recalibration after changing window position, resolution, or scaling. Duplicate swapping assumes adjacent, same-species fish and relies on manually entered inventory counts/grid spacing.

This is an experimental starter build. Verify the game and Roblox rules before using automation.