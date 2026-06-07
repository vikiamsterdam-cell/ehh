#Requires AutoHotkey v2.0
#SingleInstance Force

CoordMode "Mouse", "Window"
CoordMode "Pixel", "Window"
SetMouseDelay -1

; ─────────────────────────────────────────
;  DEFAULTS (single source of truth)
; ─────────────────────────────────────────
global DEFAULTS := Map(
    "WALK_DOOR",      3000,
    "WALK_BOSS",      2500,
    "BOSS_KILL",      25000,
    "RAID_DOWNTIME",  27000,
    "AUTO_DELAY",     4000,
    "LOADING_SCREEN", 4000,
    "AutoRaid_x",     296,
    "AutoRaid_y",     531,
    "Lever2_x",       558,
    "Lever2_y",       511,
    "OkayBtn_x",      734,
    "OkayBtn_y",      741,
    "CA_x1",          375,
    "CA_y1",          314,
    "CA_x2",          1488,
    "CA_y2",          545,
    "CL_x1",          440,
    "CL_y1",          511,
    "CL_x2",          541,
    "CL_y2",          580,
)

global CORDS := Map(
    "AutoRaid",  [DEFAULTS["AutoRaid_x"], DEFAULTS["AutoRaid_y"]],
    "Lever2",    [DEFAULTS["Lever2_x"],   DEFAULTS["Lever2_y"]],
    "OkayBtn",   [DEFAULTS["OkayBtn_x"],  DEFAULTS["OkayBtn_y"]],
)

global WALK_DOOR      := DEFAULTS["WALK_DOOR"]
global WALK_BOSS      := DEFAULTS["WALK_BOSS"]
global BOSS_KILL      := DEFAULTS["BOSS_KILL"]
global RAID_DOWNTIME  := DEFAULTS["RAID_DOWNTIME"]
global AUTO_DELAY     := DEFAULTS["AUTO_DELAY"]
global LOADING_SCREEN := DEFAULTS["LOADING_SCREEN"]

global CLICK_AREA  := Map("x1", DEFAULTS["CA_x1"], "y1", DEFAULTS["CA_y1"],
                          "x2", DEFAULTS["CA_x2"], "y2", DEFAULTS["CA_y2"])
global CLICK_LEVER := Map("x1", DEFAULTS["CL_x1"], "y1", DEFAULTS["CL_y1"],
                          "x2", DEFAULTS["CL_x2"], "y2", DEFAULTS["CL_y2"])

global toggle   := false
global runCount := 0

; ─────────────────────────────────────────
;  GUI
; ─────────────────────────────────────────
myGui := Gui("+AlwaysOnTop", "Raid Bot")
myGui.BackColor := "000000"
myGui.SetFont("s9 cFFFFFF", "Consolas")

; Status
myGui.Add("Text", "x10 y10", "STATUS:")
global lblStatus := myGui.Add("Text", "x75 y10 w100", "STOPPED")
myGui.Add("Text", "x185 y10", "Runs:")
global lblRuns := myGui.Add("Text", "x225 y10 w50", "0")

; ── Timings ──
myGui.Add("Text", "x10 y38 w340 h1 Background333333")

myGui.Add("Text", "x10  y48 w110", "Walk to Door:")
global edWalkDoor := myGui.Add("Edit", "x125 y45 w70 Background111111 cFFFFFF", WALK_DOOR)

myGui.Add("Text", "x10  y73 w110", "Walk to Boss:")
global edWalkBoss := myGui.Add("Edit", "x125 y70 w70 Background111111 cFFFFFF", WALK_BOSS)

myGui.Add("Text", "x10  y98 w110", "Boss Kill Time:")
global edBossKill := myGui.Add("Edit", "x125 y95 w70 Background111111 cFFFFFF", BOSS_KILL)

myGui.Add("Text", "x10  y123 w110", "Raid Downtime:")
global edRaidDown := myGui.Add("Edit", "x125 y120 w70 Background111111 cFFFFFF", RAID_DOWNTIME)

myGui.Add("Text", "x10  y148 w110", "Auto Delay:")
global edAutoDelay := myGui.Add("Edit", "x125 y145 w70 Background111111 cFFFFFF", AUTO_DELAY)

myGui.Add("Text", "x10  y173 w110", "Loading Screen:")
global edLoading := myGui.Add("Edit", "x125 y170 w70 Background111111 cFFFFFF", LOADING_SCREEN)

; ── Coordinates ──
myGui.Add("Text", "x10 y195 w340 h1 Background333333")

myGui.Add("Text", "x10 y203 w80", "AutoRaid:")
global edAR_x := myGui.Add("Edit", "x95 y200 w45 Background111111 cFFFFFF", CORDS["AutoRaid"][1])
global edAR_y := myGui.Add("Edit", "x145 y200 w45 Background111111 cFFFFFF", CORDS["AutoRaid"][2])

