#Requires AutoHotkey v2.0
#Include ..\lib\RaidLogic.ahk
#Include TestFramework.ahk

; ─────────────────────────────────────────
;  Unit Tests for RaidLogic
; ─────────────────────────────────────────

t := TestRunner()

; ═══════════════════════════════════════════
;  IsInLeverZone Tests
; ═══════════════════════════════════════════
t.Suite("IsInLeverZone")

lever := GetDefaultClickLever()  ; x1=440, y1=511, x2=541, y2=580

; Points clearly inside the lever area (no buffer needed)
t.AssertTrue(IsInLeverZone(490, 550, lever), "center of lever zone is detected")
t.AssertTrue(IsInLeverZone(440, 511, lever), "top-left corner of lever is detected")
t.AssertTrue(IsInLeverZone(541, 580, lever), "bottom-right corner of lever is detected")

; Points inside the 50px buffer zone but outside the lever itself
t.AssertTrue(IsInLeverZone(395, 550, lever), "point in left buffer is detected")
t.AssertTrue(IsInLeverZone(590, 550, lever), "point in right buffer is detected")
t.AssertTrue(IsInLeverZone(490, 465, lever), "point in top buffer is detected")
t.AssertTrue(IsInLeverZone(490, 625, lever), "point in bottom buffer is detected")

; Points on the exact buffer boundary (should be included)
t.AssertTrue(IsInLeverZone(390, 550, lever), "point on left buffer boundary")
t.AssertTrue(IsInLeverZone(591, 550, lever), "point on right buffer boundary")
t.AssertTrue(IsInLeverZone(490, 461, lever), "point on top buffer boundary")
t.AssertTrue(IsInLeverZone(490, 630, lever), "point on bottom buffer boundary")

; Points clearly outside the buffer zone
t.AssertFalse(IsInLeverZone(100, 100, lever), "far top-left is safe")
t.AssertFalse(IsInLeverZone(800, 800, lever), "far bottom-right is safe")
t.AssertFalse(IsInLeverZone(389, 550, lever), "just outside left buffer is safe")
t.AssertFalse(IsInLeverZone(592, 550, lever), "just outside right buffer is safe")
t.AssertFalse(IsInLeverZone(490, 460, lever), "just outside top buffer is safe")
t.AssertFalse(IsInLeverZone(490, 631, lever), "just outside bottom buffer is safe")

; Custom buffer size
t.AssertTrue(IsInLeverZone(420, 550, lever, 25), "inside custom 25px buffer")
t.AssertFalse(IsInLeverZone(410, 550, lever, 25), "outside custom 25px buffer")

; Zero buffer (only the lever area itself)
t.AssertTrue(IsInLeverZone(490, 550, lever, 0), "center with zero buffer")
t.AssertFalse(IsInLeverZone(439, 550, lever, 0), "left edge -1 with zero buffer")

; ═══════════════════════════════════════════
;  IsInBounds Tests
; ═══════════════════════════════════════════
t.Suite("IsInBounds")

clickArea := GetDefaultClickArea()  ; x1=375, y1=314, x2=1488, y2=545

t.AssertTrue(IsInBounds(500, 400, clickArea), "center point is in bounds")
t.AssertTrue(IsInBounds(375, 314, clickArea), "top-left corner is in bounds")
t.AssertTrue(IsInBounds(1488, 545, clickArea), "bottom-right corner is in bounds")
t.AssertTrue(IsInBounds(375, 545, clickArea), "bottom-left corner is in bounds")
t.AssertTrue(IsInBounds(1488, 314, clickArea), "top-right corner is in bounds")

t.AssertFalse(IsInBounds(374, 400, clickArea), "left of bounds is out")
t.AssertFalse(IsInBounds(1489, 400, clickArea), "right of bounds is out")
t.AssertFalse(IsInBounds(500, 313, clickArea), "above bounds is out")
t.AssertFalse(IsInBounds(500, 546, clickArea), "below bounds is out")
t.AssertFalse(IsInBounds(0, 0, clickArea), "origin is out of bounds")

; ═══════════════════════════════════════════
;  ValidateTiming Tests
; ═══════════════════════════════════════════
t.Suite("ValidateTiming")

t.AssertTrue(ValidateTiming(3000), "positive integer is valid")
t.AssertTrue(ValidateTiming(1), "minimum positive is valid")
t.AssertTrue(ValidateTiming(100000), "large value is valid")

