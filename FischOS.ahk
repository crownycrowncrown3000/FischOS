#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn

; FischOS - screen-based Fisch companion.
; The app provides settings, calibration, OCR tools and local alerts. Fishing
; launches a user-supplied Asphalt Cake V11 script as a separate process; its
; source is not bundled or modified. No game memory, injection or remote calls.

SendMode "Input"
SetTitleMatchMode 2
CoordMode "Mouse", "Screen"

global APP_NAME := "FischOS"
global APP_VERSION := "v2.0.0"
global V11_PID := 0
global V11_MACRO_PATH := IniRead(A_ScriptDir "\FischOS.ini", "V11", "MacroPath", "")
global AHK_V1_PATH := IniRead(A_ScriptDir "\FischOS.ini", "V11", "InterpreterPath", "")
global SNOW_GUI := 0
global SNOW_FLAKES := []
global SNOW_VISIBLE := false
global CFG_FILE := A_ScriptDir "\FischOS.ini"
global OCR_PS1 := A_ScriptDir "\FischOS_OCR.ps1"
global OCR_OUT := A_Temp "\FischOS_OCR.txt"
global MAIN := 0
global PAGES := Map()
global NAV_ITEMS := Map()
global CURRENT_PAGE := "Fishing"
global UI := Map()
global MUTATIONS := []
global IS_APPRAISING := false
global APPRAISE_TIMER := 0
global APPRAISE_STATE := Map()
global LOG_LINES := []
global HUNT_ACTIVE := false
global HUNT_LAST_MATCH := ""
global COORDS := Map("AppraiseX", 0, "AppraiseY", 0, "ConfirmX", 0, "ConfirmY", 0
    , "SlotX", 0, "SlotY", 0, "RoiX1", 0, "RoiY1", 0, "RoiX2", 0, "RoiY2", 0
    , "HuntX1", 0, "HuntY1", 0, "HuntX2", 0, "HuntY2", 0)

BuildMutationList()
global SETTINGS := LoadSettings()

BuildGui()
RegisterHotkeys()
Log("FischOS started. Safe mode is on.")
MAIN.Show("w1440 h960")
ShowPage("Fishing")
; The reference redesign uses a clean, still surface; snowfall remains available as an optional future visual.

; ----------------------------- GUI ------------------------------------------

BuildGui() {
    global MAIN, UI, PAGES, APP_VERSION, NAV_ITEMS
    MAIN := Gui("-Resize", "FischOS | Control Center")
    MAIN.BackColor := "090A0D"
    MAIN.SetFont("s10 cF1F2F4", "Segoe UI")
    MAIN.OnEvent("Close", (*) => QuitApp())

    ; Minimal icon rail and quiet header, inspired by the supplied reference.
    MAIN.AddText("x0 y0 w96 h930 Background0D0F13", "")
    MAIN.AddText("x95 y0 w1 h930 Background262930", "")
    MAIN.SetFont("s25 bold cEAF5FB", "Segoe UI Symbol")
    MAIN.AddText("x22 y22 w52 h48 Center 0x200", "❄")
    MAIN.SetFont("s7 bold c8B929D", "Segoe UI")
    MAIN.AddText("x8 y70 w80 h16 Center", "F I S C H O S")

    NAV_ITEMS := Map()
    AddNav("Overview", 108, "⌂", "HOME")
    AddNav("Fishing", 184, "♧", "FISH")
    AddNav("Hunt Watch", 260, "◎", "HUNT")
    AddNav("Appraise", 336, "✧", "APP")
    AddNav("Duplicates", 412, "◇", "DUPES")
    AddNav("Settings", 488, "⚙", "SET")
    AddNav("Logs", 564, "≡", "LOG")

    MAIN.AddText("x128 y0 w1312 h58 Background090A0D", "")
    MAIN.AddText("x128 y57 w1280 h1 Background25282E", "")
    MAIN.SetFont("s8 bold c8D949E", "Segoe UI")
    MAIN.AddText("x146 y18 w340 h18", "FISCHOS  /  CONTROL CENTER")
    MAIN.SetFont("s9 cA4AAB4", "Segoe UI")
    MAIN.AddText("x1060 y17 w190 h20 Right", "●  LOCAL SAFE MODE")
    MAIN.SetFont("s8 bold cDDEAF2", "Segoe UI")
    MAIN.AddText("x1260 y17 w130 h20 Right", APP_VERSION)

    UI["PageCrumb"] := MAIN.AddText("x146 y76 w700 h42 cF5F6F7", "Fishing")
    UI["PageCrumb"].SetFont("s24 bold", "Segoe UI")
    UI["TopStatus"] := MAIN.AddText("x1010 y86 w380 h22 Right c9CA2AC", "SCREEN-ONLY WORKFLOWS")
    UI["TopStatus"].SetFont("s9 bold", "Segoe UI")

    for pageName in ["Overview", "Fishing", "Hunt Watch", "Appraise", "Duplicates", "Settings", "Logs"]
        PAGES[pageName] := []

    BuildOverviewPage()
    BuildFishingPage()
    BuildHuntWatchPage()
    BuildAppraisePage()
    BuildDuplicatesPage()
    BuildSettingsPage()
    BuildLogsPage()
}

AddNav(page, y, glyph, label) {
    global MAIN, NAV_ITEMS
    icon := MAIN.AddText("x17 y" y " w62 h52 Center 0x200 c8F969F Background0D0F13", glyph)
    icon.SetFont("s22", "Segoe UI Symbol")
    caption := MAIN.AddText("x8 y" (y + 49) " w80 h15 Center c7F8792", label)
    caption.SetFont("s7 bold", "Segoe UI")
    icon.OnEvent("Click", (*) => ShowPage(page))
    caption.OnEvent("Click", (*) => ShowPage(page))
    NAV_ITEMS[page] := [icon, caption]
}

PageAdd(page, kind, options, value := "") {
    global MAIN, PAGES
    ; Font size and weight are SetFont() options, not Gui.Add() options.
    fontOptions := ""
    if RegExMatch(options, "s\d+", &fontSize) {
        fontOptions .= fontSize[0] " "
        options := RegExReplace(options, "s\d+")
    }
    if RegExMatch(options, "\bbold\b") {
        fontOptions .= "bold "
        options := RegExReplace(options, "\bbold\b")
    }
    ; Gui.ListBox needs an Array at creation; its row count is tracked by LOG_LINES.
    if (StrLower(kind) = "listbox" && !IsObject(value))
        value := []
    control := MAIN.Add(kind, options, value)
    if fontOptions
        control.SetFont(Trim(fontOptions), "Segoe UI")
    PAGES[page].Push(control)
    control.Visible := false
    return control
}

PageText(page, options, value) => PageAdd(page, "Text", options, value)
PageEdit(page, options, value := "") => PageAdd(page, "Edit", options, value)
PageCheck(page, options, value := "") => PageAdd(page, "CheckBox", options, value)

PageButton(page, x, y, w, h, label, callback, accent := false) {
    bg := accent ? "DCEBF3" : "1A1D23"
    fg := accent ? "11151A" : "E9EDF1"
    control := PageAdd(page, "Text", "x" x " y" y " w" w " h" h " Center 0x200 c" fg " Background" bg, label)
    control.SetFont("s9 bold", "Segoe UI")
    control.OnEvent("Click", callback)
    return control
}

Panel(page, x, y, w, h) {
    return PageText(page, "x" x " y" y " w" w " h" h " Background12151A", "")
}

