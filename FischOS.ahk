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
global APP_VERSION := "v1.1.0"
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
global CURRENT_PAGE := "Overview"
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
MAIN.Show("w1120 h760")
ShowPage("Overview")
CreateSnowOverlay()

; ----------------------------- GUI ------------------------------------------

BuildGui() {
    global MAIN, UI, PAGES, APP_VERSION, NAV_ITEMS
    MAIN := Gui("-Resize", "FischOS | Frostfall Control Center")
    MAIN.BackColor := "081521"
    MAIN.SetFont("s10 cF2FAFF", "Segoe UI")
    MAIN.OnEvent("Close", (*) => QuitApp())

    ; Frostfall shell: deep-ocean sidebar, icy accent rail, and a live page header.
    MAIN.AddText("x0 y0 w224 h760 Background081A2A", "")
    MAIN.AddText("x0 y0 w224 h5 Background64C8EE", "")
    MAIN.SetFont("s22 cFFFFFF", "Segoe UI Symbol")
    MAIN.AddText("x16 y19 w46 h46 Center 0x200 Background245D7B", "❄")
    MAIN.SetFont("s15 bold cF4FBFF", "Segoe UI")
    MAIN.AddText("x72 y22 w136 h26", "FISCHOS")
    MAIN.SetFont("s8 bold c89CDE8", "Segoe UI")
    MAIN.AddText("x72 y48 w138 h18", "F R O S T F A L L")
    MAIN.SetFont("s8 bold c779AB5", "Segoe UI")
    MAIN.AddText("x18 y108 w188 h18", "WORKSPACE MODULES")

    NAV_ITEMS := Map()
    AddNav("Overview", 16, 140, "◈   COMMAND DECK")
    AddNav("Fishing", 16, 182, "⌁   FISHING ENGINE")
    AddNav("Hunt Watch", 16, 224, "◎   HUNT WATCH")
    AddNav("Appraise", 16, 266, "✧   AUTO APPRAISE")
    AddNav("Duplicates", 16, 308, "▦   FISH MANAGER")
    AddNav("Settings", 16, 350, "⚙   SETTINGS")
    AddNav("Logs", 16, 392, "☷   ACTIVITY LOG")

    MAIN.AddText("x12 y642 w200 h94 Background102D42", "")
    MAIN.SetFont("s8 bold c81B9D9", "Segoe UI")
    MAIN.AddText("x26 y655 w170 h18", "LOCAL SESSION")
    MAIN.SetFont("s9 bold c93EBD2", "Segoe UI")
    MAIN.AddText("x26 y678 w172 h20", "●  SAFE MODE ACTIVE")
    MAIN.SetFont("s8 cA8C2D5", "Segoe UI")
    MAIN.AddText("x26 y704 w174 h18", "SCREEN-ONLY WORKFLOWS")

    MAIN.AddText("x224 y0 w896 h76 Background102B40", "")
    MAIN.AddText("x224 y74 w896 h2 Background64C8EE", "")
    MAIN.SetFont("s8 bold c81B9D9", "Segoe UI")
    MAIN.AddText("x252 y12 w520 h16", "F I S C H O S     /     F R O S T F A L L   W O R K S P A C E")
    MAIN.SetFont("s12 bold cF2FAFF", "Segoe UI")
    UI["PageCrumb"] := MAIN.AddText("x252 y34 w540 h24", "COMMAND DECK  /  OVERVIEW")
    MAIN.SetFont("s9 bold c93EBD2", "Segoe UI")
    MAIN.AddText("x850 y18 w244 h20 Right", "●  LOCAL SAFE MODE")
    MAIN.SetFont("s8 cA8C2D5", "Segoe UI")
    MAIN.AddText("x900 y45 w194 h16 Right", APP_VERSION "   /   SCREEN-ONLY")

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

AddNav(page, x, y, label) {
    global MAIN, NAV_ITEMS
    c := MAIN.AddText("x" x " y" y " w192 h36 Center 0x200 cA8C2D5 Background102D42", label)
    c.SetFont("s9 bold", "Segoe UI")
    c.OnEvent("Click", (*) => ShowPage(page))
    NAV_ITEMS[page] := c
}

PageAdd(page, kind, options, value := "") {
    global MAIN, PAGES
    ; AHK v2 applies font styling with SetFont(), not control options.
    fontOptions := ""
    if RegExMatch(options, "s\d+", &fontSize) {
        fontOptions .= fontSize[0] " "
        options := RegExReplace(options, "s\d+")
    }
    if RegExMatch(options, "\bbold\b") {
        fontOptions .= "bold "
        options := RegExReplace(options, "\bbold\b")
    }
    ; AHK v2 ListBox requires an Array for its initial items.
    ; PageAdd's default is an empty string, so normalize it before Add().
    if (StrLower(kind) = "listbox" && !IsObject(value))
        value := []
    c := MAIN.Add(kind, options, value)
    if fontOptions
        c.SetFont(Trim(fontOptions), "Segoe UI")
    PAGES[page].Push(c)
    c.Visible := false
    return c
}

PageText(page, options, value) => PageAdd(page, "Text", options, value)
PageEdit(page, options, value := "") => PageAdd(page, "Edit", options, value)
PageCheck(page, options, value := "") => PageAdd(page, "CheckBox", options, value)

PageButton(page, x, y, w, h, label, callback, accent := false) {
    bg := accent ? "348AB5" : "24465D"
    c := PageAdd(page, "Text", "x" x " y" y " w" w " h" h " Center 0x200 cF5FCFF Background" bg, label)
    c.SetFont("s10 bold", "Segoe UI")
    c.OnEvent("Click", callback)
    return c
}
BuildOverviewPage() {
    global UI
    PageText("Overview", "x254 y88 w500 h34 s20 bold cFFFFFF", "Control room")
    PageText("Overview", "x254 y124 w700 h22 cA8C2D5", "Your Fisch workflow, redesigned for winter. Screen tools, alerts and appraisal controls in one polished command deck.")
    PageText("Overview", "x254 y170 w250 h112 Background10273A cFFFFFF", "")
    PageText("Overview", "x274 y186 w210 h20 cA8C2D5", "MACRO STATUS")
    UI["Status"] := PageText("Overview", "x274 y215 w210 h34 s20 bold c89D0F2", "IDLE")
    PageText("Overview", "x520 y170 w250 h112 Background10273A cFFFFFF", "")
    PageText("Overview", "x540 y186 w210 h20 cA8C2D5", "APPRAISAL ENGINE")
    UI["AppraiseStatus"] := PageText("Overview", "x540 y215 w210 h34 s16 bold c93EBD2", "READY TO CALIBRATE")
    PageText("Overview", "x786 y170 w300 h112 Background10273A cFFFFFF", "")
    PageText("Overview", "x806 y186 w250 h20 cA8C2D5", "FISHING ENGINE")
    PageText("Overview", "x806 y215 w250 h34 s16 bold c89D0F2", "V11 PROFILE NEEDED")

    PageButton("Overview", 254, 298, 832, 38, "❄  Start Fishing", (*) => StartFishingGate(), true)
    PageButton("Overview", 254, 350, 150, 42, "✧  Start Appraise", (*) => StartAppraise(), true)
    PageButton("Overview", 416, 350, 120, 42, "■  Stop All", (*) => StopAllModules())
    PageButton("Overview", 548, 350, 150, 42, "⚙  Configure", (*) => ShowPage("Appraise"))

    PageText("Overview", "x254 y414 w832 h112 Background10273A", "")
    PageText("Overview", "x274 y430 w790 h24 s12 bold cFFFFFF", "FROSTFALL RELEASE NOTES")
    PageText("Overview", "x274 y462 w790 h54 cE0F2FC", "FischOS launches your locally supplied Asphalt Cake V11 file as a separate AutoHotkey v1 process. The original V11 source remains unmodified; its P / O / M controls stay with V11. Falling snow is a lightweight click-through visual overlay.")

    PageText("Overview", "x254 y548 w832 h24 s12 bold cFFFFFF", "QUICK CONTROLS")
    PageText("Overview", "x254 y580 w832 h56 cA8C2D5", "V11: P Start / stop  ·  O Reload  ·  M Exit     FischOS: F5/F6/F7 calibration  ·  F8 Emergency stop  ·  F9/F10 appraisal OCR  ·  F11/F12 Hunt Watch")
}

BuildFishingPage() {
    global UI
    PageText("Fishing", "x254 y88 w500 h34 s20 bold cFFFFFF", "Fishing")
    PageText("Fishing", "x254 y124 w760 h22 cA8C2D5", "Launch the original Asphalt Cake V11 macro as a separate AutoHotkey v1 process.")

    PageText("Fishing", "x254 y170 w832 h140 Background10273A", "")
    PageText("Fishing", "x274 y188 w790 h24 s12 bold cFFFFFF", "AUTO-FISH ENGINE")
    PageText("Fishing", "x274 y224 w790 h60 cE0F2FC", "FischOS does not rewrite V11. Select the official V11 script and an AutoHotkey v1 interpreter. Its original P / O / M controls remain in control while it runs.")
    PageButton("Fishing", 274, 278, 190, 32, "▶  Start V11 Fishing", (*) => StartFishingGate(), true)
    PageButton("Fishing", 478, 278, 150, 32, "■  Stop V11", (*) => StopV11())
    PageButton("Fishing", 642, 278, 160, 32, "Change V11 files", (*) => ResetV11Paths())

    PageText("Fishing", "x254 y336 w400 h24 s13 bold cFFFFFF", "Saved preferences (not applied)")
    UI["LowerGraphics"] := PageCheck("Fishing", "x274 y374 w300 h24 cF2FAFF", "Preference: lower graphics")
    UI["CameraMode"] := PageCheck("Fishing", "x274 y408 w300 h24 cF2FAFF", "Preference: camera mode")
    UI["Zoom"] := PageCheck("Fishing", "x274 y442 w300 h24 cF2FAFF", "Preference: zoom camera in")
    UI["LookDown"] := PageCheck("Fishing", "x274 y476 w300 h24 cF2FAFF", "Preference: look camera down")
    UI["Blur"] := PageCheck("Fishing", "x274 y510 w300 h24 cF2FAFF", "Preference: blur camera")
    PageText("Fishing", "x650 y374 w400 h82 Background10273A cA8C2D5", "Compatibility note\nRoblox windowed mode is recommended. Keep the same UI navigation key in Fisch and in your macro profile. These values are saved in FischOS.ini for reference only. This build does not apply them to Roblox or modify V11.")
}

BuildHuntWatchPage() {
    global UI
    PageText("Hunt Watch", "x254 y88 w500 h34 s20 bold cFFFFFF", "Hunt Watch")
    PageText("Hunt Watch", "x254 y124 w790 h22 cA8C2D5", "Screen-only keyword alerts. FischOS reads the selected screen region and never clicks or interacts with hunt events.")
    PageText("Hunt Watch", "x254 y170 w832 h132 Background10273A", "")
    PageText("Hunt Watch", "x274 y188 w790 h22 s12 bold cFFFFFF", "WATCH STATUS")
    UI["HuntStatus"] := PageText("Hunt Watch", "x274 y222 w350 h28 s16 bold c93EBD2", "NOT WATCHING")
    PageButton("Hunt Watch", 700, 214, 150, 34, "▶  Start Watch", (*) => StartHuntWatch(), true)
    PageButton("Hunt Watch", 866, 214, 170, 34, "■  Stop Watch", (*) => StopHuntWatch())
    PageText("Hunt Watch", "x254 y330 w832 h170 Background10273A", "")
    PageText("Hunt Watch", "x274 y348 w790 h22 s12 bold cFFFFFF", "SCREEN REGION & KEYWORDS")
    UI["HuntROI"] := PageText("Hunt Watch", "x274 y382 w760 h22 cA8C2D5", "F11/F12 hunt text region: not set")
    PageText("Hunt Watch", "x274 y418 w300 h18 cA8C2D5", "Alert keywords (comma-separated)")
    UI["HuntKeywords"] := PageEdit("Hunt Watch", "x274 y440 w520 h28 Background17374D cFFFFFF", "hunt, whale, megalodon, shark")
    PageText("Hunt Watch", "x820 y418 w180 h18 cA8C2D5", "Scan interval (ms)")
    UI["HuntInterval"] := PageEdit("Hunt Watch", "x820 y440 w100 h28 Background17374D cFFFFFF", "3000")
    PageText("Hunt Watch", "x254 y530 w832 h70 cA8C2D5", "F11 = capture the top-left corner of the visible hunt announcement/chat area. F12 = capture the bottom-right corner. Keep Roblox in the foreground. Alerts are local only; no game inputs are sent.")
}

BuildAppraisePage() {
    global UI, MUTATIONS
    PageText("Appraise", "x254 y88 w500 h34 s20 bold cFFFFFF", "Auto appraise")
    PageText("Appraise", "x254 y124 w800 h22 cA8C2D5", "Choose the results to keep. Unchecked outcomes are rerolled, subject to duplicate protection.")
    PageText("Appraise", "x254 y164 w832 h34 Background10273A", "")
    UI["AppraisePass"] := PageCheck("Appraise", "x274 y170 w300 h22 cFFFFFF", "I own the Appraise Anywhere gamepass")
    UI["KeepShiny"] := PageCheck("Appraise", "x590 y170 w180 h22 cFFFFFF", "Keep Shiny")
    UI["KeepSparkling"] := PageCheck("Appraise", "x780 y170 w200 h22 cFFFFFF", "Keep Sparkling")

    PageText("Appraise", "x254 y214 w500 h24 s12 bold cFFFFFF", "APPRAISABLE MUTATIONS  •  41 OPTIONS")
    PageText("Appraise", "x254 y242 w832 h20 cA8C2D5", "Tick every mutation you want to keep. If none are selected, the appraiser will not start.")
    UI["MutationList"] := PageAdd("Appraise", "ListView", "x254 y270 w500 h340 Checked -Multi", ["Keep mutation", "Base chance"])
    UI["MutationList"].ModifyCol(1, 300)
    UI["MutationList"].ModifyCol(2, 130)
    for item in MUTATIONS
        UI["MutationList"].Add("", item[1], item[2])

    PageText("Appraise", "x778 y214 w308 h396 Background10273A", "")
    PageText("Appraise", "x798 y234 w270 h24 s12 bold cFFFFFF", "APPRAISAL SETTINGS")
    PageText("Appraise", "x798 y274 w260 h18 cA8C2D5", "Fish name (exactly as shown)")
    UI["FishName"] := PageEdit("Appraise", "x798 y296 w260 h28 Background17374D cFFFFFF", "")
    PageText("Appraise", "x798 y340 w260 h18 cA8C2D5", "Wait after each appraisal (ms)")
    UI["WaitMs"] := PageEdit("Appraise", "x798 y362 w100 h28 Background17374D cFFFFFF", "2200")
    UI["UseConfirm"] := PageCheck("Appraise", "x798 y408 w260 h22 cFFFFFF", "Click confirmation button")
    PageText("Appraise", "x798 y438 w260 h38 c93EBD2", "Stops on OCR failure or fish-name mismatch. OCR can still misread.")
    PageButton("Appraise", 798, 486, 260, 36, "▶  Start Auto Appraise", (*) => StartAppraise(), true)
    PageButton("Appraise", 798, 532, 260, 36, "■  Stop Appraise", (*) => StopAppraise("Stopped by user"))
    PageText("Appraise", "x798 y580 w260 h48 cA8C2D5", "Requires F5/F6 calibration and a readable OCR region (F9/F10).")
}

BuildDuplicatesPage() {
    global UI
    PageText("Duplicates", "x254 y88 w500 h34 s20 bold cFFFFFF", "Fish manager")
    PageText("Duplicates", "x254 y124 w800 h22 cA8C2D5", "Protect valuable duplicates when an unwanted permanent attribute appears.")
    PageText("Duplicates", "x254 y170 w832 h280 Background10273A", "")
    PageText("Duplicates", "x274 y188 w790 h24 s12 bold cFFFFFF", "DUPLICATE SWAP")
    UI["SwapEnabled"] := PageCheck("Duplicates", "x274 y226 w500 h24 cFFFFFF", "Skip fish with unwanted Shiny / Sparkling and move to another duplicate")
    UI["MinCopies"] := PageEdit("Duplicates", "x274 y270 w100 h28 Background17374D cFFFFFF", "6")
    PageText("Duplicates", "x390 y275 w500 h20 cA8C2D5", "Minimum copies required before swapping")
    UI["CopyCount"] := PageEdit("Duplicates", "x274 y318 w100 h28 Background17374D cFFFFFF", "6")
    PageText("Duplicates", "x390 y323 w400 h20 cA8C2D5", "Number of identical fish you have (manual count)")
    UI["SlotCols"] := PageEdit("Duplicates", "x274 y366 w100 h28 Background17374D cFFFFFF", "6")
    PageText("Duplicates", "x390 y371 w400 h20 cA8C2D5", "Number of inventory columns before wrapping")
    PageText("Duplicates", "x274 y414 w770 h24 cA8C2D5", "Arrange identical fish in adjacent inventory slots. F7 records the first slot; spacing is configured below.")

    PageText("Duplicates", "x254 y474 w832 h130 Background10273A", "")
    PageText("Duplicates", "x274 y492 w790 h20 s12 bold cFFFFFF", "INVENTORY GRID SPACING")
    PageText("Duplicates", "x274 y530 w125 h18 cA8C2D5", "Horizontal step")
    UI["StepX"] := PageEdit("Duplicates", "x274 y552 w95 h28 Background17374D cFFFFFF", "62")
    PageText("Duplicates", "x405 y530 w125 h18 cA8C2D5", "Vertical step")
    UI["StepY"] := PageEdit("Duplicates", "x405 y552 w95 h28 Background17374D cFFFFFF", "62")
    PageText("Duplicates", "x560 y530 w500 h48 cA8C2D5", "Important: copy count and grid spacing are user-entered. The script verifies the fish name in the details panel before it appraises the next slot.")
}

BuildSettingsPage() {
    global UI, COORDS
    PageText("Settings", "x254 y88 w500 h34 s20 bold cFFFFFF", "Settings & calibration")
    PageText("Settings", "x254 y124 w800 h22 cA8C2D5", "Use the function keys while Fisch is visible to record screen positions.")

    PageText("Settings", "x254 y170 w832 h190 Background10273A", "")
    PageText("Settings", "x274 y188 w790 h24 s12 bold cFFFFFF", "SCREEN COORDINATES")
    UI["CoordAppraise"] := PageText("Settings", "x274 y226 w330 h20 cA8C2D5", "F5 Appraise button: not set")
    UI["CoordConfirm"] := PageText("Settings", "x274 y254 w330 h20 cA8C2D5", "F6 Confirmation button: not set")
    UI["CoordSlot"] := PageText("Settings", "x274 y282 w330 h20 cA8C2D5", "F7 First duplicate slot: not set")
    UI["CoordROI"] := PageText("Settings", "x640 y226 w410 h48 cA8C2D5", "F9/F10 OCR region: not set")
    PageText("Settings", "x640 y282 w400 h40 cA8C2D5", "F8 is an emergency stop. F9 = top-left of fish details text; F10 = bottom-right.")

    PageText("Settings", "x254 y390 w832 h160 Background10273A", "")
    PageText("Settings", "x274 y408 w790 h24 s12 bold cFFFFFF", "HOTKEYS")
    PageText("Settings", "x274 y446 w780 h60 cE0F2FC", "P  Start / stop current module\nO  Reload FischOS\nM  Exit FischOS\nF8  Emergency stop\nF5 / F6 / F7 / F9 / F10  Calibration")
    PageButton("Settings", 274, 504, 150, 30, "Save settings", (*) => SaveAllSettings(), true)

    PageText("Settings", "x254 y580 w832 h60 cA8C2D5", "OCR uses Windows PowerShell 5.1 + Windows OCR. The OCR capture is limited to the region you select; no Roblox memory or process data is read.")
}

BuildLogsPage() {
    global UI, LOG_LINES
    PageText("Logs", "x254 y88 w500 h34 s20 bold cFFFFFF", "Activity log")
    PageText("Logs", "x254 y124 w800 h22 cA8C2D5", "Recent actions, module transitions, calibration events and safety stops.")
    UI["LogList"] := PageAdd("Logs", "ListBox", "x254 y170 w832 h400 Background10273A cFFFFFF")
    for entry in LOG_LINES
        UI["LogList"].Add([entry])
    PageButton("Logs", 254, 590, 140, 34, "Clear log", (*) => ClearLog())
    PageButton("Logs", 408, 590, 140, 34, "Save settings", (*) => SaveAllSettings(), true)
    PageText("Logs", "x790 y598 w296 h20 Right s8 bold c81B9D9", "AUTO-TRIMMED  /  LAST 250 ENTRIES")
}
ShowPage(name) {
    global PAGES, CURRENT_PAGE, NAV_ITEMS, UI
    if !PAGES.Has(name)
        return
    crumbs := Map(
        "Overview", "COMMAND DECK  /  OVERVIEW",
        "Fishing", "FISHING ENGINE  /  LAUNCHER",
        "Hunt Watch", "HUNT WATCH  /  SCREEN ALERTS",
        "Appraise", "AUTO APPRAISE  /  MUTATION TARGETS",
        "Duplicates", "FISH MANAGER  /  DUPLICATE PROTECTION",
        "Settings", "SETTINGS  /  CALIBRATION",
        "Logs", "ACTIVITY LOG  /  RECENT EVENTS"
    )
    for pageName, controls in PAGES {
        isActive := (pageName = name)
        for c in controls
            c.Visible := isActive
        if NAV_ITEMS.Has(pageName) {
            if isActive
                NAV_ITEMS[pageName].Opt("Background2A6F94 cFFFFFF")
            else
                NAV_ITEMS[pageName].Opt("Background102D42 cA8C2D5")
        }
    }
    if UI.Has("PageCrumb")
        UI["PageCrumb"].Text := crumbs.Has(name) ? crumbs[name] : "FROSTFALL WORKSPACE"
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
    if COORDS["HuntX1"] && COORDS["HuntY1"] && COORDS["HuntX2"] && COORDS["HuntY2"]
        UI["HuntROI"].Text := "F11/F12 hunt text region: " COORDS["HuntX1"] "," COORDS["HuntY1"] " → " COORDS["HuntX2"] "," COORDS["HuntY2"]
    else
        UI["HuntROI"].Text := "F11/F12 hunt text region: not set"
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

    ; The ListBox has no GetCount() method. Keep its row count in LOG_LINES.
    if LOG_LINES.Length >= 250 {
        LOG_LINES.RemoveAt(1)
        if UI.Has("LogList")
            UI["LogList"].Delete(1)
    }
    LOG_LINES.Push(entry)
    if UI.Has("LogList")
        UI["LogList"].Add([entry])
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
