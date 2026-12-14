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