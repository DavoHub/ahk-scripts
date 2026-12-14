


; Created by Asger Juul Brunshøj

; Note: Save with encoding UTF-8 with BOM if possible.
; I had issues with special characters like in ¯\_(ツ)_/¯ that wouldn't work otherwise.
; Notepad will save UTF-8 files with BOM automatically (even though it does not say so).
; Some editors however save without BOM, and then special characters look messed up in the AHK GUI.

; Write your own AHK commands in this file to be recognized by the GUI. Take inspiration from the samples provided here.

;-------------------------------------------------------------------------------
;;; SEARCH GOOGLE ;;;
;-------------------------------------------------------------------------------
if Pedersen = g%A_Space%  ;Search Google
{
    gui_search_title = Google Search
    gui_search("https://www.google.com/search?q=REPLACEME")
}
/* 
else if Pedersen = a%A_Space%  ;Search Google for AutoHotkey related stuff
{
    gui_search_title = Autohotkey Google Search
    gui_search("https://www.google.com/search?num=50&safe=off&site=&source=hp&q=autohotkey%20REPLACEME&btnG=Search&oq=&gs_l=")
}
*/
else if Pedersen = lofi%A_Space%  ;lofi hiphop
{
    gui_destroy()
    run "https://www.youtube.com/watch?v=jfKfPfyJRdk&ab_channel=LofiGirl"
}
else if Pedersen = gpt%A_Space%  ;chatgpt
{
    gui_destroy()
    run, https://chat.openai.com/chat
    ;run microsoft-edge:https://chat.openai.com/chat
}
else if Pedersen = gi%A_Space%   ;incognito
{
    gui_search_title = Incognito Google Search
    gui_search("C:\Program Files\Google\Chrome\Application\chrome.exe -incognito https://www.google.com/search?safe=off&q=REPLACEME")
}
else if Pedersen = t%A_Space%  ;Thesarus
{
    gui_search_title = Thesarus
    gui_search("https://www.thesaurus.com/browse/REPLACEME")
}


;==BROWSERS==;
else if Pedersen = e%A_Space%   ;Edge
{
    gui_search_title = Microsoft Edge Search
    run, msedge.exe "https://www.bing.com/search?q=REPLACEME"
}







;-------------------------------------------------------------------------------
;;; OPEN FOLDERS ;;;
;-------------------------------------------------------------------------------

;=editing folders=;
else if Pedersen = down%A_Space%  ;Downloads
{
    gui_destroy()
    run C:\Users\%A_Username%\Downloads
}
else if Pedersen = edit%A_Space%  ;Dropbox folder (works when it is in the default directory)
{
    gui_destroy()
    run, C:\Users\%A_Username%\Pictures\!!Editing Assets
}
else if Pedersen = sfx%A_Space%  ;Dropbox folder (works when it is in the default directory)
{
    gui_destroy()
    run, C:\Users\%A_Username%\Pictures\!!Editing Assets\- SFX Packs
}

;=program folders=;
else if Pedersen = ahk%A_Space%  ;Dropbox folder (works when it is in the default directory)
{
    gui_destroy()
    run, C:\Users\%A_Username%\Desktop\AutoHotKey
}
else if Pedersen = gmod%A_Space%  
{
    gui_destroy()
    run, C:\Program Files (x86)\Steam\steamapps\common\GarrysMod\garrysmod
}
else if Pedersen = 4000%A_Space%
{
    gui_destroy()
    run, C:\Program Files (x86)\Steam\steamapps\workshop\content\4000
}



else if Pedersen = saturn%A_Space%  
{
    gui_destroy()
    run, C:\Users\%A_Username%\Documents\!Saturn\dynos\packs
}
else if Pedersen = files%A_Space%  
{
    gui_destroy()
    run, C:\Users\%A_Username%\Desktop\AutoHotKey\(A) Essential\-Ahk Apps-\capslock space - menu
}


;;; WEBSITES ;;;
else if Pedersen = gmodd%A_Space%  ;Dropbox folder (works when it is in the default directory)
{
    gui_destroy()
    run, https://docs.google.com/document/d/YOUR_DOC_ID/edit
}




;=examples=;
else if Pedersen = drop%A_Space%  ;Dropbox folder (works when it is in the default directory)
{
    gui_destroy()
    run, C:\Users\%A_Username%\Dropbox\
}
else if Pedersen = rec%A_Space%  ;Recycle Bin
{
    gui_destroy()
    Run ::{645FF040-5081-101B-9F08-00AA002F954E}
}





;-------------------------------------------------------------------------------
;;; Browsers ;;;
;-------------------------------------------------------------------------------

