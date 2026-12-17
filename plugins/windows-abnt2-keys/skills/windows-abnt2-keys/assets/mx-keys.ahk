#Requires AutoHotkey v2.0
#SingleInstance Off
KeyHistory(0)
ListLines(false)
; No startup registration, device capture, clipboard access, or disk logging.
mode := A_Args.Length ? A_Args[1] : "--help"
modifier := A_Args.Length > 1 ? A_Args[2] : ""
if mode = "--help" {
    FileAppend("Usage: mx-keys.ahk --check | --test AltGr | --notepad AltGr | --global AltGr`nAlternative modifier: CapsLock or F13..F24. Exit via tray menu or close test window.`n", "*")
    ExitApp()
}
if mode = "--check" {
    for pair in [["SC010", false, "/"], ["SC011", false, "?"], ["SC02C", false, "\"], ["SC02C", true, "|"], ["SC035", false, "/"], ["SC035", true, "?"]] {
        if Symbol(pair[1], pair[2]) != pair[3]
            throw Error("Rule mismatch")
    }
    ; Exercise dynamic registration against a window that never exists.
    HotIf((*) => false)
    for scan in ["SC010", "SC011", "SC02C", "SC035"]
        Hotkey("CapsLock & " scan, Emit.Bind(scan))
    RegisterAltGr()
    RegisterWordDelete()
    HotIf()
    FileAppend("PASS: six symbol rules, AltGr, CapsLock and Win+Backspace; dynamic hotkeys registered in always-false scope. No keys sent.`n", "*")
    ExitApp()
}
if !(mode = "--test" || mode = "--notepad" || mode = "--global")
    Reject("Unknown mode")
if !(modifier = "AltGr" || modifier = "CapsLock" || RegExMatch(modifier, "^F(1[3-9]|2[0-4])$"))
    Reject("Choose AltGr, CapsLock or F13..F24.")
layoutId := RegRead("HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\00010416", "Layout Id")
expectedLayout := ((0xF000 | Integer("0x" layoutId)) << 16) | 0x0416
if mode = "--global" {
    if modifier != "AltGr"
        Reject("Global mode requires AltGr")
    ; Hold the handle for the process lifetime. Windows closes it on exit.
    instance := DllCall("CreateMutexW", "Ptr", 0, "Int", 0, "Str", "Local\MXKeysABNT2GlobalAltGr", "Ptr")
    if !instance || A_LastError = 183
        Reject("Cannot start a second global instance")
    A_IconTip := "MX Keys - AltGr global (ABNT2)"
}
scopeHwnd := 0
if mode = "--test" {
    testWindow := Gui(, "MX Keys - isolated manual test")
    testWindow.AddText("w650", "Select ABNT2 using Windows input selector. Test native characters first.`nModifier: " modifier ". Q=/ W=? Z=\ Shift+Z=| slash=/ Shift+slash=?`nWin+Backspace = Ctrl+Backspace (AltGr mode). Only this window is affected. Close to stop. No text is saved.")
    testWindow.AddEdit("w650 r12")
    testWindow.OnEvent("Close", (*) => ExitApp())
    scopeHwnd := testWindow.Hwnd
    testWindow.Show()
}
HotIf(Allowed)
if modifier = "AltGr"
    RegisterAltGr()
else {
    for scan in ["SC010", "SC011", "SC02C", "SC035"]
        Hotkey(modifier " & " scan, Emit.Bind(scan))
}
; A custom combination consumes the prefix. Restore CapsLock on a solo release.
if modifier = "CapsLock"
    Hotkey("CapsLock", (*) => SetCapsLockState(!GetKeyState("CapsLock", "T")))
HotIf()
if modifier = "AltGr" {
    HotIf(WordAllowed)
    RegisterWordDelete()
    HotIf()
}
Persistent()

RegisterWordDelete() {
    Hotkey("$#Backspace", DeleteWord)
}
WordAllowed(*) {
    return Allowed("word")
}
DeleteWord(*) {
    if WordAllowed()
        SendInput("^{Backspace}")
}

; ABNT2 can synthesize LCtrl with RAlt. Leave native AltGr+Q/W untouched.
RegisterAltGr() {
    for prefix in ["<^>!", ">!"] {
        for scan in ["SC02C", "SC035"] {
            Hotkey(prefix scan, EmitAltGr.Bind(scan, false))
            Hotkey("+" prefix scan, EmitAltGr.Bind(scan, true))
        }
    }
}
EmitAltGr(scan, shifted, *) {
    if Allowed()
        SendText(Symbol(scan, shifted))
}

Allowed(action := "") {
    global mode, scopeHwnd, expectedLayout, modifier
    hwnd := mode = "--global" ? WinExist("A") : WinActive(mode = "--test" ? "ahk_id " scopeHwnd : "ahk_exe notepad.exe")
    if !hwnd
        return false
    blocked := modifier = "AltGr" ? ["LAlt", "RCtrl", "LWin", "RWin"] : ["Ctrl", "Alt", "LWin", "RWin"]
    if action = "word"
        blocked := ["Ctrl", "Alt", "Shift"]
    for key in blocked
        if GetKeyState(key, "P")
            return false
    thread := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    return (DllCall("GetKeyboardLayout", "UInt", thread, "UPtr") & 0xFFFFFFFF) = expectedLayout
}
Symbol(scan, shifted) {
    switch scan {
        case "SC010": return "/"
        case "SC011": return "?"
        case "SC02C": return shifted ? "|" : "\"
        case "SC035": return shifted ? "?" : "/"
        default: throw Error("Unknown scan code")
    }
}
Emit(scan, *) {
    ; Recheck focus immediately before sending, in addition to HotIf.
    if Allowed()
        SendText(Symbol(scan, GetKeyState("Shift", "P")))
}


Reject(message) {
    FileAppend(message Chr(10), "**")
    ExitApp(2)
}
