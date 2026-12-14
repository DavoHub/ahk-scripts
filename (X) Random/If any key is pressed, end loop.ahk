#InstallMouseHook
#InstallKeybdHook
 
!^+k::
Sleep 3000
Loop
{
If A_PriorKey != k
Break

Send {Enter}
Sleep 1000
Send {Enter}
Sleep 5000
}


Input, SingleKey, L1, {LControl}{RControl}{LAlt}{RAlt}{LShift}{RShift}{LWin}{RWin}{AppsKey}{F1}{F2}{F3}{F4}{F5}{F6}{F7}{F8}{F9}{F10}{F11}{F12}{Left}{Right}{Up}{Down}{Home}{End}{PgUp}{PgDn}{Del}{Ins}{BS}{Capslock}{Numlock}{PrintScreen}{Pause}
ExitApp
Return