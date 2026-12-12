#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent()
CoordMode("Mouse", "Screen")
SetTimer(RoundWindows, 1000)
RoundWindows() {
    for hwnd in WinGetList("RichiSoft Scrcpy ahk_exe scrcpy.exe") {
        if WinGetTitle("ahk_id " hwnd) != "RichiSoft Scrcpy"
            continue
        try DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", hwnd, "UInt", 33, "Int*", 3, "UInt", 4, "Int")
    }
}
IsScrcpy() {
    MouseGetPos(,, &hwnd)
    try return WinGetProcessName("ahk_id " hwnd) = "scrcpy.exe" && WinGetTitle("ahk_id " hwnd) = "RichiSoft Scrcpy"
    catch
        return false
}
#HotIf IsScrcpy()
<!LButton::{
    MouseGetPos(&mx, &my, &hwnd)
    WinGetPos(&wx, &wy,,, "ahk_id " hwnd)
    while GetKeyState("LButton", "P") {
        MouseGetPos(&nx, &ny)
        try WinMove(wx+nx-mx, wy+ny-my,,, "ahk_id " hwnd)
        Sleep(15)
    }
}
<!RButton::{
    MouseGetPos(&mx, &my, &hwnd)
    WinGetPos(&wx, &wy, &ww, &wh, "ahk_id " hwnd)
    if wh = 0
        return
    while GetKeyState("RButton", "P") {
        MouseGetPos(&nx, &ny)
        width := Max(180, ww+nx-mx)
        try WinMove(wx, wy, width, Round(width*wh/ww), "ahk_id " hwnd)
        Sleep(15)
    }
}
#HotIf