myGui.Add("Text", "x10 y228 w80", "Lever2:")
global edL2_x := myGui.Add("Edit", "x95 y225 w45 Background111111 cFFFFFF", CORDS["Lever2"][1])
global edL2_y := myGui.Add("Edit", "x145 y225 w45 Background111111 cFFFFFF", CORDS["Lever2"][2])

myGui.Add("Text", "x10 y253 w80", "OkayBtn:")
global edOK_x := myGui.Add("Edit", "x95 y250 w45 Background111111 cFFFFFF", CORDS["OkayBtn"][1])
global edOK_y := myGui.Add("Edit", "x145 y250 w45 Background111111 cFFFFFF", CORDS["OkayBtn"][2])

; ── Autoclicker Bounds ──
myGui.Add("Text", "x10 y273 w340 h1 Background333333")

myGui.Add("Text", "x10 y281 w80", "Click Area:")
myGui.Add("Text", "x95  y281 w20", "X1")
global edCA_x1 := myGui.Add("Edit", "x110 y278 w40 Background111111 cFFFFFF", CLICK_AREA["x1"])
myGui.Add("Text", "x155 y281 w20", "Y1")
global edCA_y1 := myGui.Add("Edit", "x170 y278 w40 Background111111 cFFFFFF", CLICK_AREA["y1"])
myGui.Add("Text", "x215 y281 w20", "X2")
global edCA_x2 := myGui.Add("Edit", "x230 y278 w40 Background111111 cFFFFFF", CLICK_AREA["x2"])
myGui.Add("Text", "x275 y281 w20", "Y2")
global edCA_y2 := myGui.Add("Edit", "x290 y278 w40 Background111111 cFFFFFF", CLICK_AREA["y2"])

myGui.Add("Text", "x10 y306 w80", "Lever Click:")
myGui.Add("Text", "x95  y306 w20", "X1")
global edCL_x1 := myGui.Add("Edit", "x110 y303 w40 Background111111 cFFFFFF", CLICK_LEVER["x1"])
myGui.Add("Text", "x155 y306 w20", "Y1")
global edCL_y1 := myGui.Add("Edit", "x170 y303 w40 Background111111 cFFFFFF", CLICK_LEVER["y1"])
myGui.Add("Text", "x215 y306 w20", "X2")
global edCL_x2 := myGui.Add("Edit", "x230 y303 w40 Background111111 cFFFFFF", CLICK_LEVER["x2"])
myGui.Add("Text", "x275 y306 w20", "Y2")
global edCL_y2 := myGui.Add("Edit", "x290 y303 w40 Background111111 cFFFFFF", CLICK_LEVER["y2"])

; ── Buttons ──
myGui.Add("Text", "x10 y325 w340 h1 Background333333")

global btnToggle := myGui.Add("Button", "x10 y333 w100 h25", "START (F5)")
btnToggle.OnEvent("Click", ToggleBot)

global btnApply := myGui.Add("Button", "x118 y333 w100 h25", "Apply Settings")
btnApply.OnEvent("Click", ApplySettings)

global btnReset := myGui.Add("Button", "x226 y333 w80 h25", "Reset")
btnReset.OnEvent("Click", ResetDefaults)

myGui.SetFont("s8 c888888", "Consolas")
myGui.Add("Text", "x10 y366", "F5 = Toggle  |  F8 = Exit")

myGui.Show("w350 h385")

; ─────────────────────────────────────────
;  BUTTON HANDLERS
; ─────────────────────────────────────────
ToggleBot(*) {
    StartStopBot()
}

ApplySettings(*) {
    global WALK_DOOR, WALK_BOSS, BOSS_KILL, RAID_DOWNTIME, AUTO_DELAY, LOADING_SCREEN
    global CORDS, CLICK_AREA, CLICK_LEVER

    WALK_DOOR      := Integer(edWalkDoor.Value)
    WALK_BOSS      := Integer(edWalkBoss.Value)
    BOSS_KILL      := Integer(edBossKill.Value)
    RAID_DOWNTIME  := Integer(edRaidDown.Value)
    AUTO_DELAY     := Integer(edAutoDelay.Value)
    LOADING_SCREEN := Integer(edLoading.Value)

    CORDS["AutoRaid"] := [Integer(edAR_x.Value), Integer(edAR_y.Value)]
    CORDS["Lever2"]   := [Integer(edL2_x.Value), Integer(edL2_y.Value)]
    CORDS["OkayBtn"]  := [Integer(edOK_x.Value), Integer(edOK_y.Value)]

    CLICK_AREA["x1"] := Integer(edCA_x1.Value)
    CLICK_AREA["y1"] := Integer(edCA_y1.Value)
    CLICK_AREA["x2"] := Integer(edCA_x2.Value)
    CLICK_AREA["y2"] := Integer(edCA_y2.Value)

    CLICK_LEVER["x1"] := Integer(edCL_x1.Value)
    CLICK_LEVER["y1"] := Integer(edCL_y1.Value)
    CLICK_LEVER["x2"] := Integer(edCL_x2.Value)
    CLICK_LEVER["y2"] := Integer(edCL_y2.Value)
}

