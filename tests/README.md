# Unit Tests for RaidBot v2

## Coverage Analysis

The original `RaidBot_v2.ahk` had **0% test coverage** — no tests existed.

### Modules Identified (by function/responsibility)

| Module | Functions | Previous Coverage | New Coverage |
|--------|-----------|-------------------|--------------|
| Lever Zone Avoidance | `runRaidLoop` (exclusion logic) | 0% | ✓ Tested via `IsInLeverZone` |
| Click Bounds | random click generation | 0% | ✓ Tested via `IsInBounds`, `GenerateSafeClickPoint` |
| Settings Validation | `ApplySettings` input parsing | 0% | ✓ Tested via `ValidateTiming`, `ValidateCoordPair`, `ValidateArea` |
| Default Configuration | `ResetDefaults` | 0% | ✓ Tested via `GetDefault*` functions |
| Cycle Timing | loop timing calculation | 0% | ✓ Tested via `CalculateCycleTime` |
| GUI rendering | GUI setup code | 0% | Not tested (side-effect heavy, requires AHK runtime) |
| Input simulation | `clickSpot`, key sends | 0% | Not tested (requires Windows + active window) |

### Approach

The core algorithms were extracted into `lib/RaidLogic.ahk` as pure functions that can be
tested without GUI or input simulation dependencies. The tests validate:

1. **Lever zone avoidance** — the most critical algorithm ensuring clicks don't hit the lever
2. **Bounds checking** — coordinate validation for click areas
3. **Input validation** — ensuring user-entered settings are valid before use
4. **Configuration defaults** — verifying default values match expected game parameters
5. **Cycle time calculation** — ensuring the raid loop timing is predictable

## Running Tests

Requires **AutoHotkey v2.0** on Windows:

```
AutoHotkey.exe tests\test_raid_logic.ahk
AutoHotkey.exe tests\test_settings.ahk
```

Both scripts exit with code 0 on success, 1 on failure.
