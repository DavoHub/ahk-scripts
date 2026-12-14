; Declare variables
SetTimer,TOOLTIP,1500
SetTimer,TOOLTIP,Off
TimeCapsToggle = 5
TimeOut = 30
global stringGlobal := ""



; Define hotstring, trigger via hold CapsLock for 1.5s or hold Right Click + Middle click
CapsLock::
~RButton & MButton::
	OldClipboard:= ClipboardAll ;Save existing clipboard.
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 10
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CBFF0000
		if (A_ThisHotkey = "CapsLock")
		{
			GetKeyState, state, CapsLock, P
			If state = U
				Break
		}

		Else If (A_ThisHotkey = "MButton")
		{
			GetKeyState, state, MButton, P
			If state = U
				Break
		}
	}
	Progress, Off
	If counter = %TimeOut%
	{
		;=CODE HERE (IF LOADING FINISHES)=;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
		msgbox, HELLO
	}




	Else If (counter > TimeCapsToggle)
	{		
		;=IF LOAD BAR DOESNT GO ALL THE WAY=;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
		msgbox, GOODBYE
		
	}


	;=IF BUTTON JUST PRESSED=;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	msgbox, Pressed


	if (stringGlobal){
		clipboard := stringGlobal
	} else {
		Clipboard := OldClipboard
	}
Return





; Close ToolTip
TOOLTIP:
	ToolTip,
	SetTimer,TOOLTIP,Off
Return