ResetDefaults(*) {
    edWalkDoor.Value  := DEFAULTS["WALK_DOOR"]
    edWalkBoss.Value  := DEFAULTS["WALK_BOSS"]
    edBossKill.Value  := DEFAULTS["BOSS_KILL"]
    edRaidDown.Value  := DEFAULTS["RAID_DOWNTIME"]
    edAutoDelay.Value := DEFAULTS["AUTO_DELAY"]
    edLoading.Value   := DEFAULTS["LOADING_SCREEN"]

    edAR_x.Value := DEFAULTS["AutoRaid_x"]
    edAR_y.Value := DEFAULTS["AutoRaid_y"]
    edL2_x.Value := DEFAULTS["Lever2_x"]
    edL2_y.Value := DEFAULTS["Lever2_y"]
    edOK_x.Value := DEFAULTS["OkayBtn_x"]
    edOK_y.Value := DEFAULTS["OkayBtn_y"]

    edCA_x1.Value := DEFAULTS["CA_x1"]
    edCA_y1.Value := DEFAULTS["CA_y1"]
    edCA_x2.Value := DEFAULTS["CA_x2"]
    edCA_y2.Value := DEFAULTS["CA_y2"]

    edCL_x1.Value := DEFAULTS["CL_x1"]
    edCL_y1.Value := DEFAULTS["CL_y1"]
    edCL_x2.Value := DEFAULTS["CL_x2"]
    edCL_y2.Value := DEFAULTS["CL_y2"]
}

; ─────────────────────────────────────────
;  HOTKEYS
; ─────────────────────────────────────────
F8:: ExitApp

F5:: {
    StartStopBot()
}

; ─────────────────────────────────────────
;  SHARED TOGGLE LOGIC (eliminates ToggleBot/F5 duplication)
; ─────────────────────────────────────────
StartStopBot() {
    global toggle
    toggle := !toggle
    if (toggle) {
        ApplySettings()
        lblStatus.Text := "RUNNING"
        btnToggle.Text := "STOP (F5)"
        clickAt(CORDS["AutoRaid"][1], CORDS["AutoRaid"][2], 1000)
        Sleep AUTO_DELAY
        Sleep LOADING_SCREEN
        while (toggle)
            runRaidLoop()
    } else {
        lblStatus.Text := "STOPPED"
        btnToggle.Text := "START (F5)"
    }
}

; ─────────────────────────────────────────
;  GAME LOOP
; ─────────────────────────────────────────
runRaidLoop() {
    global runCount

    randomClickInBounds(CLICK_AREA, RAID_DOWNTIME, CLICK_LEVER, 50)

    Send "{q}"
    Sleep 1000

    randomClickInBounds(CLICK_LEVER, 2000)
    Sleep 100
    clickAt(962, 720, 0)
    clickAt(CLICK_AREA["x1"], CLICK_AREA["y1"], 0)

    Send "{d down}"
    Sleep WALK_DOOR
    Send "{d up}"
    Sleep 500

    Send "{e}"
    Sleep 800

    clickAt(CORDS["OkayBtn"][1], CORDS["OkayBtn"][2], 1000)

    Send "{d down}"
    Sleep WALK_BOSS
    Send "{d up}"
    Sleep 500

    Sleep BOSS_KILL

    clickAt(CORDS["AutoRaid"][1], CORDS["AutoRaid"][2], 0)
    Sleep AUTO_DELAY
    Sleep LOADING_SCREEN

    runCount++
    lblRuns.Text := runCount
}

; ─────────────────────────────────────────
;  UTILS
; ─────────────────────────────────────────

; Unified click-at-position with optional post-delay (replaces clickSpot + clickSpotPos)
clickAt(x, y, wait := 0) {
    SendEvent "{Click, " x ", " y ", 1}"
    if (wait > 0)
        Sleep wait
}

; Randomly click within a bounding area for a duration, optionally excluding another area with a buffer.
; Replaces both the inline autoclicker in runRaidLoop and the old randomClickArea function.
randomClickInBounds(area, duration, excludeArea := "", buffer := 0) {
    deadline := A_TickCount + duration
    while (A_TickCount < deadline) {
        rx := Random(area["x1"], area["x2"])
        ry := Random(area["y1"], area["y2"])
        if (excludeArea != "") {
            exX1 := excludeArea["x1"] - buffer
            exX2 := excludeArea["x2"] + buffer
            exY1 := excludeArea["y1"] - buffer
            exY2 := excludeArea["y2"] + buffer
            if (rx >= exX1 && rx <= exX2 && ry >= exY1 && ry <= exY2)
                continue
        }
        SendEvent "{Click, " rx ", " ry ", 1}"
    }
}
