#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}


#IfWinNotActive, ahk_exe resolve.exe

; Always onTop
^SPACE:: Winset, Alwaysontop, , A   ;ctrl + space
Return

#IfWinNotActive

