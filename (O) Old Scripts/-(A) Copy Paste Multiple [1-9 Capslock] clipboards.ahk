;Multiple pastebins, 
;capslock 1 to copy, capslock (turned on) 1 to paste
#Persistent

1::1
Capslock & 1::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(1)	;capslock off
	}
	else
	{
	    Paste(1)	;capslock on
	}
return


2::2
Capslock & 2::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(2)	;capslock off
	}
	else
	{
	    Paste(2)	;capslock on
	}
return


3::3
Capslock & 3::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(3)	;capslock off
	}
	else
	{
	    Paste(3)	;capslock on
	}
return


4::4
Capslock & 4::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(4)	;capslock off
	}
	else
	{
	    Paste(4)	;capslock on
	}
return


5::5
Capslock & 5::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(5)	;capslock off
	}
	else
	{
	    Paste(5)	;capslock on
	}
return


6::6
Capslock & 6::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(6)	;capslock off
	}
	else
	{
	    Paste(6)	;capslock on
	}
return


7::7
Capslock & 7::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(7)	;capslock off
	}
	else
	{
	    Paste(7)	;capslock on
	}
return


8::8
Capslock & 8::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(8)	;capslock off
	}
	else
	{
	    Paste(8)	;capslock on
	}
return


9::9
Capslock & 9::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(9)	;capslock off
	}
	else
	{
	    Paste(9)	;capslock on
	}
return


0::0
Capslock & 0::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(0)	;capslock off
	}
	else
	{
	    Paste(0)	;capslock on
	}
return


-::-
Capslock & -::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(11)	;capslock off
	}
	else
	{
	    Paste(11)	;capslock on
	}
return


=::=
Capslock & =::
	if (GetKeyState("CapsLock","t")=1)
	{
	    Copy(12)	;capslock off
	}
	else
	{
	    Paste(12)	;capslock on
	}
return









Copy(clipboardID)
{
	global ; All variables are global by default
	local oldClipboard := ClipboardAll ; Save the (real) clipboard
	
	Clipboard = ; Erase the clipboard first, or else ClipWait does nothing
	Send ^c
	ClipWait, 2, 1 ; Wait 1s until the clipboard contains any kind of data
	if ErrorLevel 
	{
		Clipboard := oldClipboard ; Restore old (real) clipboard
		return
	}
	
	ClipboardData%clipboardID% := ClipboardAll
	
	Clipboard := oldClipboard ; Restore old (real) clipboard
}

Cut(clipboardID)
{
	global ; All variables are global by default
	local oldClipboard := ClipboardAll ; Save the (real) clipboard
	
	Clipboard = ; Erase the clipboard first, or else ClipWait does nothing
	Send ^x
	ClipWait, 2, 1 ; Wait 1s until the clipboard contains any kind of data
	if ErrorLevel 
	{
		Clipboard := oldClipboard ; Restore old (real) clipboard
		return
	}
	ClipboardData%clipboardID% := ClipboardAll
	
	Clipboard := oldClipboard ; Restore old (real) clipboard
}

Paste(clipboardID)
{
	global
	local oldClipboard := ClipboardAll ; Save the (real) clipboard

	Clipboard := ClipboardData%clipboardID%
	Send ^v

	Clipboard := oldClipboard ; Restore old (real) clipboard
	oldClipboard = 
}