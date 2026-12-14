; DimScreen - AutoHotkey v1.1
; Alt+D, release Alt while holding D, then S=brighter / F=darker.
; Releasing D ends the shortcut. All Ctrl hotkeys have been removed.

#NoEnv
#SingleInstance Force
#InstallKeybdHook
SetBatchLines, -1

appName := "DimScreen"
iniFile := A_ScriptDir . "\DimScreen.ini"
chordActive := false

IniRead, dimming, %iniFile%, Settings, dimming, 5
if dimming is not number
    dimming := 5
dimming := Floor(dimming)
if (dimming < 0)
    dimming := 0
if (dimming > 9)
    dimming := 9

; Cover the entire virtual desktop, including additional monitors.
SysGet, screenX, 76
SysGet, screenY, 77
SysGet, screenW, 78
SysGet, screenH, 79

Gui, Dim:New, +AlwaysOnTop -Caption +ToolWindow +E0x20 -DPIScale +HwndoverlayHwnd
Gui, Dim:Color, 000000
Gui, Dim:Show, % "NA x" screenX " y" screenY " w" screenW " h" screenH, DimScreen Overlay

; Make the black overlay partially transparent AND mouse-click-through.
opacity := Round(dimming * 255 / 10)
WinSet, Transparent, %opacity%, ahk_id %overlayHwnd%
WinSet, ExStyle, +0x20, ahk_id %overlayHwnd%

Menu, Tray, NoStandard
Menu, Tray, Add, &DimScreen, About
Menu, Tray, Default, &DimScreen
Menu, Tray, Add
Loop, 10
{
    percent := (A_Index - 1) * 10
    item := "&" . percent . "%"
    Menu, Tray, Add, %item%, TrayLevel
}
Menu, Tray, Add
Menu, Tray, Add, &Exit, ExitDimScreen
Menu, Tray, Tip, DimScreen
currentItem := "&" . (dimming * 10) . "%"
Menu, Tray, Check, %currentItem%
return

; Start the chord only when Alt+D is pressed.
!d::
    chordActive := true
return

; Releasing D cancels the chord, so normal D+S / D+F does nothing.
~*d Up::
    chordActive := false
return

; Suppress D key-repeat while the special chord is active.
#If (chordActive)
*d::return

; S/F work only after Alt+D, while D is held and Alt is released.
#If (chordActive && GetKeyState("d", "P") && !GetKeyState("Alt", "P"))
*s::
    ChangeDimming(dimming - 1)  ; Less black overlay = brighter.
    KeyWait, s                 ; One adjustment per key press.
return

*f::
    ChangeDimming(dimming + 1)  ; More black overlay = darker.
    KeyWait, f
return
#If

TrayLevel:
    chosenPercent := RegExReplace(A_ThisMenuItem, "\D")
    ChangeDimming(Floor(chosenPercent / 10))
return

About:
    MsgBox, 64, DimScreen, Hold Alt and press D. Release Alt but keep holding D.`nPress S repeatedly to brighten or F repeatedly to darken.`nRelease D to finish.`n`nThe screen stays clickable.
return

ExitDimScreen:
    ExitApp
return

ChangeDimming(newLevel)
{
    global dimming, overlayHwnd, iniFile

    if (newLevel < 0)
        newLevel := 0
    if (newLevel > 9)
        newLevel := 9

    oldItem := "&" . (dimming * 10) . "%"
    Menu, Tray, UnCheck, %oldItem%

    dimming := newLevel
    opacity := Round(dimming * 255 / 10)
    WinSet, Transparent, %opacity%, ahk_id %overlayHwnd%

    newItem := "&" . (dimming * 10) . "%"
    Menu, Tray, Check, %newItem%
    IniWrite, %dimming%, %iniFile%, Settings, dimming
}