;;; edge/edge incognito ;;;
else if Pedersen = edge%A_Space%  ;edge
{
    gui_destroy()
    Run microsoft-edge:
}
else if Pedersen = edgei  ;edge incognito
{
    gui_destroy()
    Run, msedge.exe -inprivate
    ;  Run, msedge.exe "https://mail.google.com/" " -inprivate"

}

;;; opera/opera incognito ;;;










else if Pedersen = ytt%A_Space% ; youtube instant search TEST 2 chatGPT
{
    



	;InputBox, num1, "Instant Youtube Search", "Please enter the video name:"
	query := REPLACEME

	StringReplace, query, query, %A_Space%, +, All
	url := "https://www.youtube.com/results?search_query=" query
	r := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	r.Open("GET", url, true)
	r.Send()
	r.WaitForResponse()
	If RegExMatch( r.ResponseText, "/watch\?v=.{11}", match )
		url := "https://www.youtube.com" match
	;run % url

	gui_search_title = Instant Youtube Search
	gui_search("https://www.youtube.com" match)
    }




else if Pedersen = yt%A_Space%  ;youtube instant search TEST
{
    gui_search_title = Instant Youtube Search
    

	StringReplace, REPLACEME, REPLACEME, %A_Space%, +, All
	url := "https://www.youtube.com/results?search_query=" REPLACEME
	r := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	r.Open("GET", url, true)
	r.Send()
	r.WaitForResponse()
	If RegExMatch( r.ResponseText, "/watch\?v=.{11}", match )
		url := "https://www.youtube.com" match
	;run % url
	gui_search(url)

}











else if Pedersen = yu%A_Space%  ;youtube instant search 
{
	;gui_search_title = Instant Youtube Search

	gui_destroy()	
	InputBox, num1, "Instant Youtube Search", "Please enter the video name:"
	query := num1

	StringReplace, query, query, %A_Space%, +, All
	url := "https://www.youtube.com/results?search_query=" query
	r := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	r.Open("GET", url, true)
	r.Send()
	r.WaitForResponse()
	If RegExMatch( r.ResponseText, "/watch\?v=.{11}", match )
		url := "https://www.youtube.com" match
	run % url

}



else if Pedersen = i%A_Space%  ;Search Google with ImFeelingLucky
{
    gui_search_title = I'm Feeling Lucky
    gui_search("http://www.google.com/search?q=REPLACEME&btnI=Im+Feeling+Lucky")
}
else if Pedersen = m%A_Space%  ;Open thing in a bunch of different browsers
{
    gui_search_title = multiple
    gui_search("https://www.google.com/search?&q=REPLACEME")
    gui_search("https://www.bing.com/search?q=REPLACEME")
    gui_search("https://duckduckgo.com/?q=REPLACEME")
}
else if Pedersen = x%A_Space%    ;Search Google as Incognito
;   A note on how this works:
;   The function name "gui_search()" is poorly chosen.
;   What you actually specify as the parameter value is a command to run. It does not have to be a URL.
;   Before the command is run, the word REPLACEME is replaced by your input.
;   It does not have to be a search url, that was just the application I had in mind when I originally wrote it.
;   So what this does is that it runs chrome with the arguments "-incognito" and the google search URL where REPLACEME in the URL has been replaced by your input.
{
    gui_search_title = Google Search as Incognito
    gui_search("C:\Program Files\Google\Chrome\Application\chrome.exe -incognito https://www.google.com/search?safe=off&q=REPLACEME")
}


;-------------------------------------------------------------------------------
;;; SEARCH OTHER THINGS ;;;
;-------------------------------------------------------------------------------
else if Pedersen = f%A_Space%  ;Search Facebook
{
    gui_search_title = Facebook Search
    gui_search("https://www.facebook.com/search/results.php?q=REPLACEME")
}
else if Pedersen = y%A_Space%  ;Search Youtube
{
    gui_search_title = Youtube Search
    gui_search("https://www.youtube.com/results?search_query=REPLACEME")
}


else if Pedersen = yi%A_Space%  ;Search Youtube incognito
{
    gui_search_title = Incognito Youtube Search
    gui_search("C:\Program Files\Google\Chrome\Application\chrome.exe -incognito https://www.youtube.com/results?search_query=REPLACEME")
}



else if Pedersen = kor  ;Translate English to Korean
{
    gui_search_title = English to Korean
    gui_search("https://translate.google.com/#en/ko/REPLACEME")
}

else if Pedersen = prog
{
    gui_destroy()
    run "C:\Program Files\Company\That awesome program.exe"
}


