# FischOS

**Version:** 0.1.0  
**Platform:** Windows 10/11  
**Runtime:** AutoHotkey v2

FischOS is an original, screen-only Fisch macro companion with a Discord-inspired desktop interface and a calibrated appraisal assistant.

## Features

- Overview, Fishing, Auto Appraise, Fish Manager, Settings, and Activity Log tabs.
- Appraisal mutation checklist (41 entries), plus separate Keep Shiny and Keep Sparkling switches.
- Calibrated screen coordinates and Windows OCR for fish-name and attribute checks.
- Optional duplicate-slot navigation when an unwanted Shiny/Sparkling fish is detected.
- Settings and calibration persistence in `FischOS.ini`.
- Emergency stop and foreground-window checks.

## Requirements

- Windows 10 or 11.
- AutoHotkey **v2** (not v1).
- Roblox Player desktop app (`RobloxPlayerBeta.exe`).
- Windows PowerShell 5.1 and an installed Windows OCR language pack.

## Setup

1. Download `FischOS.ahk` from this repository and run it with AutoHotkey v2.
2. Open Fisch in Roblox Player and select a fish so its details panel is visible.
3. In FischOS > Settings, hover over the Appraise button and press **F5** while Roblox is active.
4. If there is a confirmation button, hover over it and press **F6**. Enable the confirmation checkbox if needed.
5. Set the OCR region by hovering over its top-left corner and pressing **F9**, then hovering over its bottom-right corner and pressing **F10**. Include the fish name and visible mutation/attribute text.
6. For duplicate swapping, arrange identical fish in adjacent inventory slots and press **F7** while hovering over the first slot. Configure copy count, columns, and slot spacing in Fish Manager.
7. In Auto Appraise, enter the exact fish name, choose mutation targets, and set Shiny/Sparkling preferences. Test with inexpensive fish first.

## Hotkeys

| Key | Action |
|---|---|
| `P` | Start/stop the current module (Roblox Player must be active) |
| `O` | Reload FischOS (Roblox Player must be active) |
| `M` | Exit FischOS (Roblox Player must be active) |
| `F8` | Emergency stop |
| `F5` | Capture Appraise button position |
| `F6` | Capture confirmation button position |
| `F7` | Capture first duplicate slot |
| `F9` / `F10` | Capture OCR region corners |

## Important limitations

This is a **starter build**, not a finished auto-fishing/reel macro. The fishing/reel engine is deliberately gated and does not run. A reliable implementation needs a tested visual profile for the current game UI and the user's display resolution; a fixed-timing click loop would be unreliable.

The latest Asphalt Cake release was not verified as an AutoHotkey release when this starter was prepared. FischOS uses original code and does not copy Asphalt Cake's source or claim its newest keybinds.

Appraisal relies on user-calibrated screen coordinates and OCR. It does not read Roblox memory, inject into the process, or invoke game remotes. OCR can misread stylized text; the script stops when the text is empty, uncertain, or does not match the configured fish name. Screen positions can change with window movement, display scaling, resolution, or game UI updates, so recalibrate after changes.

Duplicate swapping assumes matching fish occupy adjacent inventory slots. Fish count and grid spacing are manually configured; the script does not automatically inventory all fish.

Automation may be subject to Roblox and game-specific rules. Check applicable terms before using macros.

## Project status

**Starter / experimental.** Use inexpensive fish to validate calibration and OCR behavior before attempting valuable inventory.