FISCHOS v0.1.0 - README
======================

WHAT THIS BUILD DOES
--------------------
- Discord-inspired dark GUI with Overview, Fishing, Auto Appraise, Fish Manager,
  Settings and Activity Log pages.
- P / O / M hotkeys are provided as compatibility defaults:
    P = start/stop the current module
    O = reload FischOS
    M = exit FischOS
  These hotkeys are scoped to the Roblox Player window so they do not fire while
  typing in FischOS.
- Auto Appraise has a 41-entry appraisable-mutation checklist, keep-Shiny and
  keep-Sparkling options, OCR checks, an appraisal limit, and duplicate fish
  skipping.
- Duplicate swapping assumes same-species fish are arranged in adjacent slots.
  The fish name is OCR-checked before the next fish is appraised.
- Settings and calibrations are saved in FischOS.ini beside the script.

IMPORTANT LIMITATION
--------------------
This is a starter build, not a complete auto-fishing/reel macro. The Fishing page
is intentionally gated. The latest Asphalt Cake channel release I could verify
is not confirmed to be an AutoHotkey release, and a reliable fishing controller
requires a tested reel-bar vision profile for the user's actual game UI and
resolution. This build does not pretend that fixed-timing clicks are equivalent
or safe. It does not copy Asphalt Cake's source code.

APPRAISE ANYWHERE
-----------------
The appraise assistant is designed around the Appraise Anywhere inventory
button. Tick the gamepass checkbox only if you own the pass and have the button
visible in the fish details panel. The script only sends normal mouse clicks to
coordinates you calibrate. It does not read Roblox memory, inject code, or use
remote calls.

REQUIREMENTS
------------
- Windows 10/11
- AutoHotkey v2 (not AutoHotkey v1)
- Roblox Player desktop app (RobloxPlayerBeta.exe)
- Windows PowerShell 5.1 and an installed Windows OCR language pack

FIRST-TIME SETUP
----------------
1. Save FischOS.ahk and run it with AutoHotkey v2.
2. Open Fisch and turn on the Appraise Anywhere UI by selecting a fish in your
   inventory. Keep the appraise/details panel visible.
3. Open FischOS > Settings.
4. Move the mouse over the Appraise button and press F5 while Roblox is active.
5. If the game shows a second confirmation button, hover it and press F6. Then
   enable "Click confirmation button" in Auto Appraise.
6. In the fish details text area, hover the top-left corner and press F9. Hover
   the bottom-right corner and press F10. The region must include the fish name
   and its visible mutation/attribute text.
7. If duplicate swapping is enabled, arrange identical fish in adjacent
   inventory slots. Hover the first slot and press F7. Set the number of copies,
   grid columns, and horizontal/vertical slot spacing in Fish Manager.
8. In Auto Appraise, enter the exact fish name and select one or more mutation
   targets. Tick Appraise Anywhere and choose whether Shiny/Sparkling should be
   kept. Start with a low-value test fish and verify the coordinates before
   using valuable fish.

CALIBRATION KEYS
----------------
F5 = Appraise button coordinate
F6 = Confirmation button coordinate
F7 = First duplicate slot coordinate
F8 = Emergency stop
F9 = OCR-region top-left
F10 = OCR-region bottom-right

SAFETY NOTES
------------
- The appraiser stops if OCR is empty, the fish name does not match, Roblox is
  no longer the foreground window, or the configured cycle limit is reached.
- Shiny and Sparkling are treated as persistent attributes. If either one is
  unwanted, FischOS can skip to another duplicate when the duplicate-swap option
  is enabled and the configured copy threshold is met.
- Duplicate count and inventory grid spacing are entered by the user; this
  build does not infer the full inventory count automatically.
- Screen coordinates are sensitive to window movement, scaling, resolution and
  UI changes. Recalibrate after changing any of those settings.
- OCR may misread stylized text. Test on inexpensive fish first. If the script
  stops on an uncertain result, that is intentional.
- Macros may be subject to Roblox/game rules. Check the current game and Roblox
  terms before using automation.

KNOWN NOT-YET-IMPLEMENTED FEATURE
---------------------------------
The live fishing / shake / reel controller is not implemented in this starter
build. The Fishing page shows the planned startup preferences, but does not
apply them. A tested bar-detection profile and current official AHK reference
are needed before enabling that engine.