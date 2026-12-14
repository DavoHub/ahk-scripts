
;;;;;;; DARK MODE ;;;;;;; Change the values below to change the color of the menu.


MenuDark()

; 0=Default  1=AllowDark  2=ForceDark  3=ForceLight  4=Max

MenuDark(Dark:=2) {      ;<=--------------------------------------------------------------<=CHANGE THIS VALUE TO CHANGE COLOR
    ;https://stackoverflow.com/a/58547831/894589
    static uxtheme := DllCall("GetModuleHandle", "str", "uxtheme", "ptr")
    static SetPreferredAppMode := DllCall("GetProcAddress", "ptr", uxtheme, "ptr", 135, "ptr")
    static FlushMenuThemes := DllCall("GetProcAddress", "ptr", uxtheme, "ptr", 136, "ptr")

    DllCall(SetPreferredAppMode, "int", Dark) ; 0=Default  1=AllowDark  2=ForceDark  3=ForceLight  4=Max
    DllCall(FlushMenuThemes)
}









; ctrl+capslock to show text case change menu 
;huge credit to u/S3rLoG. A lot of this script is copied code from his original capslock menu
 
#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.
; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.
#SingleInstance Force
SetTitleMatchMode 2
SetBatchLines -1  ; Run the script at maximum speed.


 
GroupAdd All

Menu Case, Add, CAPSLOCK MENU, CCase
Menu, Case, Default, CAPSLOCK MENU   ;makes bold
Menu Case, Add		 
Menu Case, Add, &UPPERCASE, CCase          ;& symbol makes pressing U activate this option
Menu Case, Add, &lowercase, CCase 
Menu Case, Add, &Title Case, CCase 
Menu Case, Add, &Sentence case, CCase 
Menu Case, Add				
Menu Case, Add, ″...″   &Q, CCase 
Menu Case, Add, '...'    &W, CCase 
Menu Case, Add, (...)    &A, CCase 
Menu Case, Add
;Menu, Case, Color, c2c2c2, Single
;	
Menu More, Add, `{...}    &A, CCase
Menu More, Add, `*...*    &S, CCase
Menu More, Add	
Menu More, Add, &Date - 06/07/04, CCase
Menu More, Add
Menu More, Add, iNVERT cASE, CCase 
Menu More, Add, SpOnGeBoB cAsE, CCase 
Menu More, Add, S p r e a d T e x t, CCase
Menu More, Add, raNDoM CasE, CCase 
Menu More, Add, Reverse, CCase 
;Menu More, Add



Menu Case, Add, & More Options, :More



;
;Menu Case, Add	


 
 
+CapsLock::
GetText(TempText)
;;;If NOT ERRORLEVEL ;;;  ;uncomment to make menu only pop up if text is highlighted 
   Menu Case, Show
SetCapsLockState, Off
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



    Case "CAPSLOCK MENU":

	sleep 650

;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
;!! \/ WHOLE OTHER SCRIPT here \/ !!
;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!


; Declare variables
SetTimer,TOOLTIP,1500
SetTimer,TOOLTIP,Off
TimeCapsToggle = 5
TimeOut = 30
global stringGlobal := ""


; Define hotstring, trigger via hold CapsLock for 1.5s or hold Right Click + Middle click


;====== RED LOADING BAR ===;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20    	 ;10
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CBFF0000  ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off


;====== ORANGE LOADING BAR ===;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CBff9900  ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off


;====== YELLOW LOADING BAR ======;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CBFFD700  ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off
	

;====== GREEN LOADING BAR ======;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CB1DB954  ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off


;====== LIGHT BLUE (aka indigo) LOADING BAR ======;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CB3CDFFF  ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off


;====== DARK BLUE (aka indigo) LOADING BAR ======;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CB0000FF  ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off


;====== PURPLE LOADING BAR ======;
	counter = 0
	Progress, ZH16 ZX0 ZY0 B R0-%TimeOut%
	Loop, %TimeOut%
	{
		Sleep, 20
		counter += 1
		Progress, %counter%
		If (counter = TimeCapsToggle)
			Progress, ZH16 ZX0 ZY0 B R0-%TimeOut% CB7F00FF   ;CBCF9FFF ;CB is seperate, hex/html colorcode
		
	}
	Progress, Off










; Close ToolTip
TOOLTIP:
	ToolTip,
	SetTimer,TOOLTIP,Off


;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
;!! /\ WHOLE OTHER SCRIPT here /\ !!
;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

sleep 90

MsgBox, BOOM *explodes*

msgbox, thank you for using this script. I spent a lot of time making it. 

msgbox, my goal was to make THE capslock menu. `n`nThis was HEAVILY inspired by u/S3rLoG and his capslock menu. 

msgbox, A lot of this script is copied code from his original capslock menu, so huge credit to him!

msgbox, Even the loading bars you just saw were taken from his original script.