BuildOverviewPage() {
    global UI
    PageText("Overview", "x146 y145 w900 h28 s12 bold cF2F4F6", "YOUR SESSION")
    PageText("Overview", "x146 y176 w1050 h22 c969DA7", "A quieter command center for your Fisch tools. Everything here runs locally on your PC.")
    Panel("Overview", 146, 220, 800, 270)
    Panel("Overview", 966, 220, 432, 270)
    PageText("Overview", "x170 y242 w720 h22 s10 bold cA2A8B1", "ENGINE STATUS")
    UI["Status"] := PageText("Overview", "x170 y278 w700 h42 s23 bold cF4F6F8", "IDLE")
    PageText("Overview", "x170 y336 w700 h52 cA2A8B1", "V11 is launched as a separate AutoHotkey v1 process. Screen tools remain local to FischOS.")
    PageText("Overview", "x990 y242 w380 h22 s10 bold cA2A8B1", "MODULE SNAPSHOT")
    UI["AppraiseStatus"] := PageText("Overview", "x990 y280 w360 h26 s14 bold cDCEBF3", "APPRAISE  /  READY")
    UI["OverviewHunt"] := PageText("Overview", "x990 y326 w360 h26 s14 bold cDCEBF3", "HUNT WATCH  /  IDLE")
    UI["OverviewV11"] := PageText("Overview", "x990 y372 w360 h26 s14 bold cDCEBF3", "V11  /  IDLE")
    PageText("Overview", "x146 y526 w1252 h24 s12 bold cF2F4F6", "QUICK ACTIONS")
    PageButton("Overview", 146, 566, 220, 44, "START FISHING", (*) => StartFishingGate(), true)
    PageButton("Overview", 382, 566, 220, 44, "OPEN APPRAISE", (*) => ShowPage("Appraise"))
    PageButton("Overview", 618, 566, 180, 44, "STOP ALL", (*) => StopAllModules())
    Panel("Overview", 146, 644, 1252, 150)
    PageText("Overview", "x170 y666 w1160 h22 s10 bold cA2A8B1", "BUILT AROUND LOCAL CONTROL")
    PageText("Overview", "x170 y702 w1160 h60 cD6DCE2", "No game-memory reads, injection, remote game manipulation, or anti-cheat bypasses. OCR features read only the screen region you calibrate. Auto Appraise sends clicks only after its checks pass; ordinary automation may still be subject to the game's rules.")
}

BuildFishingPage() {
    global UI
    PageText("Fishing", "x146 y145 w700 h24 s11 bold cF2F4F6", "STATUS")
    PageText("Fishing", "x966 y145 w430 h24 s11 bold cF2F4F6", "STATISTICS")
    Panel("Fishing", 146, 180, 790, 292)
    Panel("Fishing", 954, 180, 444, 292)

    ; Live status rows: values are local process/configuration state, not game telemetry.
    PageText("Fishing", "x174 y204 w300 h26 cB9C0C9", "Engine")
    UI["FishingEngine"] := PageText("Fishing", "x490 y204 w410 h26 Right s11 bold cF4F6F8", "IDLE")
    PageText("Fishing", "x174 y267 w300 h26 cB9C0C9", "Macro file")
    UI["MacroValue"] := PageText("Fishing", "x490 y267 w410 h26 Right cF4F6F8", "Not selected")
    PageText("Fishing", "x174 y330 w300 h26 cB9C0C9", "Interpreter")
    UI["InterpreterValue"] := PageText("Fishing", "x490 y330 w410 h26 Right cF4F6F8", "Not selected")
    PageText("Fishing", "x174 y393 w300 h26 cB9C0C9", "Input")
    UI["InputValue"] := PageText("Fishing", "x490 y393 w410 h26 Right cF4F6F8", "FischOS hotkeys ready")
    for y in [245, 308, 371, 434]
        PageText("Fishing", "x170 y" y " w742 h1 Background252930", "")

    PageText("Fishing", "x980 y204 w260 h26 cB9C0C9", "Active modules")
    UI["ActiveValue"] := PageText("Fishing", "x1240 y204 w130 h26 Right s11 bold cF4F6F8", "0 / 3")
    PageText("Fishing", "x980 y267 w260 h26 cB9C0C9", "Calibration sets")
    UI["CalibrationValue"] := PageText("Fishing", "x1240 y267 w130 h26 Right s11 bold cF4F6F8", "0 / 5")
    PageText("Fishing", "x980 y330 w260 h26 cB9C0C9", "Activity entries")
    UI["EventValue"] := PageText("Fishing", "x1240 y330 w130 h26 Right s11 bold cF4F6F8", "0")
    PageText("Fishing", "x980 y393 w260 h26 cB9C0C9", "Latest activity")
    UI["LastEvent"] := PageText("Fishing", "x980 y421 w390 h32 Right cA2A8B1", "No events yet")
    for y in [245, 308, 371]
        PageText("Fishing", "x978 y" y " w396 h1 Background252930", "")

    PageText("Fishing", "x146 y512 w700 h24 s11 bold cF2F4F6", "CONFIGURATION")
    Panel("Fishing", 146, 548, 1252, 232)
    PageText("Fishing", "x174 y574 w260 h24 cB9C0C9", "V11 macro")
    PageText("Fishing", "x435 y574 w650 h24 cF1F3F5", "Choose the original Asphalt Cake V11 script when you start.")
    PageButton("Fishing", 1150, 566, 218, 38, "CHANGE FILES", (*) => ResetV11Paths())
    PageText("Fishing", "x174 y632 w260 h24 cB9C0C9", "AutoHotkey interpreter")
    PageText("Fishing", "x435 y632 w650 h24 cA2A8B1", "V11 requires AutoHotkey v1. FischOS itself requires v2.")
    PageButton("Fishing", 1150, 624, 218, 38, "OPEN SETTINGS", (*) => ShowPage("Settings"))
    PageText("Fishing", "x174 y690 w260 h24 cB9C0C9", "Saved preferences")
    PageText("Fishing", "x435 y690 w700 h40 cA2A8B1", "Graphics and camera preferences are stored locally for reference; this build does not apply them to Roblox.")
    PageButton("Fishing", 1150, 682, 218, 38, "EDIT PREFERENCES", (*) => ShowPage("Settings"))
    PageButton("Fishing", 146, 812, 210, 44, "START FISHING", (*) => StartFishingGate(), true)
    PageButton("Fishing", 370, 812, 170, 44, "STOP V11", (*) => StopV11())
    PageButton("Fishing", 554, 812, 170, 44, "STOP ALL", (*) => StopAllModules())
    PageText("Fishing", "x760 y822 w630 h24 Right c8E959F", "V11 keeps its original P / O / M controls.")
}

BuildHuntWatchPage() {
    global UI
    PageText("Hunt Watch", "x146 y145 w900 h24 s11 bold cF2F4F6", "SCREEN-ONLY KEYWORD ALERTS")
    PageText("Hunt Watch", "x146 y178 w1180 h22 cA2A8B1", "Reads a calibrated part of the screen and notifies you locally. It never clicks or interacts with hunt events.")
    Panel("Hunt Watch", 146, 220, 1252, 150)
    PageText("Hunt Watch", "x174 y245 w340 h20 s9 bold cA2A8B1", "WATCH STATUS")
    UI["HuntStatus"] := PageText("Hunt Watch", "x174 y278 w650 h36 s18 bold cF3F5F7", "NOT WATCHING")
    PageButton("Hunt Watch", 1048, 268, 150, 42, "START WATCH", (*) => StartHuntWatch(), true)
    PageButton("Hunt Watch", 1212, 268, 150, 42, "STOP WATCH", (*) => StopHuntWatch())

    Panel("Hunt Watch", 146, 402, 1252, 260)
    PageText("Hunt Watch", "x174 y428 w900 h22 s10 bold cA2A8B1", "SCREEN REGION & ALERTS")
    UI["HuntROI"] := PageText("Hunt Watch", "x174 y466 w1140 h24 cDDE3E9", "F11 / F12 region: not set")
    PageText("Hunt Watch", "x174 y520 w280 h18 cA2A8B1", "Alert keywords (comma-separated)")
    UI["HuntKeywords"] := PageEdit("Hunt Watch", "x174 y546 w620 h34 Background1A1D23 cF4F6F8", "hunt, whale, megalodon, shark")
    PageText("Hunt Watch", "x830 y520 w220 h18 cA2A8B1", "Scan interval (milliseconds)")
    UI["HuntInterval"] := PageEdit("Hunt Watch", "x830 y546 w180 h34 Background1A1D23 cF4F6F8", "3000")
    PageText("Hunt Watch", "x174 y608 w1140 h30 cA2A8B1", "F11 captures the top-left and F12 the bottom-right of the visible hunt text area. Keep Roblox in the foreground.")
    Panel("Hunt Watch", 146, 696, 1252, 110)
    PageText("Hunt Watch", "x174 y720 w1150 h56 cA2A8B1", "Alerts use Windows OCR and may misread text. FischOS does not read game memory or send inputs from Hunt Watch.")
}

