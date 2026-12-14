;(A)(R) Roblox Irl
;Double Tap = or \ key, any keys that are being held down will now be held down automatically (doesnt work for shift, ctrl, modifier keys)
;Ctrl /, Prompts user asking to input keys to | hold down (works with shift, ctrl, etc)
;Alt /, Prompt the user asking to input keys to | press over and over again
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;; (A)(R) Roblox Irl Double Tap [other Slash key] ;;;;;;;;;;;;;;;;; 
$\::
    KeyWait \, T.2             ;wait for \ to be released within 200 ms
    If !ErrorLevel              
        KeyWait \, D T.2       ;wait for \ to be held down again within 200 ms
        If !ErrorLevel          
            CheckKeysToHold()
    If ErrorLevel              ;if \ was not double tapped
        Send \
Return

CheckKeysToHold()
{
KeysToWait := []
HoldKeys := ""

While GetKeyState("\", "P")
{
    Loop 0xFF ;loop 256 in hex
    {
        KeyList := "VK" Format("{:02X}", 0x100 - A_Index) ;list vk keys
        Key := GetKeyname(KeyList)                        ;get name of vk key
        If !Key or (Key = "\")                            ;ignore empty keys or \
            continue
        If GetKeyState(Key, "P") && !InStr(HoldKeys, "{ " Key "  Down }") ; if a key is pressed and is not in %holdkeys%
        {
            KeysToWait.Push(Key)                 ; array of keys to wait for
            HoldKeys .= "{ " Key "  Down }"      ; concatenate keys to hold down
        }
    }
}
for i, v in KeysToWait
    KeyWait %v%          ;wait for all keys to be released before holding it down
Send %HoldKeys%          ;send keys to hold down
Input UserInput, L1 V    ;wait for any input
if (ErrorLevel = "Max")
for i, v in KeysToWait
Send {%v% up}            ;release keys that were down
}
return




;;;;;;;;;;;;;;;;; [Ctrl Slash Prompt] ;;;;;;;;;;;;;;;;;
^/::
    KeyWait, LCtrl
    KeyWait, 1
    global KeysToHold := ""
    Gui, HoldKeys:New, +hwndHoldKeysHwnd +AlwaysOnTop
    Gui, HoldKeys:Add, Text,, Enter keys to hold
    Gui, HoldKeys:Add, Edit, w500 hwndEditHwnd
    Gui, HoldKeys:Add, Button, Default w80, OK
    Gui, HoldKeys:Show
    DllCall("HideCaret", "Ptr", EditHwnd)
    InputHook := InputHook()
    InputHook.KeyOpt("{All}", "+NS")
    InputHook.KeyOpt("{Enter}{NumpadEnter}", "+EV")
    InputHook.KeyOpt("{Esc}", "+EV")
    InputHook.OnKeyDown := Func("HoldKeysDown")
    InputHook.Start()

    WinWaitNotActive, ahk_id %HoldKeysHwnd%
    Gui, HoldKeys:Destroy
    InputHook.Stop()
Return

HoldKeysGuiEscape:
    Gui, HoldKeys:Destroy
Return

HoldKeysButtonOK:
    Gui, HoldKeys:SubMit
    if !KeysToHold
        return
    Send % StrReplace(KeysToHold, "}", " Down}")
    KeyWaitAny()
    Send % StrReplace(KeysToHold, "}", " Up}")
Return

HoldKeysDown(ih, vk, sc)
{
    key := "{" GetKeyName(Format("vk{:x}", vk)) "}"
    global KeysToHold .= Key
    GuiControl, HoldKeys:, Edit1, % KeysToHold
    ih.KeyOpt(Key, "-N")
}

KeyWaitAny(Options:="")
{
    ih := InputHook(Options)
    if !InStr(Options, "V")
        ih.VisibleNonText := false
    ih.KeyOpt("{All}", "E")  ; End
    ih.Start()
    ErrorLevel := ih.Wait()  ; Store EndReason in ErrorLevel
    return ih.EndKey  ; Return the key name
}
return




;;;;;;;;;;;;;;;;; [Alt Slash Prompt] (press over and over) ;;;;;;;;;;;;;;;;; 
$!/::
    KeyWait, Alt
    KeyWait, /
    global KeysToRepeat := ""
    global KeysToRepeatDelay := 100
    Gui, RepeatKeysGui:New, +hwndRepeatKeysGuiHwnd +AlwaysOnTop
    Gui, RepeatKeysGui:Add, Text,, Enter keys to repeat
    Gui, RepeatKeysGui:Add, Edit, w500 hwndEditHwnd
    Gui, RepeatKeysGui:Add, Button, Default w80, OK
    Gui, RepeatKeysGui:Show
    DllCall("HideCaret", "Ptr", EditHwnd)
    InputHook := InputHook()
    InputHook.KeyOpt("{All}", "+NS")
    InputHook.KeyOpt("{Enter}{NumpadEnter}", "+EV")
    InputHook.KeyOpt("{Esc}", "+EV")
    InputHook.OnKeyDown := Func("RepeatKeysInputHookOnKeyDown")
    InputHook.Start()

    WinWaitNotActive, ahk_id %RepeatKeysGuiHwnd%
    Gui, RepeatKeysGui:Destroy
    InputHook.Stop()
Return

RepeatKeysGuiGuiEscape:
    Gui, RepeatKeysGui:Destroy
Return

RepeatKeysGuiButtonOK:
    Gui, RepeatKeysGui:SubMit
    if !KeysToRepeat
        return
    Sleep 100
    Loop {
        Send % KeysToRepeat
        Sleep % KeysToRepeatDelay
    } Until (A_TimeIdleKeyboard < 100)
Return

RepeatKeysInputHookOnKeyDown(ih, vk, sc)
{
    key := "{" GetKeyName(Format("vk{:x}", vk)) "}"
    global KeysToRepeat .= Key
    GuiControl, RepeatKeysGui:, Edit1, % KeysToRepeat
    ih.KeyOpt(Key, "-N")
}
return



