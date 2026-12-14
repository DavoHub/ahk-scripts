!/::
    KeyWait, LAlt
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
Gui, HoldKeys:Submit
		

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;ACTUAL SCRIPT  \/\/\/
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



		Loop 
		{
			Send % KeysToHold
			Sleep 100
		}

		Return


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;ACTUAL SCRIPT /\/\/\
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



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