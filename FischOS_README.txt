FISCHOS CONTROL CENTER — v2.0.3
Windows desktop companion for Fisch | AutoHotkey v2

FischOS v2.0.3 updates Auto Appraise to the 67 mutations marked appraisable in the December 4, 2026 cross-checked mutation table. Published appraisal rates are shown where available; otherwise the rate displays as —.

WHAT'S NEW IN v2.0.3
- Expanded Auto Appraise from 41 to 67 wiki-confirmed appraisable mutations, including limited/event mutations.
- Sorted the target list by value multiplier and renamed the chance column "Appraisal rate".
- Preserved published appraisal rates for 41 entries; 26 entries show — because no exact rate is published in the referenced table.
- Shiny and Sparkling remain separate attribute options; they are not mutation targets.
- Some limited/event targets may only be available during their relevant season/event.

Sources:
https://robloxguides.org/fisch-mutations.html
https://rowikis.com/fisch/mutations/

WHAT'S NEW IN v2.0.2
- Fixed opaque black text backgrounds in all menus by making ordinary Text controls transparent over their panels.
- Prevented clipped checkbox labels and other controls by keeping designed control heights intact.
- Restored click-through desktop snowfall at startup; it follows the window and pauses when FischOS is not active.
- Preserved the CheckBox compatibility fix by removing BackgroundTrans from CheckBox controls only.

WHAT'S NEW IN v2.0.1
- Fixed the CheckBox startup error by removing the unsupported BackgroundTrans option from CheckBox controls.
- Matched the desktop layout to the compact dashboard reference: labelled sidebar, top dashboard header, three live local status cards, wide Start Fishing button, and the note panel.
- Repositioned the remaining pages to fit alongside the wider sidebar.

WHAT'S NEW IN v2.0.0
- Redesigned all seven pages with the near-black dashboard theme.
- Fishing is the startup page, with Status, Statistics and Configuration panels.
- Live local metrics show the V11 process, selected file names, active modules, completed calibration groups and Activity Log entries. These are local app metrics, not Fisch catch counts or success rates.
- Kept the Activity Log fix: Gui.ListBox has no GetCount() method. Rows are tracked with the 250-entry LOG_LINES buffer. GetCount() is only used by the mutation ListView.
- Desktop snowfall uses a window-following transparent overlay; the website also keeps its custom Fisch cursor and subtle snowfall.

FEATURES
- Fishing: launches a user-supplied Asphalt Cake V11 script as a separate AutoHotkey v1 process.
- Hunt Watch: local keyword alerts from a calibrated screen region. Sends no game inputs.
- Auto Appraise: 67 wiki-verified appraisable mutation targets, Keep Shiny / Keep Sparkling attribute options, optional confirmation, calibrated clicks and OCR fish-name checks.
- Fish Manager: optional duplicate-slot navigation with manual counts and screen-bound checks.
- Settings: stores calibration and reference-only fishing preferences in FischOS.ini.
- Activity Log: latest 250 local events.

REQUIREMENTS
- Windows 10/11
- AutoHotkey v2 for FischOS
- AutoHotkey v1.1 for V11
- Roblox Player with Fisch open
- Windows PowerShell 5.1 and a Windows OCR language pack for OCR features

SETUP
1. Extract the ZIP; keep FischOS.ahk and FischOS_OCR.ps1 together.
2. Install AutoHotkey v2 and run FischOS.ahk.
3. Obtain Fisch Macro V11 from Asphalt Cake's official Discord → Old Fisch Macros. It is not bundled.
4. Install AutoHotkey v1.1 separately.
5. Open Fisch, click Start Fishing, and select the V11 script and AutoHotkey v1 executable. Change Files clears saved paths.
6. For appraisal, hover the Appraise button and press F5. Optionally calibrate the confirmation button with F6.
7. Use F9/F10 to calibrate the fish-details OCR region. Enter the exact fish name and choose desired mutations.
8. To use duplicate-slot handling, configure inventory counts/grid, press F7 over the first slot, then opt in to swapping.
9. For Hunt Watch, use F11/F12 to select the on-screen text region, enter comma-separated keywords and start the watcher.

HOTKEYS
P = Start/stop current page module (or stop an active module)
O = Reload FischOS
M = Exit FischOS
F8 = Emergency stop
F5 = Appraise button
F6 = Confirmation button
F7 = First duplicate slot
F9/F10 = Appraisal OCR region
F11/F12 = Hunt Watch region

CREDITS
Fishing engine: Asphalt Cake — original Fisch Macro V11.
Original distribution: Asphalt Cake Discord → Old Fisch Macros
YouTube: https://www.youtube.com/@AsphaltCake
GitHub: https://github.com/AsphaltCake

The original V11 source is not bundled, modified or redistributed. FischOS is independent and is not affiliated with Asphalt Cake or Roblox. No IRUS or DeltaScriptBlox components are used.

SAFETY AND LIMITATIONS
- Keep FischOS_OCR.ps1 beside FischOS.ahk.
- Auto Appraise and Hunt Watch share the OCR helper and cannot run simultaneously.
- OCR can misread text. Appraisal stops on detected errors/name mismatches but cannot guarantee mutation recognition. Supervise every run and test with inexpensive fish.
- Recalibrate after changing screen resolution, scaling or Roblox window layout.
- Hunt Watch only reads the selected screen region and sends local alerts.
- FischOS does not read Roblox memory, inject into Roblox or invoke game remotes. Normal screen automation may still be subject to Roblox or Fisch rules.

DOWNLOAD
https://github.com/crownycrowncrown3000/FischOS/archive/refs/heads/main.zip
Website: https://fischos.vercel.app/