BuildAppraisePage() {
    global UI, MUTATIONS
    PageText("Appraise", "x146 y145 w1000 h24 s11 bold cF2F4F6", "MUTATION TARGETS & SAFETY")
    PageText("Appraise", "x146 y178 w1180 h22 cA2A8B1", "Choose outcomes to keep. The appraiser stops when OCR fails, the fish name mismatches, or a target is found.")
    Panel("Appraise", 146, 218, 610, 590)
    Panel("Appraise", 774, 218, 624, 590)
    UI["AppraisePass"] := PageCheck("Appraise", "x174 y242 w270 h24 cF1F3F5 BackgroundTrans", "I own Appraise Anywhere")
    UI["KeepShiny"] := PageCheck("Appraise", "x470 y242 w120 h24 cF1F3F5 BackgroundTrans", "Keep Shiny")
    UI["KeepSparkling"] := PageCheck("Appraise", "x174 y282 w190 h24 cF1F3F5 BackgroundTrans", "Keep Sparkling")
    PageText("Appraise", "x174 y326 w530 h22 s10 bold cA2A8B1", "MUTATIONS  /  41 OPTIONS")
    UI["MutationList"] := PageAdd("Appraise", "ListView", "x174 y360 w554 h410 Checked -Multi Background1A1D23 cF1F3F5", ["Keep mutation", "Base chance"])
    UI["MutationList"].ModifyCol(1, 360)
    UI["MutationList"].ModifyCol(2, 145)
    for item in MUTATIONS
        UI["MutationList"].Add("", item[1], item[2])

    PageText("Appraise", "x802 y246 w560 h22 s10 bold cA2A8B1", "APPRAISAL SETTINGS")
    PageText("Appraise", "x802 y292 w520 h18 cA2A8B1", "Fish name (exactly as shown)")
    UI["FishName"] := PageEdit("Appraise", "x802 y316 w560 h34 Background1A1D23 cF4F6F8", "")
    PageText("Appraise", "x802 y372 w520 h18 cA2A8B1", "Wait after each appraisal (milliseconds)")
    UI["WaitMs"] := PageEdit("Appraise", "x802 y396 w150 h34 Background1A1D23 cF4F6F8", "2200")
    UI["UseConfirm"] := PageCheck("Appraise", "x802 y452 w380 h24 cF1F3F5 BackgroundTrans", "Click confirmation button")
    PageText("Appraise", "x802 y492 w550 h46 cA2A8B1", "Requires F5/F6 calibration and a readable F9/F10 OCR region. OCR can still misread text.")
    PageButton("Appraise", 802, 568, 260, 42, "START AUTO APPRAISE", (*) => StartAppraise(), true)
    PageButton("Appraise", 1080, 568, 260, 42, "STOP APPRAISE", (*) => StopAppraise("Stopped by user"))
    PageText("Appraise", "x802 y636 w550 h110 cA2A8B1", "Safety behavior`n• Checks the exact fish name before every cycle.`n• Stops on OCR failure or when a target mutation appears.`n• Duplicate swapping is opt-in and checks the next slot.")
}

BuildDuplicatesPage() {
    global UI
    PageText("Duplicates", "x146 y145 w1000 h24 s11 bold cF2F4F6", "DUPLICATE PROTECTION")
    PageText("Duplicates", "x146 y178 w1180 h22 cA2A8B1", "Optional inventory navigation for repeated fish. Keep this disabled unless your inventory layout is calibrated.")
    Panel("Duplicates", 146, 218, 1252, 320)
    UI["SwapEnabled"] := PageCheck("Duplicates", "x174 y250 w1120 h26 cF1F3F5 BackgroundTrans", "Skip fish with unwanted Shiny / Sparkling and move to another verified duplicate")
    PageText("Duplicates", "x174 y306 w250 h18 cA2A8B1", "Minimum copies before swapping")
    UI["MinCopies"] := PageEdit("Duplicates", "x174 y332 w140 h34 Background1A1D23 cF4F6F8", "6")
    PageText("Duplicates", "x370 y306 w250 h18 cA2A8B1", "Your identical fish count")
    UI["CopyCount"] := PageEdit("Duplicates", "x370 y332 w140 h34 Background1A1D23 cF4F6F8", "6")
    PageText("Duplicates", "x566 y306 w250 h18 cA2A8B1", "Inventory columns")
    UI["SlotCols"] := PageEdit("Duplicates", "x566 y332 w140 h34 Background1A1D23 cF4F6F8", "6")
    PageText("Duplicates", "x174 y400 w1080 h64 cA2A8B1", "F7 records the first slot. Slot steps are measured in screen pixels. FischOS verifies the fish name in the details panel before moving to a following slot.")
    Panel("Duplicates", 146, 574, 1252, 220)
    PageText("Duplicates", "x174 y600 w1100 h22 s10 bold cA2A8B1", "INVENTORY GRID SPACING")
    PageText("Duplicates", "x174 y646 w190 h18 cA2A8B1", "Horizontal step (px)")
    UI["StepX"] := PageEdit("Duplicates", "x174 y672 w140 h34 Background1A1D23 cF4F6F8", "62")
    PageText("Duplicates", "x370 y646 w190 h18 cA2A8B1", "Vertical step (px)")
    UI["StepY"] := PageEdit("Duplicates", "x370 y672 w140 h34 Background1A1D23 cF4F6F8", "62")
    PageText("Duplicates", "x566 y650 w740 h56 cA2A8B1", "Duplicate swapping is disabled by default. Calibrate F7 and verify the grid spacing before enabling it.")
}

BuildSettingsPage() {
    global UI, COORDS
    PageText("Settings", "x146 y145 w1100 h24 s11 bold cF2F4F6", "PREFERENCES, CALIBRATION & HOTKEYS")
    Panel("Settings", 146, 190, 1252, 200)
    PageText("Settings", "x174 y214 w1100 h22 s10 bold cA2A8B1", "SAVED FISHING PREFERENCES  /  REFERENCE ONLY")
    UI["LowerGraphics"] := PageCheck("Settings", "x174 y258 w260 h26 cF1F3F5 BackgroundTrans", "Lower graphics")
    UI["CameraMode"] := PageCheck("Settings", "x450 y258 w220 h26 cF1F3F5 BackgroundTrans", "Camera mode")
    UI["Zoom"] := PageCheck("Settings", "x690 y258 w220 h26 cF1F3F5 BackgroundTrans", "Zoom camera in")
    UI["LookDown"] := PageCheck("Settings", "x174 y308 w260 h26 cF1F3F5 BackgroundTrans", "Look camera down")
    UI["Blur"] := PageCheck("Settings", "x450 y308 w220 h26 cF1F3F5 BackgroundTrans", "Blur camera")
    PageText("Settings", "x760 y306 w600 h32 cA2A8B1", "These values are saved in FischOS.ini only; they are not applied to Roblox.")
    Panel("Settings", 146, 420, 1252, 230)
    PageText("Settings", "x174 y444 w1100 h22 s10 bold cA2A8B1", "SCREEN CALIBRATION")
    UI["CoordAppraise"] := PageText("Settings", "x174 y488 w400 h24 cDDE3E9", "F5  Appraise button: not set")
    UI["CoordConfirm"] := PageText("Settings", "x174 y526 w400 h24 cDDE3E9", "F6  Confirmation button: not set")
    UI["CoordSlot"] := PageText("Settings", "x174 y564 w400 h24 cDDE3E9", "F7  First duplicate slot: not set")
    UI["CoordROI"] := PageText("Settings", "x650 y488 w690 h46 cDDE3E9", "F9/F10  OCR region: not set")
    UI["CoordHunt"] := PageText("Settings", "x650 y544 w690 h46 cDDE3E9", "F11/F12  Hunt Watch region: not set")
    PageButton("Settings", 174, 604, 170, 34, "SAVE SETTINGS", (*) => SaveAllSettings(), true)
    Panel("Settings", 146, 680, 1252, 156)
    PageText("Settings", "x174 y704 w1100 h22 s10 bold cA2A8B1", "HOTKEY REFERENCE")
    PageText("Settings", "x174 y742 w1150 h64 cDDE3E9", "P  Start / stop current module     O  Reload FischOS     M  Exit FischOS`nF5 / F6 / F7 / F9 / F10 / F11 / F12  Calibration     F8  Emergency stop")
}

