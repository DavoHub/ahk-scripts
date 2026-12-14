^+n::                                              ;used Window Spy to find

If WinActive("ahk_exe msedge.exe") 
	{                  
	run, "msedge.exe" -incognito
	}

else if WinActive("ahk_exe opera.exe") 
	{
	run, "opera.exe" -incognito
	}

else {
run, "chrome.exe" -incognito
     }


return













;Run "chrome.exe" -incognito "https://www.youtube.com"