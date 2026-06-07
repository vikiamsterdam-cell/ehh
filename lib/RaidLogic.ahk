#Requires AutoHotkey v2.0

; ─────────────────────────────────────────
;  Extracted logic functions for testability
; ─────────────────────────────────────────

; Returns true if the point (x, y) falls within the lever buffer zone.
; The buffer zone is the lever area expanded by `buffer` pixels on each side.
IsInLeverZone(x, y, leverArea, buffer := 50) {
    bufX1 := leverArea["x1"] - buffer
    bufX2 := leverArea["x2"] + buffer
    bufY1 := leverArea["y1"] - buffer
    bufY2 := leverArea["y2"] + buffer
    return (x >= bufX1 && x <= bufX2 && y >= bufY1 && y <= bufY2)
}

; Returns true if a point is within the given rectangular bounds.
IsInBounds(x, y, area) {
    return (x >= area["x1"] && x <= area["x2"] && y >= area["y1"] && y <= area["y2"])
}

; Validates that timing values are positive integers.
ValidateTiming(value) {
    if !IsInteger(value)
        return false
    return Integer(value) > 0
}

; Validates coordinate pair (must be positive integers).
ValidateCoordPair(x, y) {
    if !IsInteger(x) || !IsInteger(y)
        return false
    return Integer(x) >= 0 && Integer(y) >= 0
}

; Validates a rectangular area (x1 < x2, y1 < y2, all non-negative).
ValidateArea(area) {
    if !area.Has("x1") || !area.Has("y1") || !area.Has("x2") || !area.Has("y2")
        return false
    if !IsInteger(area["x1"]) || !IsInteger(area["y1"]) || !IsInteger(area["x2"]) || !IsInteger(area["y2"])
        return false
    return (Integer(area["x1"]) < Integer(area["x2"])) && (Integer(area["y1"]) < Integer(area["y2"]))
}

; Returns the default timing configuration as a Map.
GetDefaultTimings() {
    return Map(
        "WALK_DOOR",      3000,
        "WALK_BOSS",      2500,
        "BOSS_KILL",      25000,
        "RAID_DOWNTIME",  27000,
        "AUTO_DELAY",     4000,
        "LOADING_SCREEN", 4000
    )
}

; Returns the default coordinate configuration as a Map.
GetDefaultCoords() {
    return Map(
        "AutoRaid",  [296, 531],
        "Lever2",    [558, 511],
        "OkayBtn",   [734, 741]
    )
}

; Returns the default click area bounds.
GetDefaultClickArea() {
    return Map("x1", 375, "y1", 314, "x2", 1488, "y2", 545)
}

; Returns the default lever click area bounds.
GetDefaultClickLever() {
    return Map("x1", 440, "y1", 511, "x2", 541, "y2", 580)
}

; Generates a random point within the click area that is NOT in the lever zone.
; Returns [x, y] or "" if no valid point found after maxAttempts.
GenerateSafeClickPoint(clickArea, leverArea, buffer := 50, maxAttempts := 100) {
    loop maxAttempts {
        randX := Random(clickArea["x1"], clickArea["x2"])
        randY := Random(clickArea["y1"], clickArea["y2"])
        if !IsInLeverZone(randX, randY, leverArea, buffer)
            return [randX, randY]
    }
    return ""
}

; Calculates the total cycle time for one raid loop iteration (in ms).
CalculateCycleTime(raidDowntime, walkDoor, walkBoss, bossKill, autoDelay, loadingScreen) {
    return raidDowntime + 1000 + 2100 + walkDoor + 500 + 800 + 1000 + walkBoss + 500 + bossKill + autoDelay + loadingScreen
}