t.AssertFalse(ValidateTiming(0), "zero is invalid")
t.AssertFalse(ValidateTiming(-1), "negative is invalid")
t.AssertFalse(ValidateTiming("abc"), "non-numeric string is invalid")
t.AssertFalse(ValidateTiming(""), "empty string is invalid")

; ═══════════════════════════════════════════
;  ValidateCoordPair Tests
; ═══════════════════════════════════════════
t.Suite("ValidateCoordPair")

t.AssertTrue(ValidateCoordPair(296, 531), "typical coordinate is valid")
t.AssertTrue(ValidateCoordPair(0, 0), "origin is valid")
t.AssertTrue(ValidateCoordPair(1920, 1080), "large coords are valid")

t.AssertFalse(ValidateCoordPair(-1, 0), "negative x is invalid")
t.AssertFalse(ValidateCoordPair(0, -1), "negative y is invalid")
t.AssertFalse(ValidateCoordPair("a", 5), "non-numeric x is invalid")
t.AssertFalse(ValidateCoordPair(5, "b"), "non-numeric y is invalid")

; ═══════════════════════════════════════════
;  ValidateArea Tests
; ═══════════════════════════════════════════
t.Suite("ValidateArea")

t.AssertTrue(ValidateArea(Map("x1", 0, "y1", 0, "x2", 100, "y2", 100)), "normal area is valid")
t.AssertTrue(ValidateArea(Map("x1", 375, "y1", 314, "x2", 1488, "y2", 545)), "default click area is valid")

t.AssertFalse(ValidateArea(Map("x1", 100, "y1", 0, "x2", 50, "y2", 100)), "x1 > x2 is invalid")
t.AssertFalse(ValidateArea(Map("x1", 0, "y1", 100, "x2", 100, "y2", 50)), "y1 > y2 is invalid")
t.AssertFalse(ValidateArea(Map("x1", 100, "y1", 0, "x2", 100, "y2", 100)), "x1 == x2 is invalid")
t.AssertFalse(ValidateArea(Map("x1", 0, "y1", 100, "x2", 100, "y2", 100)), "y1 == y2 is invalid")
t.AssertFalse(ValidateArea(Map("x1", 0, "y1", 0, "x2", 100)), "missing y2 is invalid")
t.AssertFalse(ValidateArea(Map()), "empty map is invalid")

; ═══════════════════════════════════════════
;  GetDefaultTimings Tests
; ═══════════════════════════════════════════
t.Suite("GetDefaultTimings")

timings := GetDefaultTimings()

t.AssertEqual(timings["WALK_DOOR"], 3000, "WALK_DOOR default is 3000")
t.AssertEqual(timings["WALK_BOSS"], 2500, "WALK_BOSS default is 2500")
t.AssertEqual(timings["BOSS_KILL"], 25000, "BOSS_KILL default is 25000")
t.AssertEqual(timings["RAID_DOWNTIME"], 27000, "RAID_DOWNTIME default is 27000")
t.AssertEqual(timings["AUTO_DELAY"], 4000, "AUTO_DELAY default is 4000")
t.AssertEqual(timings["LOADING_SCREEN"], 4000, "LOADING_SCREEN default is 4000")

; ═══════════════════════════════════════════
;  GetDefaultCoords Tests
; ═══════════════════════════════════════════
t.Suite("GetDefaultCoords")

coords := GetDefaultCoords()

t.AssertEqual(coords["AutoRaid"][1], 296, "AutoRaid x default is 296")
t.AssertEqual(coords["AutoRaid"][2], 531, "AutoRaid y default is 531")
t.AssertEqual(coords["Lever2"][1], 558, "Lever2 x default is 558")
t.AssertEqual(coords["Lever2"][2], 511, "Lever2 y default is 511")
t.AssertEqual(coords["OkayBtn"][1], 734, "OkayBtn x default is 734")
t.AssertEqual(coords["OkayBtn"][2], 741, "OkayBtn y default is 741")

; ═══════════════════════════════════════════
;  GetDefaultClickArea Tests
; ═══════════════════════════════════════════
t.Suite("GetDefaultClickArea")

area := GetDefaultClickArea()
t.AssertEqual(area["x1"], 375, "click area x1 default is 375")
t.AssertEqual(area["y1"], 314, "click area y1 default is 314")
t.AssertEqual(area["x2"], 1488, "click area x2 default is 1488")
t.AssertEqual(area["y2"], 545, "click area y2 default is 545")
t.AssertTrue(ValidateArea(area), "default click area passes validation")