BuildLogsPage() {
    global UI, LOG_LINES
    PageText("Logs", "x146 y145 w1000 h24 s11 bold cF2F4F6", "RECENT ACTIVITY")
    PageText("Logs", "x146 y178 w1180 h22 cA2A8B1", "Local actions, module transitions, calibration events and safety stops. Kept to the latest 250 entries.")
    Panel("Logs", 146, 218, 1252, 570)
    UI["LogList"] := PageAdd("Logs", "ListBox", "x174 y244 w1196 h518 Background1A1D23 cF1F3F5")
    for entry in LOG_LINES
        UI["LogList"].Add([entry])
    PageButton("Logs", 146, 814, 170, 42, "CLEAR LOG", (*) => ClearLog())
    PageButton("Logs", 330, 814, 200, 42, "SAVE SETTINGS", (*) => SaveAllSettings(), true)
    PageText("Logs", "x930 y824 w468 h20 Right c8E959F", "LOCAL ONLY  /  MAXIMUM 250 EVENTS")
}

ShowPage(name) {
    global PAGES, CURRENT_PAGE, NAV_ITEMS, UI
    if !PAGES.Has(name)
        return
    for pageName, controls in PAGES {
        isActive := (pageName = name)
        for control in controls
            control.Visible := isActive
        if NAV_ITEMS.Has(pageName) {
            nav := NAV_ITEMS[pageName]
            nav[1].Opt(isActive ? "Background252A32 cF4F7FA" : "Background0D0F13 c8F969F")
            nav[2].Opt(isActive ? "cEAF1F6" : "c7F8792")
        }
    }
    UI["PageCrumb"].Text := name
    UI["TopStatus"].Text := name = "Fishing" ? "LOCAL ENGINE STATUS" : "FISCHOS  /  " StrUpper(name)
    CURRENT_PAGE := name
}

; ----------------------------- HOTKEYS --------------------------------------

RegisterHotkeys() {
    HotIf(IsRobloxActive)
    Hotkey("p", (*) => ToggleCurrentModule())
    Hotkey("o", (*) => Reload())
    Hotkey("m", (*) => QuitApp())
    Hotkey("F5", (*) => CaptureCoordinate("Appraise"))
    Hotkey("F6", (*) => CaptureCoordinate("Confirm"))
    Hotkey("F7", (*) => CaptureCoordinate("Slot"))
    Hotkey("F9", (*) => CaptureCoordinate("RoiTopLeft"))
    Hotkey("F10", (*) => CaptureCoordinate("RoiBottomRight"))
    Hotkey("F11", (*) => CaptureCoordinate("HuntTopLeft"))
    Hotkey("F12", (*) => CaptureCoordinate("HuntBottomRight"))
    HotIf()
    Hotkey("F8", (*) => StopAllModules())
}

ToggleCurrentModule() {
    global IS_APPRAISING, HUNT_ACTIVE, CURRENT_PAGE
    if IS_APPRAISING
        StopAppraise("Stopped with P")
    else if HUNT_ACTIVE
        StopHuntWatch()
    else if CURRENT_PAGE = "Appraise"
        StartAppraise()
    else if CURRENT_PAGE = "Hunt Watch"
        StartHuntWatch()
    else
        StartFishingGate()
}

; ----------------------------- APPRAISAL ------------------------------------

StartAppraise() {
    global SETTINGS, UI, COORDS, IS_APPRAISING, APPRAISE_STATE, APP_NAME, MAIN, HUNT_ACTIVE
    if IS_APPRAISING
        return
    if HUNT_ACTIVE {
        MsgBox("Stop Hunt Watch before starting Auto Appraise. Both tools use the same OCR helper.", APP_NAME, "Icon!")
        return
    }

    SaveAllSettings(false)
    targetName := Trim(UI["FishName"].Value)
    if targetName = "" {
        MsgBox("Enter the exact fish name shown in the details panel first.", APP_NAME, "Icon!")
        return
    }
    if !UI["AppraisePass"].Value {
        MsgBox("Tick the Appraise Anywhere gamepass option after confirming you own it. This build is calibrated for that inventory button.", APP_NAME, "Icon!")
        return
    }
    if GetCheckedMutations().Count = 0 {
        MsgBox("Select at least one mutation you want to keep.", APP_NAME, "Icon!")
        return
    }
    if COORDS["AppraiseX"] = 0 || COORDS["AppraiseY"] = 0 {
        MsgBox("Calibration is incomplete. Use F5 over the Appraise button.", APP_NAME, "Icon!")
        return
    }
    if UI["SwapEnabled"].Value && ReadPositiveInt(UI["CopyCount"].Value, 1) >= ReadPositiveInt(UI["MinCopies"].Value, 6) && (COORDS["SlotX"] = 0 || COORDS["SlotY"] = 0) {
        MsgBox("Duplicate swapping is enabled. Use F7 over the first fish slot, or disable duplicate swapping.", APP_NAME, "Icon!")
        return
    }
    if UI["UseConfirm"].Value && (COORDS["ConfirmX"] = 0 || COORDS["ConfirmY"] = 0) {
        MsgBox("Confirmation is enabled, but F6 has not been calibrated. Disable the confirmation option or press F6 while hovering over the confirmation button.", APP_NAME, "Icon!")
        return
    }
    if COORDS["RoiX1"] = 0 || COORDS["RoiY1"] = 0 || COORDS["RoiX2"] = 0 || COORDS["RoiY2"] = 0 {
        MsgBox("OCR region is not set. Use F9 over the top-left of the fish details text and F10 over the bottom-right.", APP_NAME, "Icon!")
        return
    }
    if !IsScreenRegion(COORDS["RoiX1"], COORDS["RoiY1"], COORDS["RoiX2"], COORDS["RoiY2"]) {
        MsgBox("The saved OCR region is outside the current screen or too small. Recalibrate with F9 and F10.", APP_NAME, "Icon!")
        return
    }
    if !IsScreenPoint(COORDS["AppraiseX"], COORDS["AppraiseY"]) {
        MsgBox("The saved Appraise button position is outside the current screen. Recalibrate with F5.", APP_NAME, "Icon!")
        return
    }
    if UI["UseConfirm"].Value && !IsScreenPoint(COORDS["ConfirmX"], COORDS["ConfirmY"]) {
        MsgBox("The saved confirmation position is outside the current screen. Recalibrate with F6.", APP_NAME, "Icon!")
        return
    }
    if !WinExist("ahk_exe RobloxPlayerBeta.exe") {
        MsgBox("Roblox Player was not found. Open Fisch in the Roblox desktop player first.", APP_NAME, "Icon!")
        return
    }

    copies := ReadPositiveInt(UI["CopyCount"].Value, 1)
    minCopies := ReadPositiveInt(UI["MinCopies"].Value, 6)
    if UI["SwapEnabled"].Value && copies >= minCopies && (UI["StepX"].Value = "" || UI["StepY"].Value = "") {
        MsgBox("Set the inventory grid spacing before enabling duplicate swapping.", APP_NAME, "Icon!")
        return
    }

    APPRAISE_STATE := Map(
        "FishName", targetName,
        "Copies", copies,
        "MinCopies", minCopies,
        "SlotIndex", 0,
        "Cycles", 0,
        "MaxCycles", 300,
        "Targets", GetCheckedMutations(),
        "WaitMs", Clamp(ReadPositiveInt(UI["WaitMs"].Value, 2200), 900, 10000),
        "Columns", Clamp(ReadPositiveInt(UI["SlotCols"].Value, 6), 1, 20),
        "StepX", Clamp(ReadPositiveInt(UI["StepX"].Value, 62), 12, 300),
        "StepY", Clamp(ReadPositiveInt(UI["StepY"].Value, 62), 12, 300),
        "UseConfirm", UI["UseConfirm"].Value,
        "KeepShiny", UI["KeepShiny"].Value,
        "KeepSparkling", UI["KeepSparkling"].Value,
        "Swap", UI["SwapEnabled"].Value
    )

    IS_APPRAISING := true
    UI["Status"].Text := "APPRAISING"
    UI["Status"].Opt("c93EBD2")
    UI["AppraiseStatus"].Text := "RUNNING"
    UI["AppraiseStatus"].Opt("c93EBD2")
    Log("Auto Appraise started for " targetName ".")
    MAIN.Hide()
    WinActivate("ahk_exe RobloxPlayerBeta.exe")
    SetTimer(AppraiseStep, -250)
}

