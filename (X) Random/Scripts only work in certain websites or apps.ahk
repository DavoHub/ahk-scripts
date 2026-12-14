SetTitleMatchMode 2

#If WinActive("- YouTube ahk_exe Chrome.exe")
F1::MsgBox % "This will only work when YouTube is open in Chrome!"
#If WinActive("Diet Log - Google Sheets ahk_exe Chrome.exe")
F1::MsgBox % "This will only work work when ... you get it"
#If ;Close off the #If block so as not to affect further hotkeys