; ═══════════════════════════════════════════
;  GetDefaultClickLever Tests
; ═══════════════════════════════════════════
t.Suite("GetDefaultClickLever")

leverDef := GetDefaultClickLever()
t.AssertEqual(leverDef["x1"], 440, "lever x1 default is 440")
t.AssertEqual(leverDef["y1"], 511, "lever y1 default is 511")
t.AssertEqual(leverDef["x2"], 541, "lever x2 default is 541")
t.AssertEqual(leverDef["y2"], 580, "lever y2 default is 580")
t.AssertTrue(ValidateArea(leverDef), "default lever area passes validation")

; ═══════════════════════════════════════════
;  GenerateSafeClickPoint Tests
; ═══════════════════════════════════════════
t.Suite("GenerateSafeClickPoint")

safeArea := GetDefaultClickArea()
safeLever := GetDefaultClickLever()

; Run multiple iterations to test randomness stays in bounds
allSafe := true
allInBounds := true
loop 50 {
    pt := GenerateSafeClickPoint(safeArea, safeLever)
    if (pt == "") {
        allSafe := false
        break
    }
    if IsInLeverZone(pt[1], pt[2], safeLever)
        allSafe := false
    if !IsInBounds(pt[1], pt[2], safeArea)
        allInBounds := false
}
t.AssertTrue(allSafe, "50 random points all avoid lever zone")
t.AssertTrue(allInBounds, "50 random points all within click area bounds")

; Test with impossible area (entire area is lever zone) - should return ""
tinyArea := Map("x1", 480, "y1", 540, "x2", 500, "y2", 560)
impossibleResult := GenerateSafeClickPoint(tinyArea, safeLever, 50, 10)
t.AssertEqual(impossibleResult, "", "returns empty when no safe point exists")

; ═══════════════════════════════════════════
;  CalculateCycleTime Tests
; ═══════════════════════════════════════════
t.Suite("CalculateCycleTime")

; With default timings: 27000 + 1000 + 2100 + 3000 + 500 + 800 + 1000 + 2500 + 500 + 25000 + 4000 + 4000
expectedCycle := 27000 + 1000 + 2100 + 3000 + 500 + 800 + 1000 + 2500 + 500 + 25000 + 4000 + 4000
t.AssertEqual(CalculateCycleTime(27000, 3000, 2500, 25000, 4000, 4000), expectedCycle, "cycle time with defaults")

; Minimum values
t.AssertEqual(CalculateCycleTime(0, 0, 0, 0, 0, 0), 5400, "cycle time with all zeros (fixed overhead)")

; Custom values
t.AssertEqual(CalculateCycleTime(10000, 1000, 1000, 10000, 2000, 2000), 10000 + 1000 + 2100 + 1000 + 500 + 800 + 1000 + 1000 + 500 + 10000 + 2000 + 2000, "cycle time with custom values")

; ═══════════════════════════════════════════
;  Integration: Lever zone vs Click area overlap
; ═══════════════════════════════════════════
t.Suite("Integration: Lever/ClickArea overlap")

; Verify the lever zone (with buffer) is a subset of the click area
leverWithBuf := Map(
    "x1", safeLever["x1"] - 50,
    "y1", safeLever["y1"] - 50,
    "x2", safeLever["x2"] + 50,
    "y2", safeLever["y2"] + 50
)
t.AssertTrue(leverWithBuf["x1"] >= safeArea["x1"], "lever buffer left edge within click area")
t.AssertTrue(leverWithBuf["y1"] >= safeArea["y1"], "lever buffer top edge within click area")
t.AssertTrue(leverWithBuf["x2"] <= safeArea["x2"], "lever buffer right edge within click area")
t.AssertTrue(leverWithBuf["y2"] <= safeArea["y2"], "lever buffer bottom edge within click area")

; The click area is large enough to have safe zones outside the lever buffer
safeWidth := (safeArea["x2"] - safeArea["x1"]) - (leverWithBuf["x2"] - leverWithBuf["x1"])
t.Assert(safeWidth > 0, "click area wider than lever buffer zone")

; ─────────────────────────────────────────
;  Report
; ─────────────────────────────────────────
allPassed := t.Report()
ExitApp(allPassed ? 0 : 1)