AppraiseStep() {
    global IS_APPRAISING, APPRAISE_STATE, COORDS, UI
    if !IS_APPRAISING
        return

    try {
        if !WinActive("ahk_exe RobloxPlayerBeta.exe") {
            SafeStop("Roblox is no longer the foreground window.")
            return
        }
        APPRAISE_STATE["Cycles"] += 1
        if APPRAISE_STATE["Cycles"] > APPRAISE_STATE["MaxCycles"] {
            SafeStop("Safety limit reached (300 appraisal cycles).")
            return
        }

        text := ReadOcrRegion()
        if text = "" || InStr(text, "OCR_ERROR:") {
            SafeStop("OCR returned no readable text. Check the F9/F10 region and Windows OCR language pack.")
            return
        }
        textLower := StrLower(text)
        fishLower := StrLower(APPRAISE_STATE["FishName"])
        if !InStr(textLower, fishLower) {
            SafeStop("Fish name did not match the target. No further clicks were sent.")
            return
        }

        detailsText := StrReplace(textLower, fishLower, "")
        shinyFound := InStr(detailsText, "shiny") > 0
        sparklingFound := InStr(detailsText, "sparkling") > 0
        if (shinyFound && !APPRAISE_STATE["KeepShiny"]) || (sparklingFound && !APPRAISE_STATE["KeepSparkling"]) {
            if TrySwapDuplicate(text)
                return
            SafeStop("This fish has an unwanted permanent Shiny/Sparkling attribute and no verified duplicate slot was available.")
            return
        }

        hit := ""
        for mutation in APPRAISE_STATE["Targets"] {
            if InStr(detailsText, StrLower(mutation)) {
                hit := mutation
                break
            }
        }
        if hit != "" {
            SafeStop("Target found: " hit ". Fish left selected.", true)
            return
        }

        if APPRAISE_STATE["Cycles"] = 1
            Log("OCR verified fish name. Starting appraisal clicks.")
        Click(COORDS["AppraiseX"], COORDS["AppraiseY"])
        Sleep(300)
        if APPRAISE_STATE["UseConfirm"] {
            Click(COORDS["ConfirmX"], COORDS["ConfirmY"])
        }
        SetTimer(AppraiseStep, -APPRAISE_STATE["WaitMs"])
    } catch as err {
        SafeStop("Appraisal stopped after an error: " err.Message)
    }
}

TrySwapDuplicate(previousText := "") {
    global APPRAISE_STATE, COORDS
    if !APPRAISE_STATE["Swap"]
        return false
    if APPRAISE_STATE["Copies"] < APPRAISE_STATE["MinCopies"]
        return false
    nextIndex := APPRAISE_STATE["SlotIndex"] + 1
    if nextIndex >= APPRAISE_STATE["Copies"]
        return false

    cols := APPRAISE_STATE["Columns"]
    col := Mod(nextIndex, cols)
    row := Floor(nextIndex / cols)
    x := COORDS["SlotX"] + col * APPRAISE_STATE["StepX"]
    y := COORDS["SlotY"] + row * APPRAISE_STATE["StepY"]
    if !IsScreenPoint(x, y) {
        Log("Duplicate swap aborted: calculated inventory slot is outside the current screen.")
        return false
    }

    Send("{Esc}")
    Sleep(350)
    Click(x, y)
    Sleep(900)

    text := ReadOcrRegion()
    if text = "" || !InStr(StrLower(text), StrLower(APPRAISE_STATE["FishName"])) {
        Log("Duplicate swap aborted: next slot did not verify as the same fish.")
        return false
    }
    if StrLower(Trim(text)) = StrLower(Trim(previousText)) {
        Log("Duplicate swap aborted: details panel did not change after selecting the next slot.")
        return false
    }

    APPRAISE_STATE["SlotIndex"] := nextIndex
    Log("Skipped permanent Shiny/Sparkling fish; selected duplicate " (nextIndex + 1) ".")
    SetTimer(AppraiseStep, -300)
    return true
}

SafeStop(reason, success := false) {
    global IS_APPRAISING, MAIN, UI
    IS_APPRAISING := false
    SetTimer(AppraiseStep, 0)
    if IsObject(UI) && UI.Has("Status") {
        UI["Status"].Text := success ? "TARGET FOUND" : "STOPPED"
        UI["Status"].Opt(success ? "c93EBD2" : "c89D0F2")
        UI["AppraiseStatus"].Text := success ? "TARGET FOUND" : "STOPPED"
        UI["AppraiseStatus"].Opt(success ? "c93EBD2" : "c89D0F2")
    }
    Log(reason)
    MAIN.Show()
    if success
        SoundBeep(1000, 180)
    else
        SoundBeep(500, 180)
}

StopAppraise(reason := "Stopped") {
    global IS_APPRAISING
    if IS_APPRAISING
        SafeStop(reason)
    else
        Log(reason)
}

; ----------------------------- CALIBRATION ----------------------------------

CaptureCoordinate(which) {
    global COORDS, UI
    MouseGetPos(&x, &y)
    switch which {
        case "Appraise":
            COORDS["AppraiseX"] := x, COORDS["AppraiseY"] := y
            UI["CoordAppraise"].Text := "F5 Appraise button: " x ", " y
            Log("Appraise button recorded at " x ", " y ".")
        case "Confirm":
            COORDS["ConfirmX"] := x, COORDS["ConfirmY"] := y
            UI["CoordConfirm"].Text := "F6 Confirmation button: " x ", " y
            Log("Confirmation button recorded at " x ", " y ".")
        case "Slot":
            COORDS["SlotX"] := x, COORDS["SlotY"] := y
            UI["CoordSlot"].Text := "F7 First duplicate slot: " x ", " y
            Log("First duplicate slot recorded at " x ", " y ".")
        case "RoiTopLeft":
            COORDS["RoiX1"] := x, COORDS["RoiY1"] := y
            UpdateRoiLabel()
            Log("OCR region top-left recorded.")
        case "RoiBottomRight":
            COORDS["RoiX2"] := x, COORDS["RoiY2"] := y
            UpdateRoiLabel()
            Log("OCR region bottom-right recorded.")
        case "HuntTopLeft":
            COORDS["HuntX1"] := x, COORDS["HuntY1"] := y
            UpdateHuntRoiLabel()
            Log("Hunt Watch region top-left recorded.")
        case "HuntBottomRight":
            COORDS["HuntX2"] := x, COORDS["HuntY2"] := y
            UpdateHuntRoiLabel()
            Log("Hunt Watch region bottom-right recorded.")
    }
    SaveAllSettings(false)
}

UpdateRoiLabel() {
    global COORDS, UI
    if COORDS["RoiX1"] && COORDS["RoiY1"] && COORDS["RoiX2"] && COORDS["RoiY2"]
        UI["CoordROI"].Text := "F9/F10 OCR region: " COORDS["RoiX1"] "," COORDS["RoiY1"] " → " COORDS["RoiX2"] "," COORDS["RoiY2"]
    else
        UI["CoordROI"].Text := "F9/F10 OCR region: not set"
}

; ----------------------------- OCR ------------------------------------------

ReadOcrRegion() {
    global COORDS
    return ReadOcrAt(COORDS["RoiX1"], COORDS["RoiY1"], COORDS["RoiX2"], COORDS["RoiY2"])
}

ReadOcrAt(x1, y1, x2, y2) {
    global OCR_PS1, OCR_OUT
    x := Min(x1, x2), y := Min(y1, y2)
    w := Abs(x2 - x1), h := Abs(y2 - y1)
    if !IsScreenRegion(x1, y1, x2, y2)
        return "OCR_ERROR: region is outside one monitor or too small."
    if !EnsureOcrScript()
        return "OCR_ERROR: FischOS_OCR.ps1 is missing. Keep it beside FischOS.ahk."

    try {
        if FileExist(OCR_OUT)
            FileDelete(OCR_OUT)
        ps := A_WinDir "\System32\WindowsPowerShell\v1.0\powershell.exe"
        if !FileExist(ps)
            ps := "powershell.exe"
        cmd := QuoteArg(ps) " -NoLogo -NoProfile -NonInteractive -STA -ExecutionPolicy Bypass -File " QuoteArg(OCR_PS1)
            . " -X " x " -Y " y " -W " w " -H " h " -OutputPath " QuoteArg(OCR_OUT)
        exitCode := RunWait(cmd, , "Hide")
        if !FileExist(OCR_OUT)
            return "OCR_ERROR: Windows OCR helper did not return a result (exit code " exitCode ")."
        result := Trim(FileRead(OCR_OUT, "UTF-8"))
        if exitCode != 0 && !InStr(result, "OCR_ERROR:")
            return "OCR_ERROR: Windows OCR helper exited with code " exitCode "."
        return result
    } catch as err {
        return "OCR_ERROR: " err.Message
    }
}

