; AHK v1 - Overlay Brightness Controls
#NoEnv
#SingleInstance Force
#InstallKeybdHook
SetBatchLines, -1

alpha := 128
isVisible := false

defaultColor := "000000"
overlayColor := defaultColor

dHeld := false
chordUsed := false

; Click-through overlay
Gui, +AlwaysOnTop -Caption +ToolWindow +E0x20 +HwndOverlayHwnd
Gui, Color, %overlayColor%
return


; Tap Alt+D:
; Toggle overlay when D is released.
;
; Hold Alt+D:
; S = darker
; F = brighter
; E = toggle red
; C = toggle orange/yellow

$!d::
    ; Prevent D auto-repeat
    if (dHeld)
        return

    dHeld := true
    chordUsed := false

    ; Wait until D is physically released
    KeyWait, d

    ; Toggle overlay only if no secondary key was used
    if (!chordUsed)
        Gosub, ToggleOverlay

    dHeld := false
return


#If GetKeyState("Alt", "P") && GetKeyState("d", "P")

; Make darker
*s::
    chordUsed := true

    alpha += 15
    if (alpha > 240)
        alpha := 240

    Gosub, ApplyOverlay
return


; Make brighter
*f::
    chordUsed := true

    alpha -= 15
    if (alpha < 15)
        alpha := 15

    Gosub, ApplyOverlay
return


; Toggle red
*e::
    chordUsed := true

    if (overlayColor = "FF0000")
        overlayColor := defaultColor
    else
        overlayColor := "FF0000"

    Gosub, ApplyOverlay
return


; Toggle orange/yellow
*c::
    chordUsed := true

    if (overlayColor = "FFA500")
        overlayColor := defaultColor
    else
        overlayColor := "FFA500"

    Gosub, ApplyOverlay
return

#If


ToggleOverlay:
    isVisible := !isVisible

    if (isVisible) {
        Gui, Show, x0 y0 w%A_ScreenWidth% h%A_ScreenHeight% NoActivate
        Gosub, ApplyOverlay
    } else {
        Gui, Hide
    }
return


ApplyOverlay:
    Gui, Color, %overlayColor%

    if (isVisible) {
        WinSet, Transparent, %alpha%, ahk_id %OverlayHwnd%
        WinSet, Redraw,, ahk_id %OverlayHwnd%
    }
return


Esc::ExitApp