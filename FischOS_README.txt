# FischOS v0.2.0

**Windows desktop companion for Fisch · AutoHotkey v2**

FischOS has a Discord-inspired dark interface with Overview, Fishing, Auto Appraise, Fish Manager, Settings, and Activity Log tabs.

## What's new in v0.2.0

- Added a prominent **Start Fishing** entry point above **Start Appraise** on the Overview screen.
- Updated the Overview build notes and version label.
- Added the FischOS download website and a refreshed starter package.
- Fishing automation remains gated until the official Asphalt Cake V11 AHK source is supplied and permission to adapt/redistribute is confirmed.

## Current features

- Auto Appraise UI with 41 mutation choices and separate Keep Shiny / Keep Sparkling switches.
- User-calibrated screen controls and Windows OCR region capture.
- Fish Manager for manually configured duplicate slots.
- Settings persistence in `FischOS.ini`.
- Activity log and emergency stop.

## Requirements

- Windows 10/11
- AutoHotkey v2 (not v1)
- Roblox Player desktop app (`RobloxPlayerBeta.exe`)
- Windows PowerShell 5.1 and an installed Windows OCR language pack

## Download

Download the current package from the [FischOS website](https://fischos.vercel.app/) or directly from [FischOS_Starter.zip](https://raw.githubusercontent.com/crownycrowncrown3000/FischOS/main/FischOS_Starter.zip).

## Setup

1. Install AutoHotkey v2.
2. Download `FischOS.ahk` or the ZIP package from the FischOS website/GitHub.
3. Run `FischOS.ahk` with AutoHotkey v2.
4. For appraisal, open Fisch and show a fish details panel. In Settings, hover over the Appraise button and press F5. If applicable, capture confirmation with F6. Capture the OCR region with F9 (top-left) and F10 (bottom-right).
5. In Auto Appraise, enter the exact fish name, choose mutation targets, and select Keep Shiny / Keep Sparkling preferences. Test with inexpensive fish first.
6. For duplicate handling, configure the count and inventory grid, then capture the first slot with F7.

## Hotkeys

 |  Key  |  Action  | 
 | --- | --- | 
 |  P  |  Start/stop current module  | 
 |  O  |  Reload FischOS  | 
 |  M  |  Exit FischOS  | 
 |  F8  |  Emergency stop  | 
 |  F5  |  Capture Appraise button  | 
 |  F6  |  Capture confirmation button  | 
 |  F7  |  Capture first duplicate slot  | 
 |  F9 / F10  |  Capture OCR region corners  | 

## Fishing module status

The **Start Fishing** button is present in the UI, but the actual V11 fishing engine is not bundled or enabled in this release. The official Asphalt Cake V11 page distributes the macro through the creator's own channels and does not provide a clear reuse license. FischOS will not include or modify a third-party macro until the official source and permission are available.

- Official V11 page: https://www.asphaltcake.com/fisch/fisch-macro-v11
- Creator GitHub: https://github.com/AsphaltCake

FischOS is an independent project and is not affiliated with Asphalt Cake. Credit and links are provided for attribution/discovery; this release does not contain Asphalt Cake's V11 code.

## Safety / limitations

The appraisal assistant uses calibrated screen coordinates and OCR; it does not read Roblox memory, inject into the process, or invoke game remotes. OCR can misread text, and screen coordinates need recalibration after changing window position, resolution, or scaling. Duplicate swapping assumes adjacent, same-species fish and relies on manually entered inventory counts/grid spacing.

This is an experimental starter build. Verify the game and Roblox rules before using automation.