EnsureOcrScript() {
    global OCR_PS1
    return FileExist(OCR_PS1)
}

IsScreenPoint(x, y) {
    Loop MonitorGetCount() {
        MonitorGet(A_Index, &left, &top, &right, &bottom)
        if x >= left && x < right && y >= top && y < bottom
            return true
    }
    return false
}

IsScreenRegion(x1, y1, x2, y2, minWidth := 80, minHeight := 35) {
    x := Min(x1, x2), y := Min(y1, y2)
    w := Abs(x2 - x1), h := Abs(y2 - y1)
    if w < minWidth || h < minHeight
        return false
    Loop MonitorGetCount() {
        MonitorGet(A_Index, &left, &top, &right, &bottom)
        if x >= left && y >= top && x + w <= right && y + h <= bottom
            return true
    }
    return false
}
QuoteArg(value) {
    return '"' StrReplace(value, '"', '""') '"'
}

; ----------------------------- SETTINGS / PROFILES -------------------------

LoadSettings() {
    global CFG_FILE, MUTATIONS, COORDS
    s := Map()
    s["LowerGraphics"] := IniRead(CFG_FILE, "Fishing", "LowerGraphics", "0") = "1"
    s["CameraMode"] := IniRead(CFG_FILE, "Fishing", "CameraMode", "0") = "1"
    s["Zoom"] := IniRead(CFG_FILE, "Fishing", "Zoom", "0") = "1"
    s["LookDown"] := IniRead(CFG_FILE, "Fishing", "LookDown", "0") = "1"
    s["Blur"] := IniRead(CFG_FILE, "Fishing", "Blur", "0") = "1"
    s["AppraisePass"] := IniRead(CFG_FILE, "Appraise", "AppraisePass", "0") = "1"
    s["KeepShiny"] := IniRead(CFG_FILE, "Appraise", "KeepShiny", "0") = "1"
    s["KeepSparkling"] := IniRead(CFG_FILE, "Appraise", "KeepSparkling", "0") = "1"
    s["UseConfirm"] := IniRead(CFG_FILE, "Appraise", "UseConfirm", "0") = "1"
    s["SwapEnabled"] := IniRead(CFG_FILE, "Duplicates", "SwapEnabled", "0") = "1"
    s["FishName"] := IniRead(CFG_FILE, "Appraise", "FishName", "")
    s["WaitMs"] := IniRead(CFG_FILE, "Appraise", "WaitMs", "2200")
    s["MinCopies"] := IniRead(CFG_FILE, "Duplicates", "MinCopies", "6")
    s["CopyCount"] := IniRead(CFG_FILE, "Duplicates", "CopyCount", "6")
    s["SlotCols"] := IniRead(CFG_FILE, "Duplicates", "SlotCols", "6")
    s["StepX"] := IniRead(CFG_FILE, "Duplicates", "StepX", "62")
    s["StepY"] := IniRead(CFG_FILE, "Duplicates", "StepY", "62")
    for key, value in COORDS
        try {
            COORDS[key] := Integer(IniRead(CFG_FILE, "Calibration", key, "0"))
            if COORDS[key] < 0
                COORDS[key] := 0
        } catch {
            COORDS[key] := 0
        }
    s["HuntKeywords"] := IniRead(CFG_FILE, "HuntWatch", "Keywords", "hunt, whale, megalodon, shark")
    s["HuntInterval"] := IniRead(CFG_FILE, "HuntWatch", "Interval", "3000")
    s["Targets"] := Map()
    for item in MUTATIONS
        s["Targets"][item[1]] := IniRead(CFG_FILE, "Targets", item[1], "0") = "1"
    return s
}

SaveAllSettings(showMessage := true) {
    global CFG_FILE, SETTINGS, UI, COORDS, MUTATIONS, APP_NAME
    if !IsObject(UI) || !UI.Has("LowerGraphics")
        return
    for pair in [
        ["LowerGraphics", "Fishing"], ["CameraMode", "Fishing"], ["Zoom", "Fishing"], ["LookDown", "Fishing"], ["Blur", "Fishing"],
        ["AppraisePass", "Appraise"], ["KeepShiny", "Appraise"], ["KeepSparkling", "Appraise"], ["UseConfirm", "Appraise"],
        ["SwapEnabled", "Duplicates"]
    ] {
        key := pair[1], section := pair[2]
        IniWrite(UI[key].Value ? "1" : "0", CFG_FILE, section, key)
    }
    for pair in [["FishName", "Appraise"], ["WaitMs", "Appraise"], ["MinCopies", "Duplicates"], ["CopyCount", "Duplicates"], ["SlotCols", "Duplicates"], ["StepX", "Duplicates"], ["StepY", "Duplicates"], ["HuntKeywords", "HuntWatch"], ["HuntInterval", "HuntWatch"]]
        IniWrite(UI[pair[1]].Value, CFG_FILE, pair[2], pair[1])
    for key, value in COORDS
        IniWrite(value, CFG_FILE, "Calibration", key)
    targets := GetCheckedMutations()
    for item in MUTATIONS
        IniWrite(targets.Has(item[1]) ? "1" : "0", CFG_FILE, "Targets", item[1])
    if showMessage {
        Log("Settings saved to FischOS.ini.")
        MsgBox("Settings saved.", APP_NAME, "Iconi")
    }
}

ApplySettingsToUi() {
    global SETTINGS, UI, COORDS
    for key in ["LowerGraphics", "CameraMode", "Zoom", "LookDown", "Blur", "AppraisePass", "KeepShiny", "KeepSparkling", "UseConfirm", "SwapEnabled"]
        UI[key].Value := SETTINGS[key] ? 1 : 0
    for key in ["FishName", "WaitMs", "MinCopies", "CopyCount", "SlotCols", "StepX", "StepY", "HuntKeywords", "HuntInterval"]
        UI[key].Value := SETTINGS[key]
    lv := UI["MutationList"]
    Loop lv.GetCount() {
        row := A_Index
        name := lv.GetText(row, 1)
        if SETTINGS["Targets"].Has(name) && SETTINGS["Targets"][name]
            lv.Modify(row, "Check")
    }
    UI["CoordAppraise"].Text := COORDS["AppraiseX"] ? "F5 Appraise button: " COORDS["AppraiseX"] ", " COORDS["AppraiseY"] : "F5 Appraise button: not set"
    UI["CoordConfirm"].Text := COORDS["ConfirmX"] ? "F6 Confirmation button: " COORDS["ConfirmX"] ", " COORDS["ConfirmY"] : "F6 Confirmation button: not set"
    UI["CoordSlot"].Text := COORDS["SlotX"] ? "F7 First duplicate slot: " COORDS["SlotX"] ", " COORDS["SlotY"] : "F7 First duplicate slot: not set"
    UpdateRoiLabel()
}

GetCheckedMutations() {
    global UI
    checked := Map()
    if !UI.Has("MutationList")
        return checked
    lv := UI["MutationList"]
    row := 0
    while row := lv.GetNext(row, "Checked")
        checked[lv.GetText(row, 1)] := true
    return checked
}

UpdateHuntRoiLabel() {
    global COORDS, UI
    label := (COORDS["HuntX1"] && COORDS["HuntY1"] && COORDS["HuntX2"] && COORDS["HuntY2"])
        ? "F11/F12  Hunt Watch region: " COORDS["HuntX1"] "," COORDS["HuntY1"] " → " COORDS["HuntX2"] "," COORDS["HuntY2"]
        : "F11/F12  Hunt Watch region: not set"
    if UI.Has("HuntROI")
        UI["HuntROI"].Text := label
    if UI.Has("CoordHunt")
        UI["CoordHunt"].Text := label
}

; ----------------------------- HUNT WATCH -----------------------------------