;-------------------------------------------------------------------------------
;;; LAUNCH WEBSITES AND PROGRAMS ;;;
;-------------------------------------------------------------------------------
else if Pedersen = /  ;Go to subreddit. This is a quick way to navigate to a specific URL.
{
    gui_search_title := "/r/"
    gui_search("https://www.reddit.com/r/REPLACEME")
}
else if Pedersen = face  ;facebook.com
{
    gui_destroy()
    run www.facebook.com
}
else if Pedersen = red  ;reddit.com
{
    gui_destroy()
    run www.reddit.com
}
else if Pedersen = cal  ;Google Calendar
{
    gui_destroy()
    run https://www.google.com/calendar
}
else if Pedersen = note  ;Notepad
{
    gui_destroy()
    Run Notepad
}
else if Pedersen = ms  ;MS Paint
{
    gui_destroy()
    run "C:\Windows\system32\mspaint.exe"
}
else if Pedersen = paint  ;MS Paint
{
    gui_destroy()
    run "C:\Windows\system32\mspaint.exe"
}
else if Pedersen = maps  ;Google Maps focused on the Technical University of Denmark, DTU
{
    gui_destroy()
    run "https://www.google.com/maps/@55.7833964`,12.5244754`,12z"
}
else if Pedersen = inbox  ;Open google inbox
{
    gui_destroy()
    run https://inbox.google.com/u/0/
    ; run https://mail.google.com/mail/u/0/#inbox   ;Maybe you prefer the old gmail
}
else if Pedersen = mes  ;Opens Facebook unread messages
{
    gui_destroy()
    run https://www.facebook.com/messages?filter=unread&action=recent-messages
}
else if Pedersen = url  ;Open an URL from the clipboard (naive - will try to run whatever is in the clipboard)
{
    gui_destroy()
    run %ClipBoard%
}


;-------------------------------------------------------------------------------
;;; INTERACT WITH THIS AHK SCRIPT ;;;
;-------------------------------------------------------------------------------
else if Pedersen = rel  ;Reload this script
{
    gui_destroy()  ;removes the GUI even when the reload fails
    Reload
}
else if Pedersen = esc
{
    sleep 50
    gui_destroy()  ;removes the GUI even when the reload fails
    Reload
}
else if Pedersen = dir  ;Open the directory for this script
{
    gui_destroy()
    Run, %A_ScriptDir%
}
else if Pedersen = host  ;Edit host script
{
    gui_destroy()
    run, notepad.exe "%A_ScriptFullPath%"
}
else if Pedersen = user  ;Edit GUI user commands
{
    gui_destroy()
    run, notepad.exe "%A_ScriptDir%\GUI\UserCommands.ahk"
}
else if Pedersen = file%A_Space%  ;Edit GUI user commands
{
    gui_destroy()
    run, notepad.exe "%A_ScriptDir%\GUI\UserCommands.ahk"
}

;-------------------------------------------------------------------------------
;;; TYPE RAW TEXT ;;;
;-------------------------------------------------------------------------------
else if Pedersen = @  ;Email address
{
    gui_destroy()
    Send, my_email_address@gmail.com
}
else if Pedersen = name  ;My name
{
    gui_destroy()
    Send, My Full Name
}
else if Pedersen = phone  ;My phone number
{
    gui_destroy()
    SendRaw, +45-12345678
}
else if Pedersen = int  ;LaTeX integral
{
    gui_destroy()
    SendRaw, \int_0^1  \ ;\mathrm{d}x\,
}
else if Pedersen = logo  ;¯\_(ツ)_/¯
{
    gui_destroy()
    Send ¯\_(ツ)_/¯
}
else if Pedersen = clip  ;Paste clipboard content without formatting
{
    gui_destroy()
    SendRaw, %ClipBoard%
}



;-------------------------------------------------------------------------------
;;; MISCELLANEOUS ;;;
;-------------------------------------------------------------------------------
else if Pedersen = ping  ;Ping Google
{
    gui_destroy()
    Run, cmd /K "ping www.google.com"
}
else if Pedersen = hosts  ;Open hosts file in Notepad
{
    gui_destroy()
    Run notepad.exe C:\Windows\System32\drivers\etc\hosts
}
else if Pedersen = date  ;What is the date?
{
    gui_destroy()
    FormatTime, date,, LongDate
    MsgBox %date%
    date =
}
else if Pedersen = week  ;Which week is it?
{
    gui_destroy()
    FormatTime, weeknumber,, YWeek
    StringTrimLeft, weeknumbertrimmed, weeknumber, 4
    if (weeknumbertrimmed = 53)
        weeknumbertrimmed := 1
    MsgBox It is currently week %weeknumbertrimmed%
    weeknumber =
    weeknumbertrimmed =
}
else if Pedersen = ?  ;Tooltip with list of commands
{
    GuiControl,, Pedersen,  ;Clear the input box
    Gosub, gui_commandlibrary
}
