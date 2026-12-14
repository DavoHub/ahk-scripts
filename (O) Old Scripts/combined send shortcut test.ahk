#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


SetKeyDelay 50,50

#+space::
;        Send, {^space}	;ontop
        sleep 300
	Send, {#space}	;clickthrough
	sleep 300
	Send, {!^space}	;seethrough
	sleep 300

return

#Include (A) Always Ontop [Ctrl Space].ahk
#Include (A) Clickthrough Window [#space].ahk
#Include (A) Window Transparency [Alt Left Right].ahk