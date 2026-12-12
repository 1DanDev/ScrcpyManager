#Requires AutoHotkey v2.0
#SingleInstance Force
#ErrorStdOut
Persistent()
CoordMode("Mouse", "Screen")
SetTitleMatchMode(1)

DragButton := ""
DragWindow := 0
DragStart := 0
StartX := 0
StartY := 0
WindowX := 0
WindowY := 0
WindowW := 0
WindowH := 0

SetTimer(RoundWindows, 1000)
if A_Args.Length >= 1
    FileAppend("READY " A_AhkVersion, A_Args[1], "UTF-8")

ScrcpyUnderMouse() {
    MouseGetPos(,, &hwnd)
    if !hwnd
        return 0
    try {
        root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
        if root
            hwnd := root
        title := WinGetTitle("ahk_id " hwnd)
        if WinGetProcessName("ahk_id " hwnd) = "scrcpy.exe" && IsManagedTitle(title)
            return hwnd
    } catch {
        return 0
    }
    return 0
}

IsManagedTitle(title) {
    return title = "RichiSoft Scrcpy" || InStr(title, "RichiSoft Scrcpy | ", true) = 1
}

RoundWindows() {
    for hwnd in WinGetList("RichiSoft Scrcpy ahk_exe scrcpy.exe") {
        try {
            if !IsManagedTitle(WinGetTitle("ahk_id " hwnd))
                continue
            preference := 3
            DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 33, "Int*", &preference, "UInt", 4, "Int")
        } catch {
            ; DWM rounding is optional.
        }
    }
}

BeginDrag(button) {
    global DragButton, DragWindow, DragStart, StartX, StartY, WindowX, WindowY, WindowW, WindowH
    if DragButton != ""
        return
    hwnd := ScrcpyUnderMouse()
    if !hwnd
        return
    try {
        if WinGetMinMax("ahk_id " hwnd) != 0
            return
        MouseGetPos(&StartX, &StartY)
        WinGetPos(&WindowX, &WindowY, &WindowW, &WindowH, "ahk_id " hwnd)
        if WindowW <= 0 || WindowH <= 0
            return
        DragWindow := hwnd
        DragStart := A_TickCount
        DragButton := button
        SetTimer(UpdateDrag, 15)
    } catch {
        EndDrag()
    }
}

UpdateDrag() {
    global DragButton, DragWindow, DragStart, StartX, StartY, WindowX, WindowY, WindowW, WindowH
    if DragButton = "" || A_TickCount - DragStart > 30000 {
        EndDrag()
        return
    }
    try {
        MouseGetPos(&mx, &my)
        dx := mx - StartX
        dy := my - StartY
        if DragButton = "LButton" {
            WinMove(WindowX + dx, WindowY + dy,,, "ahk_id " DragWindow)
        } else {
            delta := Abs(dx) >= Abs(dy * WindowW / WindowH) ? dx : dy * WindowW / WindowH
            width := Max(180, Round(WindowW + delta))
            WinMove(WindowX, WindowY, width, Round(width * WindowH / WindowW), "ahk_id " DragWindow)
        }
    } catch {
        EndDrag()
    }
}

EndDrag() {
    global DragButton, DragWindow
    SetTimer(UpdateDrag, 0)
    DragButton := ""
    DragWindow := 0
}

#HotIf ScrcpyUnderMouse() && DragButton = ""
!LButton::BeginDrag("LButton")
!RButton::BeginDrag("RButton")
#HotIf DragButton = "LButton"
*LButton Up::EndDrag()
#HotIf DragButton = "RButton"
*RButton Up::EndDrag()
#HotIf