StartHuntWatch() {
    global HUNT_ACTIVE, HUNT_LAST_MATCH, COORDS, UI, APP_NAME, IS_APPRAISING
    if IS_APPRAISING {
        MsgBox("Stop Auto Appraise before starting Hunt Watch. Both tools use the same local OCR helper.", APP_NAME, "Icon!")
        return
    }
    if !COORDS["HuntX1"] || !COORDS["HuntY1"] || !COORDS["HuntX2"] || !COORDS["HuntY2"] {
        MsgBox("Set the Hunt Watch screen region first using F11 and F12 while Roblox is visible.", APP_NAME, "Icon!")
        return
    }
    if !IsScreenRegion(COORDS["HuntX1"], COORDS["HuntY1"], COORDS["HuntX2"], COORDS["HuntY2"]) {
        MsgBox("The saved Hunt Watch region is outside the current screen or too small. Recalibrate with F11 and F12.", APP_NAME, "Icon!")
        return
    }
    if Trim(UI["HuntKeywords"].Value) = "" {
        MsgBox("Enter at least one alert keyword.", APP_NAME, "Icon!")
        return
    }
    HUNT_ACTIVE := true
    HUNT_LAST_MATCH := ""
    UI["HuntStatus"].Text := "WATCHING"
    interval := Clamp(ReadPositiveInt(UI["HuntInterval"].Value, 3000), 1500, 15000)
    SetTimer(HuntWatchTick, interval)
    Log("Hunt Watch started. Screen-only alerts are enabled.")
}

StopHuntWatch() {
    global HUNT_ACTIVE, UI
    HUNT_ACTIVE := false
    SetTimer(HuntWatchTick, 0)
    if IsObject(UI) && UI.Has("HuntStatus")
        UI["HuntStatus"].Text := "NOT WATCHING"
    Log("Hunt Watch stopped.")
}

HuntWatchTick() {
    global HUNT_ACTIVE, HUNT_LAST_MATCH, COORDS, UI
    if !HUNT_ACTIVE
        return
    if !WinActive("ahk_exe RobloxPlayerBeta.exe") {
        UI["HuntStatus"].Text := "WAITING FOR ROBLOX FOCUS"
        return
    }
    text := ReadOcrAt(COORDS["HuntX1"], COORDS["HuntY1"], COORDS["HuntX2"], COORDS["HuntY2"])
    if text = "" || InStr(text, "OCR_ERROR:") {
        UI["HuntStatus"].Text := "OCR REGION / LANGUAGE ISSUE"
        return
    }
    haystack := StrLower(text)
    for keyword in StrSplit(UI["HuntKeywords"].Value, ",") {
        keyword := Trim(keyword)
        if keyword != "" && InStr(haystack, StrLower(keyword)) {
            if HUNT_LAST_MATCH != keyword {
                HUNT_LAST_MATCH := keyword
                Log("Hunt Watch detected keyword: " keyword)
                TrayTip("Visible hunt keyword: " keyword, "FischOS Hunt Watch", 3)
                SoundBeep(1200, 220)
            }
            UI["HuntStatus"].Text := "ALERT: " keyword
            return
        }
    }
    HUNT_LAST_MATCH := ""
    UI["HuntStatus"].Text := "WATCHING — NO MATCH"
}

; ----------------------------- FISHING GATE ---------------------------------

StartFishingGate() {
    global V11_PID, V11_MACRO_PATH, AHK_V1_PATH, APP_NAME, UI
    if V11_PID && ProcessExist(V11_PID) {
        MsgBox("The original V11 process is already running. Use its P / O / M hotkeys, or Stop V11 here.", APP_NAME, "Iconi")
        return
    }
    if !V11_MACRO_PATH || !FileExist(V11_MACRO_PATH) {
        initial := FileExist(A_ScriptDir "\Fisch Macro V11.ahk") ? A_ScriptDir "\Fisch Macro V11.ahk" : A_ScriptDir
        selectedMacro := FileSelect(3, initial, "Select your original Asphalt Cake V11 macro", "AutoHotkey scripts (*.ahk)")
        if !selectedMacro
            return
        V11_MACRO_PATH := selectedMacro
        IniWrite(V11_MACRO_PATH, A_ScriptDir "\FischOS.ini", "V11", "MacroPath")
    }
    if !AHK_V1_PATH || !FileExist(AHK_V1_PATH) {
        selectedInterpreter := FileSelect(3, A_ProgramFiles "\AutoHotkey", "Select AutoHotkey v1 interpreter", "AutoHotkey executable (*.exe)")
        if !selectedInterpreter
            return
        AHK_V1_PATH := selectedInterpreter
        IniWrite(AHK_V1_PATH, A_ScriptDir "\FischOS.ini", "V11", "InterpreterPath")
    }
    try version := FileGetVersion(AHK_V1_PATH)
    catch {
        AHK_V1_PATH := ""
        IniWrite("", A_ScriptDir "\FischOS.ini", "V11", "InterpreterPath")
        MsgBox("Could not read that interpreter version. The saved selection was cleared; choose a valid AutoHotkey v1 executable next time.", APP_NAME, "Icon!")
        return
    }
    if VerCompare(version, "2.0") >= 0 {
        AHK_V1_PATH := ""
        IniWrite("", A_ScriptDir "\FischOS.ini", "V11", "InterpreterPath")
        MsgBox("The selected interpreter is AutoHotkey " version ". V11 requires AutoHotkey v1. The saved selection was cleared; choose the v1 executable next time.", APP_NAME, "Icon!")
        return
    }
    if !WinExist("ahk_exe RobloxPlayerBeta.exe") {
        MsgBox("Open Roblox Fisch first, then start V11 again.", APP_NAME, "Icon!")
        return
    }
    try {
        Run('"' AHK_V1_PATH '" "' V11_MACRO_PATH '"', A_ScriptDir, , &V11_PID)
        Log("Launched original Asphalt Cake V11 with AutoHotkey " version ". V11 source was not modified.")
        UI["Status"].Text := "V11 RUNNING"
        UI["Status"].Opt("c93EBD2")
        SetAppHotkeys(false)
        SetTimer(CheckV11Process, 1000)
    } catch as err {
        V11_PID := 0
        MsgBox("Could not launch V11: " err.Message, APP_NAME, "Icon!")
    }
}

ResetV11Paths() {
    global V11_MACRO_PATH, AHK_V1_PATH, CFG_FILE
    V11_MACRO_PATH := ""
    AHK_V1_PATH := ""
    IniWrite("", CFG_FILE, "V11", "MacroPath")
    IniWrite("", CFG_FILE, "V11", "InterpreterPath")
    Log("Saved V11 file selections cleared. Start Fishing will ask for both files again.")
    MsgBox("The saved V11 paths were cleared. Click Start Fishing to choose the macro and AutoHotkey v1 interpreter again.", "FischOS", "Iconi")
}

IsRobloxActive(*) => WinActive("ahk_exe RobloxPlayerBeta.exe")

SetAppHotkeys(enabled) {
    HotIf(IsRobloxActive)
    Hotkey("p", enabled ? "On" : "Off")
    Hotkey("o", enabled ? "On" : "Off")
    Hotkey("m", enabled ? "On" : "Off")
    HotIf()
}

CheckV11Process() {
    global V11_PID, UI
    if !V11_PID || !ProcessExist(V11_PID) {
        V11_PID := 0
        SetTimer(CheckV11Process, 0)
        SetAppHotkeys(true)
        Log("V11 process ended; FischOS hotkeys restored.")
        UI["Status"].Text := "IDLE"
        UI["Status"].Opt("c89D0F2")
    }
}

StopV11() {
    global V11_PID, UI
    if V11_PID && ProcessExist(V11_PID) {
        try ProcessClose(V11_PID)
        Log("Stopped the separate V11 process.")
    }
    V11_PID := 0
    SetTimer(CheckV11Process, 0)
    SetAppHotkeys(true)
    UI["Status"].Text := "IDLE"
    UI["Status"].Opt("c89D0F2")
    UpdateDashboard()
}

StopAllModules() {
    global IS_APPRAISING, HUNT_ACTIVE, V11_PID
    if IS_APPRAISING
        StopAppraise("Stopped by user")
    if HUNT_ACTIVE
        StopHuntWatch()
    if V11_PID
        StopV11()
    Log("Stop All completed.")
}

