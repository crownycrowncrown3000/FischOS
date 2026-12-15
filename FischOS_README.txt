# FischOS v1.0.2 — Frostfall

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
| F11 / F12 | Capture Hunt Watch region corners |

## Fishing module

Start Fishing launches a user-supplied copy of Asphalt Cake's original Fisch Macro V11 using a separate AutoHotkey v1.1 interpreter. The original V11 source is not bundled, modified, or redistributed by FischOS. On the Fishing page, use **Change V11 files** to clear saved paths and choose the files again.

- Original distribution: Asphalt Cake Discord → Old Fisch Macros
- Creator YouTube: https://www.youtube.com/@AsphaltCake
- Creator GitHub: https://github.com/AsphaltCake

## OCR and safety limitations

- FischOS_OCR.ps1 must remain beside FischOS.ahk.
- Appraisal and Hunt Watch share one OCR helper and cannot run at the same time.
- Appraisal stops on OCR errors, an invalid screen region, or a fish-name mismatch.
- Windows OCR can still misread text. Mutation matching is text-based and is not a guarantee against accidental rerolls. Supervise every run and test with inexpensive fish.
- Recalibrate after changing screen resolution, display scaling, or the Roblox window layout.
- Hunt Watch only reads a selected screen region and produces local alerts; it does not automate hunt interactions.
- FischOS does not read Roblox memory, inject into Roblox, or invoke game remotes.
- Normal screen automation may still be restricted by Roblox or Fisch game rules. Use at your own risk.

FischOS is an independent community project and is not affiliated with Roblox or Asphalt Cake.
