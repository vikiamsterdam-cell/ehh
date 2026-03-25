#Requires AutoHotkey v2.0
#SingleInstance Force

CoordMode "Mouse", "Window"
CoordMode "Pixel", "Window"
SetMouseDelay -1

; ─────────────────────────────────────────
;  DEFAULTS
; ─────────────────────────────────────────
global CORDS := Map(
    "AutoRaid",  [296, 531],
    "Lever2",    [558, 511],
    "OkayBtn",   [734, 741],
)

global WALK_DOOR      := 3000
global WALK_BOSS      := 2500
global BOSS_KILL      := 25000
global RAID_DOWNTIME  := 27000
global AUTO_DELAY     := 4000
global LOADING_SCREEN := 4000

global CLICK_AREA  := Map("x1",375,"y1",314,"x2",1488,"y2",545)
global CLICK_LEVER := Map("x1",440,"y1",511,"x2",541,"y2",580)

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
    global toggle
    toggle := !toggle
    if (toggle) {
        ApplySettings()
        lblStatus.Text := "RUNNING"
        btnToggle.Text := "STOP (F5)"
        clickSpot(CORDS["AutoRaid"], 1000)
        Sleep AUTO_DELAY
        Sleep LOADING_SCREEN
        while (toggle)
            runRaidLoop()
    } else {
        lblStatus.Text := "STOPPED"
        btnToggle.Text := "START (F5)"
    }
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
    edWalkDoor.Value  := 3000
    edWalkBoss.Value  := 2500
    edBossKill.Value  := 25000
    edRaidDown.Value  := 27000
    edAutoDelay.Value := 4000
    edLoading.Value   := 4000

    edAR_x.Value := 296
    edAR_y.Value := 531
    edL2_x.Value := 558
    edL2_y.Value := 511
    edOK_x.Value := 734
    edOK_y.Value := 741

    edCA_x1.Value := 375
    edCA_y1.Value := 314
    edCA_x2.Value := 1488
    edCA_y2.Value := 545

    edCL_x1.Value := 440
    edCL_y1.Value := 511
    edCL_x2.Value := 541
    edCL_y2.Value := 580
}

; ─────────────────────────────────────────
;  HOTKEYS
; ─────────────────────────────────────────
F8:: ExitApp

F5:: {
    global toggle
    toggle := !toggle
    if (toggle) {
        ApplySettings()
        lblStatus.Text := "RUNNING"
        btnToggle.Text := "STOP (F5)"
        clickSpot(CORDS["AutoRaid"], 1000)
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

    ; autoclicker during raid downtime — avoids lever area (440-490, 540-580) + 20px buffer
    startTime := A_TickCount
    while (A_TickCount - startTime < RAID_DOWNTIME) {
        randX := Random(CLICK_AREA["x1"], CLICK_AREA["x2"])
        randY := Random(CLICK_AREA["y1"], CLICK_AREA["y2"])
        leverBufX1 := CLICK_LEVER["x1"] - 50
        leverBufX2 := CLICK_LEVER["x2"] + 50
        leverBufY1 := CLICK_LEVER["y1"] - 50
        leverBufY2 := CLICK_LEVER["y2"] + 50
        if (randX >= leverBufX1 && randX <= leverBufX2 && randY >= leverBufY1 && randY <= leverBufY2)
            continue
        clickSpotPos(randX, randY, 0)
    }

    Send "{q}"
    Sleep 1000

    randomClickArea(CLICK_LEVER, 2000)
    Sleep 100
    clickSpotPos(962, 720, 0)
    clickSpotPos(CLICK_AREA["x1"], CLICK_AREA["y1"], 0)

    Send "{d down}"
    Sleep WALK_DOOR
    Send "{d up}"
    Sleep 500

    Send "{e}"
    Sleep 800

    clickSpot(CORDS["OkayBtn"], 1000)

    Send "{d down}"
    Sleep WALK_BOSS
    Send "{d up}"
    Sleep 500

    Sleep BOSS_KILL

    clickSpot(CORDS["AutoRaid"], 0)
    Sleep AUTO_DELAY
    Sleep LOADING_SCREEN

    runCount++
    lblRuns.Text := runCount
}

; ─────────────────────────────────────────
;  UTILS
; ─────────────────────────────────────────
clickSpot(coords, wait) {
    SendEvent "{Click, " coords[1] ", " coords[2] ", 1}"
    Sleep wait
}

clickSpotPos(x, y, wait) {
    SendEvent "{Click, " x ", " y ", 1}"
    Sleep wait
}

randomClickArea(area, duration) {
    deadline := A_TickCount + duration
    while (A_TickCount < deadline) {
        rx := Random(area["x1"], area["x2"])
        ry := Random(area["y1"], area["y2"])
        SendEvent "{Click, " rx ", " ry ", 1}"
        Sleep 0
    }
}
