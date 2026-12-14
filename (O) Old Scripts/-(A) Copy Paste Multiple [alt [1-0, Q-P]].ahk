/*
README:

Alt+1 is copy1
Alt+Q is paste1

Alt+2 is copy2
Alt+W is paste2

etc. 

Alt+` shows all the contents of all the clipboards.
*/



/*
original code taken from here: https://www.autohotkey.com/boards/viewtopic.php?t=76417
*/

;also this can copy pictures




#NoEnv  
SendMode Input 
SetWorkingDir %A_ScriptDir% 
#Persistent


; *************** Copy, Cut, Paste ***************  ;i removed cut
;=Copy to Clipboard 1=;
$!1::
{
	clipboardBackup := clipboard
	CopyToClipboard_Cnt = 1
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 1
$!q::
{
	PasteClipboard_Cnt = 1
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 2=;
$!2::
{
	CopyToClipboard_Cnt = 2
	Send, {LWin Up}{LCtrl Up}		; To prevent Windows Start menu from popping up. This isn't perfect, but there is a noticeable improvement
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 2
$!w::
{
	PasteClipboard_Cnt = 2
	Send, {LWin Up}{LCtrl Up}		; To prevent Windows Start menu from popping up. This isn't perfect, but there is a noticeable improvement
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 3=;
$!3::
{
	CopyToClipboard_Cnt = 3
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 3
$!e::
{
	PasteClipboard_Cnt = 3
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 4=;
$!4::
{
	CopyToClipboard_Cnt = 4
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 4
$!r::
{
	PasteClipboard_Cnt = 4
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 5=;
$!5::
{
	CopyToClipboard_Cnt = 5
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 5
$!t::
{
	PasteClipboard_Cnt = 5
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 6=;
$!6::
{
	CopyToClipboard_Cnt = 6
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 6
$!y::
{
	PasteClipboard_Cnt = 6
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 7=;
$!7::
{
	CopyToClipboard_Cnt = 7
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 7
$!u::
{
	PasteClipboard_Cnt = 7
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 8=;
$!8::
{
	CopyToClipboard_Cnt = 8
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 8
$!i::
{
	PasteClipboard_Cnt = 8
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 9=;
$!9::
{
	CopyToClipboard_Cnt = 9
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 9
$!o::
{
	PasteClipboard_Cnt = 9
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 10=;
$!0::
{
	CopyToClipboard_Cnt = 10
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 10
$!p::
{
	PasteClipboard_Cnt = 10
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 11=;
$!-::
{
	CopyToClipboard_Cnt = 11
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 11
$![::
{
	PasteClipboard_Cnt = 11
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
}

;=Copy to Clipboard 12=;
$!=::
{
	CopyToClipboard_Cnt = 12
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 12
$!]::
{
	PasteClipboard_Cnt = 12
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
} 


/*
;==others==;
;=alt C alt V (Copy13)=;
$!c::
{
	CopyToClipboard_Cnt = 13
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 13
$!v::
{
	PasteClipboard_Cnt = 13
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
} 
*/


;=capslock C capslock V (Copy14)=;
Capslock & c::
{
	CopyToClipboard_Cnt = 14
	GoSub, FCTN_CopyToMultiple_Clipboards
	Return
}
;Paste 14
Capslock & v::
{
	PasteClipboard_Cnt = 14
	GoSub, FCTN_PasteMultiple_Clipboards
	Return
} 






/*
; Cut to Multiple Cliboards
$^x::
{
	CutToClipboard_Cnt = 1
	GoSub, FCTN_CutToMultiple_Clipboards
	Return
}

; Cut to Clipboard 2
$#^x::
{
	CutToClipboard_Cnt = 2
	Send, {LWin Up}{LCtrl Up}		; To prevent Windows Start menu from popping up. This isn't perfect, but there is a noticeable improvement
	GoSub, FCTN_CutToMultiple_Clipboards
	Return
}

; Cut to Clipboard 3
$#^+x::
{
	CutToClipboard_Cnt = 3
	GoSub, FCTN_CutToMultiple_Clipboards
	Return
}
*/
















/*
	; Redo of Clipboard_1 assignation, in case there was a copy to the clipboard from a Weblink (not triggering the $^c in this script)
	;edit: this is bad
	Clipboard_1 := Clipboard
	Clipboard_1_Txt := Clipboard
*/
; WORD`nWORD
/*
_____________________   Clipboard   _____________________    

%Clipboard%

*/


; Show Content of Clipboards_1, _2, _3
!`::     ; alt '
{
	MsgBox, 0, [1/2]Clipboard:      %clipboard%,
	(
[1] %Clipboard_1_Txt%

[2] %Clipboard_2_Txt%

[3] %Clipboard_3_Txt%

[4] %Clipboard_4_Txt%

	)
	

!+`::     ; alt shift '
{
	MsgBox, 0, [2/2]Clipboard:      %clipboard%,
	(
[5] %Clipboard_5_Txt%

[6] %Clipboard_6_Txt%

[7] %Clipboard_7_Txt%

[8] %Clipboard_8_Txt%

[9] %Clipboard_9_Txt%

[10] %Clipboard_10_Txt%

[11] %Clipboard_11_Txt%

[12] %Clipboard_12_Txt%

	)
	Return
}
}

/*

;individual
;\/title of msgbox is an invisible ascii character\/

!+1::msgbox, 0, ‎ , [1] %Clipboard_1_Txt%

!+2::msgbox, 0, ‎ , [2] %Clipboard_2_Txt%

!+3::msgbox, 0, ‎ , [3] %Clipboard_3_Txt%

!+4::msgbox, 0, ‎ , [4] %Clipboard_4_Txt%

!+5::msgbox, 0, ‎ , [5] %Clipboard_5_Txt%

!+6::msgbox, 0, ‎ , [6] %Clipboard_6_Txt%

!+7::msgbox, 0, ‎ , [7] %Clipboard_7_Txt%

!+8::msgbox, 0, ‎ , [8] %Clipboard_8_Txt%

!+9::msgbox, 0, ‎ , [9] %Clipboard_9_Txt%

!+0::msgbox, 0, ‎ , [10] %Clipboard_10_Txt%

!+-::msgbox, 0, ‎ , [11] %Clipboard_11_Txt%

!+=::msgbox, 0, ‎ , [12] %Clipboard_12_Txt%

*/



; *************** Functions ***************
; Copy to Clipboard
FCTN_CopyToClipboard:
{
	Clipboard :=
	Loop, %Loop_Cnt%
	{
		If (!Clipboard)
		{
			Send ^c
			ClipWait, %Wait_Tm%
		}
		If (Clipboard)
		{
			Break
		}
	}
	Return
}

FCTN_CopyToMultiple_Clipboards:
{
	ClipTemp = %ClipboardAll%

	; Copy Selection to Clipboard
	; *USER_INPUT*
	Loop_Cnt := 8
	Wait_Tm := 0.05
	GoSub, FCTN_CopyToClipboard
	Sleep, 10


	; Put Clipboard content into Clipboard_1
	If (CopyToClipboard_Cnt == 1)
	{
		Clipboard_1 = %ClipboardAll%
		Clipboard_1_Txt := Clipboard
		
		; Shows that you've copied the selection to the Clipboard_1 variable.
		ToolTip, Clipboard 1
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip
		
		Clipboard = %ClipTemp%
	}

	; Put Clipboard content into Clipboard_2
	Else If (CopyToClipboard_Cnt == 2)
	{
		Clipboard_2 = %ClipboardAll%
		Clipboard_2_Txt := Clipboard

		; Shows that you've copied the selection to the Clipboard_2 variable.
		ToolTip, Clipboard 2
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}

	; Put Clipboard content into Clipboard_3
	Else If (CopyToClipboard_Cnt == 3)
	{
		Clipboard_3 = %ClipboardAll%
		Clipboard_3_Txt := Clipboard

		; Shows that you've copied the selection to the Clipboard_3 variable.
		ToolTip, Clipboard 3
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=4=;
	Else If (CopyToClipboard_Cnt == 4)
	{
		Clipboard_4 = %ClipboardAll%
		Clipboard_4_Txt := Clipboard

		ToolTip, Clipboard 4
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=5=;
	Else If (CopyToClipboard_Cnt == 5)
	{
		Clipboard_5 = %ClipboardAll%
		Clipboard_5_Txt := Clipboard

		ToolTip, Clipboard 5
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=6=;
	Else If (CopyToClipboard_Cnt == 6)
	{
		Clipboard_6 = %ClipboardAll%
		Clipboard_6_Txt := Clipboard

		ToolTip, Clipboard 6
		; Shows the Tooltip for 0.6 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=7=;
	Else If (CopyToClipboard_Cnt == 7)
	{
		Clipboard_7 = %ClipboardAll%
		Clipboard_7_Txt := Clipboard

		ToolTip, Clipboard 7
		; Shows the Tooltip for 0.7 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=8=;
	Else If (CopyToClipboard_Cnt == 8)
	{
		Clipboard_8 = %ClipboardAll%
		Clipboard_8_Txt := Clipboard

		ToolTip, Clipboard 8
		; Shows the Tooltip for 0.8 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=9=;
	Else If (CopyToClipboard_Cnt == 9)
	{
		Clipboard_9 = %ClipboardAll%
		Clipboard_9_Txt := Clipboard

		ToolTip, Clipboard 9
		; Shows the Tooltip for 0.9 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=10=;
	Else If (CopyToClipboard_Cnt == 10)
	{
		Clipboard_10 = %ClipboardAll%
		Clipboard_10_Txt := Clipboard

		ToolTip, Clipboard 10
		; Shows the Tooltip for 0.10 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=11=;
	Else If (CopyToClipboard_Cnt == 11)
	{
		Clipboard_11 = %ClipboardAll%
		Clipboard_11_Txt := Clipboard

		ToolTip, Clipboard 11
		; Shows the Tooltip for 0.11 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	;=12=;
	Else If (CopyToClipboard_Cnt == 12)
	{
		Clipboard_12 = %ClipboardAll%
		Clipboard_12_Txt := Clipboard

		ToolTip, Clipboard 12
		; Shows the Tooltip for 0.12 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	
/*
	
	;=others=;
	;=13 - alt C alt V=;
	Else If (CopyToClipboard_Cnt == 13)
	{
		Clipboard_13 = %ClipboardAll%
		Clipboard_13_Txt := Clipboard

		ToolTip, Clipboard 13
		; Shows the Tooltip for 0.12 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
*/
	
	;=14 - capslock C capslock V=;
	Else If (CopyToClipboard_Cnt == 14)
	{
		Clipboard_14 = %ClipboardAll%
		Clipboard_14_Txt := Clipboard

		ToolTip, Clipboard 14
		; Shows the Tooltip for 0.12 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	


	Return
}




/*
; Cut to Clipboard
FCTN_CutToClipboard:
{
	Clipboard :=
	Loop, %Loop_Cnt%
	{
		If (!Clipboard)
		{
			Send ^x
			ClipWait, %Wait_Tm%
		}
		If (Clipboard)
		{
			Break
		}
	}
	Return
}

FCTN_CutToMultiple_Clipboards:
{
	ClipTemp = %ClipboardAll%

	; Copy Selection to Clipboard
	; *USER_INPUT*
	Loop_Cnt := 8
	Wait_Tm := 0.05
	GoSub, FCTN_CutToClipboard
	Sleep, 10


	; Put Clipboard content into Clipboard_1
	If (CutToClipboard_Cnt == 1)
	{
		Clipboard_1 = %ClipboardAll%
		Clipboard_1_Txt := Clipboard

		; Shows that you've Cut the selection to the Clipboard_1 variable.
		ToolTip, Clipboard 1
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip
		
		Clipboard = %ClipTemp%
	}

	; Put Clipboard content into Clipboard_2
	Else If (CutToClipboard_Cnt == 2)
	{
		Clipboard_2 = %ClipboardAll%
		Clipboard_2_Txt := Clipboard

		; Shows that you've Cut the selection to the Clipboard_2 variable.
		ToolTip, Clipboard 2
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}

	; Put Clipboard content into Clipboard_3
	Else If (CutToClipboard_Cnt == 3)
	{
		Clipboard_3 = %ClipboardAll%
		Clipboard_3_Txt := Clipboard

		; Shows that you've Cut the selection to the Clipboard_3 variable.
		ToolTip, Clipboard 3
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}

	Return
}
*/





FCTN_PasteMultiple_Clipboards:
{
	ClipTemp = %ClipboardAll%

	; Put Clipboard_1 into Clipboard
	If (PasteClipboard_Cnt == 1)
	{
		Clipboard = %Clipboard_1%
		Sleep, 10
		Send, ^v

		Clipboard_1_Txt := Clipboard

		; Shows that you've pasted the Clipboard_1
		ToolTip, Clipboard 1
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}

	; Put Clipboard_2 into Clipboard
	Else If (PasteClipboard_Cnt == 2)
	{
		Clipboard = %Clipboard_2%
		Sleep, 10
		Send, ^v

		Clipboard_2_Txt := Clipboard

		; Shows that you've pasted the Clipboard_2.
		ToolTip, Clipboard 2
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}

	; Put Clipboard_3 into Clipboard
	Else If (PasteClipboard_Cnt == 3)
	{
		Clipboard = %Clipboard_3%
		Sleep, 10
		Send, ^v

		Clipboard_3_Txt := Clipboard

		; Shows that you've pasted the Clipboard_3.
		ToolTip, Clipboard 3
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_4 into Clipboard
	Else If (PasteClipboard_Cnt == 4)
	{
		Clipboard = %Clipboard_4%
		Sleep, 10
		Send, ^v

		Clipboard_4_Txt := Clipboard

		; Shows that you've pasted the Clipboard_4.
		ToolTip, Clipboard 4
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	
; Put Clipboard_5 into Clipboard
	Else If (PasteClipboard_Cnt == 5)
	{
		Clipboard = %Clipboard_5%
		Sleep, 10
		Send, ^v

		Clipboard_5_Txt := Clipboard

		; Shows that you've pasted the Clipboard_5.
		ToolTip, Clipboard 5
		; Shows the Tooltip for 0.5 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_6 into Clipboard
	Else If (PasteClipboard_Cnt == 6)
	{
		Clipboard = %Clipboard_6%
		Sleep, 10
		Send, ^v

		Clipboard_6_Txt := Clipboard

		; Shows that you've pasted the Clipboard_6.
		ToolTip, Clipboard 6
		; Shows the Tooltip for 0.6 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_7 into Clipboard
	Else If (PasteClipboard_Cnt == 7)
	{
		Clipboard = %Clipboard_7%
		Sleep, 10
		Send, ^v

		Clipboard_7_Txt := Clipboard

		; Shows that you've pasted the Clipboard_7.
		ToolTip, Clipboard 7
		; Shows the Tooltip for 0.7 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_8 into Clipboard
	Else If (PasteClipboard_Cnt == 8)
	{
		Clipboard = %Clipboard_8%
		Sleep, 10
		Send, ^v

		Clipboard_8_Txt := Clipboard

		; Shows that you've pasted the Clipboard_8.
		ToolTip, Clipboard 8
		; Shows the Tooltip for 0.8 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_9 into Clipboard
	Else If (PasteClipboard_Cnt == 9)
	{
		Clipboard = %Clipboard_9%
		Sleep, 10
		Send, ^v

		Clipboard_9_Txt := Clipboard

		; Shows that you've pasted the Clipboard_9.
		ToolTip, Clipboard 9
		; Shows the Tooltip for 0.9 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_10 into Clipboard
	Else If (PasteClipboard_Cnt == 10)
	{
		Clipboard = %Clipboard_10%
		Sleep, 10
		Send, ^v

		Clipboard_10_Txt := Clipboard

		; Shows that you've pasted the Clipboard_10.
		ToolTip, Clipboard 10
		; Shows the Tooltip for 0.10 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_11 into Clipboard
	Else If (PasteClipboard_Cnt == 11)
	{
		Clipboard = %Clipboard_11%
		Sleep, 11
		Send, ^v

		Clipboard_11_Txt := Clipboard

		; Shows that you've pasted the Clipboard_11.
		ToolTip, Clipboard 11
		; Shows the Tooltip for 0.11 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; Put Clipboard_12 into Clipboard
	Else If (PasteClipboard_Cnt == 12)
	{
		Clipboard = %Clipboard_12%
		Sleep, 12
		Send, ^v

		Clipboard_12_Txt := Clipboard

		; Shows that you've pasted the Clipboard_12.
		ToolTip, Clipboard 12
		; Shows the Tooltip for 0.12 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	
	;=others=;
	; (13) alt C alt V
	Else If (PasteClipboard_Cnt == 13)
	{
		Clipboard = %Clipboard_13%
		Sleep, 13
		Send, ^v

		Clipboard_12_Txt := Clipboard

		; Shows that you've pasted the Clipboard_13.
		ToolTip, Clipboard 13
		; Shows the Tooltip for 0.13 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}
	
	; (14) capslock C capslock V
	Else If (PasteClipboard_Cnt == 14)
	{
		Clipboard = %Clipboard_14%
		Sleep, 14
		Send, ^v

		Clipboard_14_Txt := Clipboard

		; Shows that you've pasted the Clipboard_14.
		ToolTip, Clipboard 14
		; Shows the Tooltip for 0.14 seconds, then removes it.
		Sleep, %MultipleClipboards_ToolTip_Tm%
		ToolTip

		Clipboard = %ClipTemp%
	}





	Return
}