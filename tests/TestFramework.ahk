#Requires AutoHotkey v2.0

; ─────────────────────────────────────────
;  Lightweight Unit Test Framework for AHK v2
; ─────────────────────────────────────────

class TestRunner {
    __New() {
        this.passed := 0
        this.failed := 0
        this.errors := []
        this.currentSuite := ""
    }

    Suite(name) {
        this.currentSuite := name
        FileAppend("`n=== " name " ===`n", "*")
    }

    Assert(condition, description := "") {
        if (condition) {
            this.passed++
            FileAppend("  PASS: " description "`n", "*")
        } else {
            this.failed++
            errMsg := this.currentSuite " > " description
            this.errors.Push(errMsg)
            FileAppend("  FAIL: " description "`n", "*")
        }
    }

    AssertEqual(actual, expected, description := "") {
        if (actual == expected) {
            this.passed++
            FileAppend("  PASS: " description "`n", "*")
        } else {
            this.failed++
            errMsg := this.currentSuite " > " description " (expected: " expected ", got: " actual ")"
            this.errors.Push(errMsg)
            FileAppend("  FAIL: " description " (expected: " expected ", got: " actual ")`n", "*")
        }
    }

    AssertNotEqual(actual, notExpected, description := "") {
        if (actual != notExpected) {
            this.passed++
            FileAppend("  PASS: " description "`n", "*")
        } else {
            this.failed++
            errMsg := this.currentSuite " > " description " (should not be: " notExpected ")"
            this.errors.Push(errMsg)
            FileAppend("  FAIL: " description " (should not be: " notExpected ")`n", "*")
        }
    }

    AssertTrue(value, description := "") {
        this.Assert(value == true, description)
    }

    AssertFalse(value, description := "") {
        this.Assert(value == false, description)
    }

    Report() {
        total := this.passed + this.failed
        FileAppend("`n─────────────────────────────────`n", "*")
        FileAppend("Results: " this.passed "/" total " passed, " this.failed " failed`n", "*")
        if (this.errors.Length > 0) {
            FileAppend("`nFailures:`n", "*")
            for err in this.errors
                FileAppend("  - " err "`n", "*")
        }
        FileAppend("─────────────────────────────────`n", "*")
        return this.failed == 0
    }
}