msgbox, Thank you everyone, especially the ahk reddit community, for all of your help. `n`nAlso, feel free to edit this script in any way you want!

SetCapsLockState, Off

;msgbox, 

;run, https://www.reddit.com/r/AutoHotkey/comments/m0ijbo/capslock_menu/
	Exit





    Case "&UPPERCASE":
      StringUpper, TempText, TempText

    Case "&lowercase":
      StringLower, TempText, TempText

    Case "&Title Case":
      StringLower, TempText, TempText, T

    Case "&Sentence case":
      StringLower, TempText, TempText
      TempText := RegExReplace(TempText, "((?:^|[.!?]\s+)[a-z])", "$u1")


;__________________________________________________________________________________________________

    Case "″...″   &Q":
      TempText := RegExReplace(TempText, "\s+$")   ;gets rid of whitespace at end (ChatGPT)
      TempText := """" TempText """"

    Case "'...'    &W":
        TempText := RegExReplace(TempText, "\s+$")
	TempText := "'" TempText "'"

    Case "(...)    &A":
      TempText := RegExReplace(TempText, "\s+$")
      TempText := "(" TempText ")"

;-----More Options--------------------------

    Case "`{...}    &A":
      TempText := RegExReplace(TempText, "\s+$")
      TempText := "{" TempText "}"

    Case "`*...*    &S":
      TempText := RegExReplace(TempText, "\s+$")
      TempText := "*" TempText "*"

;-------------

Case "&Date - 06/07/04":
      FormatTime, CurrentDateTime,,MM/dd/yy ; - hh:mmtt
      SendInput %CurrentDateTime%
      exit


;MORE__________________________________________________________________________________________________



    Case "iNVERT cASE":
      {
         CopyClipboardCLM()
         Inv_Char_Out := ""
         Loop % StrLen(Clipboard)
         {
             Inv_Char := SubStr(Clipboard, A_Index, 1)
             if Inv_Char is Upper
                 Inv_Char_Out := Inv_Char_Out Chr(Asc(Inv_Char) + 32)
             else if Inv_Char is Lower
                 Inv_Char_Out := Inv_Char_Out Chr(Asc(Inv_Char) - 32)
             else
                 Inv_Char_Out := Inv_Char_Out Inv_Char
         }
         Clipboard := Inv_Char_Out
         PasteClipboardCLM()
      }

    Case "SpOnGeBoB cAsE":
      {
          CopyClipboardCLM()
          Inv_Char_Out := ""
          StringLower, Clipboard, Clipboard
          Loop, Parse, Clipboard
          {
              if (Mod(A_Index, 2) = 0)
		  Inv_Char_Out .= Format("{1:L}", A_LoopField)
              else
                  Inv_Char_Out .= Format("{1:U}", A_LoopField)                  
          }
          Clipboard := Inv_Char_Out
          PasteClipboardCLM()
      }


    Case "S p r e a d T e x t":
	{
	vText := "exemple"
	TempText := % RegExReplace(TempText, "(?<=.)(?=.)", " ")
	}	


    Case "raNDoM CasE":
	{
 	   CopyClipboardCLM()
 	   RandomCase := ""
  	  for _, v in StrSplit(Clipboard)
   	 {
   	     Random, r, 0, 1
   	     RandomCase .= Format("{:" (r?"L":"U") "}", v)
  	  }
  	  Clipboard := RandomCase
  	  PasteClipboardCLM()
	}


    Case "Reverse":
      Temp2 =
      StringReplace, TempText, TempText, `r`n, % Chr(29), All
      Loop Parse, TempText
        Temp2 := A_LoopField . Temp2
      StringReplace, TempText, Temp2, % Chr(29), `r`n, All
  }

SetCapsLockState, Off





;__________________________________________________________________________________________________

 




;;;;;;;;;;;THIS HAS TO BE AT THE BOTTOM OF ALL THE THINGS;;;;;;;;;;;;;

PutText(TempText)
SetCapsLockState, Off
Return

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;







 
;;;;;;;;;;;;;;;;;;; Handy function. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Copies the selected text to a variable while preserving the clipboard.
GetText(ByRef MyText = "")
{
   SavedClip := ClipboardAll
   Clipboard =
   Send ^c
   ClipWait 0.5
   If ERRORLEVEL
   {
      Clipboard := SavedClip
      MyText =
      Return
   }
   MyText := Clipboard
   Clipboard := SavedClip
   Return MyText
SetCapsLockState, Off
}
 
; Pastes text from a variable while preserving the clipboard.
PutText(MyText)
{
   SavedClip := ClipboardAll 
   Clipboard =              ; For better compatability
   Sleep 20                 ; with Clipboard History
   Clipboard := MyText
   Send ^v
   Sleep 100
   Clipboard := SavedClip
SetCapsLockState, Off
   Return
}



SetCapsLockState, Off
Send, {capslock up}