; ----------------------------- MIDNIGHT SNOW -------------------------------
; A transparent, click-through overlay follows the FischOS window. It pauses
; whenever FischOS is not the foreground window or is minimized.
CreateSnowOverlay() {
    global MAIN, SNOW_GUI, SNOW_FLAKES
    if IsObject(SNOW_GUI)
        return

    SNOW_GUI := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20", "FischOS Snowfall")
    SNOW_GUI.BackColor := "01050B"
    SNOW_GUI.MarginX := 0
    SNOW_GUI.MarginY := 0

    Loop 44 {
        size := Random(9, 17)
        shade := Mod(A_Index, 4) = 0 ? "A8DFFF" : "EEF8FF"
        SNOW_GUI.SetFont("s" size " c" shade " norm", "Segoe UI Symbol")
        x := Random(0, 1080)
        y := Random(0, 720)
        glyph := Mod(A_Index, 7) = 0 ? "❅" : (Mod(A_Index, 5) = 0 ? "✧" : "❄")
        control := SNOW_GUI.AddText("x" x " y" y " w22 h22 Center BackgroundTrans", glyph)
        SNOW_FLAKES.Push(Map(
            "Control", control,
            "X", x,
            "Y", y,
            "Speed", Random(1, 4),
            "Drift", Random(-5, 5) / 10,
            "Sway", Random(2, 8) / 10,
            "Phase", Random(0, 628) / 100
        ))
    }

    WinSetTransColor("01050B", SNOW_GUI.Hwnd)
    SnowfallTick()
    SetTimer(SnowfallTick, 45)
}

SnowfallTick() {
    global MAIN, SNOW_GUI, SNOW_FLAKES, SNOW_VISIBLE
    if !IsObject(MAIN) || !IsObject(SNOW_GUI)
        return

    if !WinActive("ahk_id " MAIN.Hwnd) {
        if SNOW_VISIBLE {
            SNOW_GUI.Hide()
            SNOW_VISIBLE := false
        }
        return
    }

    try MAIN.GetPos(&wx, &wy, &ww, &wh)
    catch
        return
    if (ww < 200 || wh < 200)
        return

    if !SNOW_VISIBLE {
        SNOW_GUI.Show("NA x" wx " y" wy " w" ww " h" wh)
        SNOW_VISIBLE := true
    } else {
        WinMove(wx, wy, ww, wh, "ahk_id " SNOW_GUI.Hwnd)
    }

    for index, flake in SNOW_FLAKES {
        flake["Y"] += flake["Speed"]
        flake["X"] += flake["Drift"] + Sin((A_TickCount / 650) + flake["Phase"]) * flake["Sway"]
        if flake["Y"] > wh + 20 {
            flake["Y"] := Random(-45, -12)
            flake["X"] := Random(0, Max(1, ww - 24))
        }
        if flake["X"] < -22
            flake["X"] := ww + 10
        else if flake["X"] > ww + 10
            flake["X"] := -20
        flake["Control"].Move(Round(flake["X"]), Round(flake["Y"]))
    }
}

; ----------------------------- LOGGING / HELPERS ----------------------------

PathLeaf(path) {
    if !path
        return "Not selected"
    return RegExReplace(path, "^.*[\\/]", "")
}

UpdateDashboard() {
    global UI, V11_PID, V11_MACRO_PATH, AHK_V1_PATH, IS_APPRAISING, HUNT_ACTIVE, COORDS, LOG_LINES
    if !IsObject(UI) || !UI.Has("FishingEngine")
        return

    v11Running := V11_PID && ProcessExist(V11_PID)
    active := (v11Running ? 1 : 0) + (IS_APPRAISING ? 1 : 0) + (HUNT_ACTIVE ? 1 : 0)
    calibration := 0
    if COORDS["AppraiseX"] && COORDS["AppraiseY"]
        calibration += 1
    if COORDS["ConfirmX"] && COORDS["ConfirmY"]
        calibration += 1
    if COORDS["SlotX"] && COORDS["SlotY"]
        calibration += 1
    if COORDS["RoiX1"] && COORDS["RoiY1"] && COORDS["RoiX2"] && COORDS["RoiY2"]
        calibration += 1
    if COORDS["HuntX1"] && COORDS["HuntY1"] && COORDS["HuntX2"] && COORDS["HuntY2"]
        calibration += 1

    engineState := v11Running ? "RUNNING" : "IDLE"
    UI["FishingEngine"].Text := engineState
    UI["MacroValue"].Text := PathLeaf(V11_MACRO_PATH)
    UI["InterpreterValue"].Text := PathLeaf(AHK_V1_PATH)
    UI["InputValue"].Text := v11Running ? "P / O / M RESERVED FOR V11" : (IS_APPRAISING ? "APPRAISE INPUT ACTIVE" : "FISCHOS HOTKEYS READY")
    UI["ActiveValue"].Text := active " / 3"
    UI["CalibrationValue"].Text := calibration " / 5"
    UI["EventValue"].Text := LOG_LINES.Length
    UI["LastEvent"].Text := LOG_LINES.Length ? SubStr(LOG_LINES[LOG_LINES.Length], 1, 62) : "No events yet"
    UI["Status"].Text := IS_APPRAISING ? "APPRAISING" : (HUNT_ACTIVE ? "HUNT WATCH ACTIVE" : (v11Running ? "V11 RUNNING" : "IDLE"))
    UI["OverviewHunt"].Text := HUNT_ACTIVE ? "HUNT WATCH  /  ACTIVE" : "HUNT WATCH  /  IDLE"
    UI["OverviewV11"].Text := v11Running ? "V11  /  RUNNING" : "V11  /  IDLE"
}

BuildMutationList() {
    global MUTATIONS
    MUTATIONS := [
        ["Jack-o'", "0.00%"], ["Petrified", "0.06%"], ["Gusty", "0.11%"], ["Mourned", "0.02%"],
        ["Eldritch", "0.01%"], ["Shrouded", "0.02%"], ["Bioluminescent", "0.42%"], ["Doomed", "0.02%"],
        ["Fallen", "0.04%"], ["Grim", "0.02%"], ["Vile", "0.02%"], ["Abyssal", "0.11%"],
        ["Mythical", "0.02%"], ["Spirit", "0.03%"], ["Greedy", "0.03%"], ["Boreal", "0.04%"],
        ["Crimson", "0.06%"], ["Entrenched", "0.21%"], ["Pumpkin", "0.06%"], ["Vined", "0.08%"],
        ["Fossilized", "0.08%"], ["Hexed", "0.32%"], ["Scorched", "0.19%"], ["Honey", "0.06%"],
        ["Lunar", "0.42%"], ["Midas", "0.06%"], ["Webbed", "0.04%"], ["Electric", "0.32%"],
        ["Coral", "0.11%"], ["Silver", "0.32%"], ["Glossy", "0.53%"], ["Albino", "0.63%"],
        ["Darkened", "0.63%"], ["Frozen", "0.21%"], ["Mosaic", "0.21%"], ["Negative", "0.63%"],
        ["Translucent", "0.42%"], ["Amber", "0.17%"], ["Poisoned", "0.11%"], ["Decayed", "0.11%"],
        ["Corn", "0.00%"]
    ]
}

Log(message) {
    global LOG_LINES, UI
    stamp := FormatTime(, "HH:mm:ss")
    entry := "[" stamp "] " message

    ; Gui.ListBox has no GetCount(). LOG_LINES is the authoritative row count.
    if LOG_LINES.Length >= 250 {
        LOG_LINES.RemoveAt(1)
        if UI.Has("LogList")
            UI["LogList"].Delete(1)
    }
    LOG_LINES.Push(entry)
    if UI.Has("LogList")
        UI["LogList"].Add([entry])
    UpdateDashboard()
}

ClearLog() {
    global LOG_LINES, UI
    oldCount := LOG_LINES.Length
    LOG_LINES := []
    if UI.Has("LogList") {
        Loop oldCount
            UI["LogList"].Delete(1)
    }
    Log("Activity log cleared.")
}
ReadPositiveInt(value, fallback) {
    try {
        n := Integer(value)
    } catch {
        return fallback
    }
    return n > 0 ? n : fallback
}

Clamp(value, low, high) => Min(Max(value, low), high)

QuitApp() {
    global IS_APPRAISING, SNOW_GUI, V11_PID
    IS_APPRAISING := false
    SetTimer(AppraiseStep, 0)
    StopHuntWatch()
    SetTimer(SnowfallTick, 0)
    if V11_PID && ProcessExist(V11_PID)
        try ProcessClose(V11_PID)
    try {
        if IsObject(SNOW_GUI)
            SNOW_GUI.Destroy()
    }
    try SaveAllSettings(false)
    ExitApp()
}

; Apply saved values after the GUI controls exist.
ApplySettingsToUi()
UpdateHuntRoiLabel()
