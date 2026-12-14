; (!)(A) ShiftCaps - AltTab.ahk ;

#SingleInstance force
if !InStr(A_AhkPath, "_UIA.exe") {
	newPath := RegExReplace(A_AhkPath, "\.exe", "U" (32 << A_Is64bitOS) "_UIA.exe")
	Run % StrReplace(DllCall("Kernel32\GetCommandLine", "Str"), A_AhkPath, newPath)
	ExitApp
}






Lshift & capslock::Alttab


#If WinExist("Task Switching ahk_exe explorer.exe")
a::Left
q::Left


#If















;3/10/23
;Lctrl & capslock::AltTab


;old
;Lshift & capslock::Alttab
