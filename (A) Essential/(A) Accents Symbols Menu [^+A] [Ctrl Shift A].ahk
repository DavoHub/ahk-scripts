; ctrl+capslock to show text case change menu 
 
#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.
#SingleInstance Force
SetTitleMatchMode 2
SetBatchLines -1  ; Run the script at maximum speed.


 
GroupAdd All

Menu Case, Add, ÁCCENTS, CCase
Menu, Case, Default, ÁCCENTS   ;makes bold
Menu Case, Add				 
Menu Case, Add, á, CCase 
Menu Case, Add, é, CCase 
Menu Case, Add, í, CCase 
Menu Case, Add, ñ, CCase 		
Menu Case, Add, ó, CCase 
Menu Case, Add, ú, CCase 
Menu Case, Add
Menu Case, Add, ¿, CCase 
Menu Case, Add, ¡, CCase 
Menu Case, Add
;		
Menu More, Add, ², CCase 
Menu More, Add, θ, CCase 
Menu More, Add, π, CCase
Menu More, Add, ∞, CCase
Menu More, Add, √, CCase 

Menu More, Add, ÷, CCase
Menu More, Add, ±, CCase
Menu More, Add, ≠, CCase
Menu More, Add, ≈, CCase
Menu More, Add, Δ, CCase
Menu More, Add, umf, CCase
Menu More, Add, admin, CCase


Menu More, Add
Menu Case, Add, &More Options, :More



;
Menu Case, Add	


 

^+a::
;GetText(TempText)  ;check if text is selected
;If NOT ERRORLEVEL  ;if text is selected
   Menu Case, Show
Return



;btw TempText is just whats been selected/copied
;Exit 
;Exit to exit 


CopyClipboard()
{
    global ClipSaved := ""
    ClipSaved := ClipboardAll  ; save original clipboard contents
    Clipboard := ""  ; start off empty to allow ClipWait to detect when the text has arrived
    Send {Ctrl down}c{Ctrl up}
    Sleep 150
    ClipWait, 1.5, 1
    if ErrorLevel
    {
        MsgBox, 262208, AutoHotkey, Copy to clipboard failed.
        Clipboard := ClipSaved  ; restore the original clipboard contents
        ClipSaved := ""  ; clear the variable
        return
    }
}



CopyClipboardCLM()
{
    global ClipSaved
    WinGet, id, ID, A
    WinGetClass, class, ahk_id %id%
    if (class ~= "(Cabinet|Explore)WClass|Progman")
        Send {F2}
    Sleep 100
    CopyClipboard()
    if (ClipSaved != "")
        Clipboard := Clipboard
    else
        Exit
}

PasteClipboardCLM()
{
    global ClipSaved
    WinGet, id, ID, A
    WinGetClass, class, ahk_id %id%
    if (class ~= "(Cabinet|Explore)WClass|Progman")
        Send {F2}
    Send ^v
    Sleep 100
    Clipboard := ClipSaved
    ClipSaved := ""
    Exit
}



;;;;;;;;;;;;;;;;;; THE STUFF ;;;;;;;;;;;;;;;;;;;
 
CCase:
  Switch A_ThisMenuItem {

    Case "ÁCCENTS": {
	bak := ClipboardAll
	Clipboard = ``
	Send ^v
	Clipboard := bak
        exit
}

    Case "á":
      if GetKeyState("Shift", "P") {
         SendInput {Á}
         exit
         }
      else {
         SendInput {á}
         exit
           }

    Case "é":
      if GetKeyState("Shift", "P") {
         SendInput {É}
         exit
         }
      else {
         SendInput {é}
         exit
           }
  
    Case "í":
      if GetKeyState("Shift", "P") {
         SendInput {Í}
         exit
         }
      else {
         SendInput {í}
         exit
           }

    Case "ñ":
      if GetKeyState("Shift", "P") {
         SendInput {Ñ}
         exit
         }
      else {
         SendInput {ñ}
         exit
           }

    Case "ó":
      if GetKeyState("Shift", "P") {
         SendInput {Ó}
         exit
         }
      else {
         SendInput {ó}
         exit
           }  

    Case "ú":
      if GetKeyState("Shift", "P") {
         SendInput {Ú}
         exit
         }
      else {
         SendInput {ú}
         exit
           }

    Case "¿":
      if GetKeyState("Shift", "P") {
         SendInput {¿}
         exit
         }
      else {
         SendInput {¿}
         exit
           }

    Case "¡":
      if GetKeyState("Shift", "P") {
         SendInput {¡}
         exit
         }
      else {
         SendInput {¡}
         exit
           }


;-----More Options--------------------------


    Case "²":
      SendInput {²}
      exit

    Case "θ":
      SendInput {θ}
      exit

    Case "π":
      SendInput {π}
      exit

    Case "∞":
      SendInput {∞}
      exit

    Case "√":
      SendInput {√}
      exit



    Case "÷":
      SendInput {÷}
      exit

    Case "±":
      SendInput {±}
      exit

    Case "÷":
      SendInput {÷}
      exit

    Case "√":
      SendInput {√}
      exit

    Case "≈":
      SendInput {≈}
      exit

    Case "Δ":
      SendInput {Δ}
      exit



    Case "umf": {
      bak := ClipboardAll
	Clipboard = ಠ,_｣ಠ
	Send ^v
	Clipboard := bak
        exit
	}



    Case "admin": {
      bak := ClipboardAll

	Clipboard = admin

	Send ^v
	Clipboard := bak
        exit
	}




;need this at end lol
}

