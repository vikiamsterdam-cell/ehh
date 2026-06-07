#Requires AutoHotkey v2.0
#Include ..\lib\RaidLogic.ahk
#Include TestFramework.ahk

; ─────────────────────────────────────────
;  Unit Tests for Settings / Configuration
; ─────────────────────────────────────────

t := TestRunner()

; ═══════════════════════════════════════════
;  Default Timings Consistency
; ═══════════════════════════════════════════
t.Suite("Default Timings Consistency")

timings := GetDefaultTimings()

; All timing values must be positive
for key, val in timings {
    t.AssertTrue(ValidateTiming(val), key " is a valid timing value")
}

; Specific ordering constraints from game logic
t.Assert(timings["RAID_DOWNTIME"] > timings["BOSS_KILL"], "RAID_DOWNTIME > BOSS_KILL")
t.Assert(timings["WALK_DOOR"] >= timings["WALK_BOSS"], "WALK_DOOR >= WALK_BOSS")

; ═══════════════════════════════════════════
;  Default Coordinates Consistency
; ═══════════════════════════════════════════
t.Suite("Default Coordinates Consistency")

coords := GetDefaultCoords()

; All coordinates must be valid non-negative pairs
for key, pair in coords {
    t.AssertTrue(ValidateCoordPair(pair[1], pair[2]), key " has valid coordinates")
}

; AutoRaid button should be within the click area
area := GetDefaultClickArea()
t.Assert(coords["AutoRaid"][1] < area["x1"] || coords["AutoRaid"][1] > area["x2"]
    || coords["AutoRaid"][2] < area["y1"] || coords["AutoRaid"][2] > area["y2"],
    "AutoRaid button is outside click area (deliberate UI placement)")

; OkayBtn should be below the click area (it's a dialog button)
t.Assert(coords["OkayBtn"][2] > area["y2"], "OkayBtn is below click area (dialog)")

; ═══════════════════════════════════════════
;  Area Dimensions
; ═══════════════════════════════════════════
t.Suite("Area Dimensions")

clickArea := GetDefaultClickArea()
leverArea := GetDefaultClickLever()

; Click area dimensions
clickWidth := clickArea["x2"] - clickArea["x1"]
clickHeight := clickArea["y2"] - clickArea["y1"]
t.AssertEqual(clickWidth, 1113, "click area width is 1113px")
t.AssertEqual(clickHeight, 231, "click area height is 231px")

; Lever area dimensions
leverWidth := leverArea["x2"] - leverArea["x1"]
leverHeight := leverArea["y2"] - leverArea["y1"]
t.AssertEqual(leverWidth, 101, "lever area width is 101px")
t.AssertEqual(leverHeight, 69, "lever area height is 69px")

; Lever area with buffer dimensions
bufLeverWidth := leverWidth + 100  ; 50px buffer each side
bufLeverHeight := leverHeight + 100
t.Assert(bufLeverWidth < clickWidth, "buffered lever narrower than click area")
t.Assert(bufLeverHeight < clickHeight, "buffered lever shorter than click area")

; ═══════════════════════════════════════════
;  ValidateTiming Edge Cases
; ═══════════════════════════════════════════
t.Suite("ValidateTiming Edge Cases")

t.AssertTrue(ValidateTiming("3000"), "numeric string is valid")
t.AssertTrue(ValidateTiming("1"), "string '1' is valid")
t.AssertFalse(ValidateTiming("0"), "string '0' is invalid")
t.AssertFalse(ValidateTiming("-500"), "negative string is invalid")
t.AssertFalse(ValidateTiming("3.14"), "float string is invalid")
t.AssertFalse(ValidateTiming("12abc"), "mixed string is invalid")

; ═══════════════════════════════════════════
;  ValidateCoordPair Edge Cases
; ═══════════════════════════════════════════
t.Suite("ValidateCoordPair Edge Cases")

t.AssertTrue(ValidateCoordPair("100", "200"), "numeric strings are valid")
t.AssertTrue(ValidateCoordPair("0", "0"), "zero strings are valid")
t.AssertFalse(ValidateCoordPair("", ""), "empty strings are invalid")
t.AssertFalse(ValidateCoordPair("-10", "200"), "negative x string is invalid")

; ═══════════════════════════════════════════
;  ValidateArea Edge Cases
; ═══════════════════════════════════════════
t.Suite("ValidateArea Edge Cases")

; Minimal valid area (1px)
t.AssertTrue(ValidateArea(Map("x1", 0, "y1", 0, "x2", 1, "y2", 1)), "1px area is valid")

; Large valid area
t.AssertTrue(ValidateArea(Map("x1", 0, "y1", 0, "x2", 1920, "y2", 1080)), "full HD area is valid")

; Invalid: negative coordinates
t.AssertFalse(ValidateArea(Map("x1", -10, "y1", 0, "x2", 100, "y2", 100)), "negative x1 is invalid")

; ═══════════════════════════════════════════
;  CalculateCycleTime Realism
; ═══════════════════════════════════════════
t.Suite("CalculateCycleTime Realism")

timings := GetDefaultTimings()
cycleMs := CalculateCycleTime(
    timings["RAID_DOWNTIME"],
    timings["WALK_DOOR"],
    timings["WALK_BOSS"],
    timings["BOSS_KILL"],
    timings["AUTO_DELAY"],
    timings["LOADING_SCREEN"]
)

; Default cycle should be between 60-80 seconds
t.Assert(cycleMs > 60000, "default cycle > 60 seconds")
t.Assert(cycleMs < 80000, "default cycle < 80 seconds")

; Cycle time should be deterministic
cycleMs2 := CalculateCycleTime(
    timings["RAID_DOWNTIME"],
    timings["WALK_DOOR"],
    timings["WALK_BOSS"],
    timings["BOSS_KILL"],
    timings["AUTO_DELAY"],
    timings["LOADING_SCREEN"]
)
t.AssertEqual(cycleMs, cycleMs2, "cycle time is deterministic")

; ─────────────────────────────────────────
;  Report
; ─────────────────────────────────────────
allPassed := t.Report()
ExitApp(allPassed ? 0 : 1)
