#SingleInstance Force
CustomColor := "334AA5"
Gui  +AlwaysOnTop +ToolWindow
Gui, Color, %CustomColor%
Gui, Font, cWhite
Gui, Font, s28
Gui, Add, Text, section, Choose which script to use:
Gui, Font, s15
Gui, Add, Button, x48 y105 w10 gOpenAccounts, Open Accounts
Gui, Add, Button, x175 y105 w10 gHomey, Homey
Gui, Add, Button, x285 y105 w10 gCloseProcess, Close Process
WinSet, TransColor, %CustomColor% 150
Gui, Show, x600 y3 NoActivate
return

OpenAccounts:
	Run, %A_ScriptDir%/Entrar contas.ahk
return

Homey:
	Run, %A_ScriptDir%/Homey.ahk
return

CloseProcess:
	Run, %A_ScriptDir%/Close Process.ahk
return