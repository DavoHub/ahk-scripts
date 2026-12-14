
;;;;;;;;;;;;;;;;;;;;;;;;;;ViolentMonkey Script Tempmail;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

/*
// ==UserScript==
// @name        New script - temp-mail.org
// @namespace   Violentmonkey Scripts
// @match       https://temp-mail.org/en/
// @grant       none
// @version     1.0
// @author      -
// @description 2/21/2022, 12:28:22 PM
// ==/UserScript==
let observer = new MutationObserver(tempMailLoad);
observer.observe(document, {childList: true, subtree: true});
function tempMailLoad(changes, observer) {
	if(document.getElementById('mail') && document.getElementById('mail').value.length != 0 && !document.getElementById('mail').value.includes("Loading")) {
		var tempMail = document.getElementById('mail').value;
		console.log(tempMail);
		if (tempMail) {
			var i = document.createElement('iframe');
			i.style.display = 'none';
			i.onload = function() { i.parentNode.removeChild(i); };
			i.src = "ahk-protocol-temp-mail:" + tempMail;
			document.body.appendChild(i);
		}
		observer.disconnect();
	}
}
*/







; Search this script for SETUP to find where and how to modify it for your needs.
;
; It is intended to be used either with your own web app, or with a userscript
; via a browser extension like Greasemonkey or one of its clones.
;
; Some example javascript that shows how to get data from a webpage to the script:
;
; var title = document.title;
; if (title) {
;	var i = document.createElement('iframe');
;	i.style.display = 'none';
;	i.onload = function() { i.parentNode.removeChild(i); };
;	i.src = "ahk-protocol-example-one:" + title;
;	document.body.appendChild(i);
; }


#Warn
#NoEnv
#SingleInstance Off
SendMode Input
SetTitleMatchMode, 2
SetWorkingDir % A_ScriptDir


; SETUP: Modify existing or add more protocols here.
;
; The Install: and Uninstall: subroutines will only (un)install protocols listed here.
; If you install one then remove it from here without uninstalling first, you will end
; up with registry entries that won't be removed by the script.
;
; They shouldn't do any harm, and can always be removed manually from HKEY_CLASSES_ROOT.
; Look for the keys starting with ahk-protocol.
Protocols := []
Protocols.Push("temp-mail")

;Protocols.Push("example-two")
;Protocols.Push("another-example")


If (A_Args[1] = "uninstall") ; Comment just this line out and run the script, or run "Protocol.ahk uninstall" to remove Registry entries.
	Gosub, Uninstall


; Check if protocol handler Registry entries for the above protocols exist. Install if not.
For Index, Protocol in Protocols {

	RegRead, HKCR_ahk_protocol_shell_open_command, HKCR\ahk-protocol-%Protocol%\shell\open\command

	If InStr(HKCR_ahk_protocol_shell_open_command, A_ScriptFullPath) {
		Continue
	} Else {
		GoSub, Install
	}

}


URI := A_Args[1]
; For testing purposes:
;URI := "ahk-protocol-example-one:my-test-data"
;MsgBox % "Actual URI:`n`n" . URI . "`n`n`n`nShould be something like:`n`nahk-protocol-example-one:my-test-data`n`nor`n`nahk-protocol-another-example:somethingelse"


; This will happen if the script is run without command line
; parameters (e.g. by double-clicking on it). You can test it via
; Command Prompt (Protocol.ahk ahk-protocol-example-one:my-test-data)
; or PowerShell (.\Protocol.ahk ahk-protocol-example-one:my-test-data).
If !URI {
	MsgBox,, % "Protocol Handler", % "Missing Input"
	ExitApp
}


; Optional SETUP: Modify if needed, but it's good to prevent your script from processing
; dodgy data. The RegEx checks the command line parameter sent to the script is in the
; right format. Something like:
;
; ahk-protocol-words-and-dashes:Data.with.no.whitespace.@nd.not.too.long!
;
; ahk-protocol- is automatically added to ensure unique and grouped Registry entries.
If	(!RegExMatch(URI, "^ahk-protocol-\b[a-z\-]+[^-]\b:\b") or RegExMatch(URI, "\R") or StrLen(URI) > 100) {
	MsgBox,, % "Protocol Handler", % "Unexpected Input"
	ExitApp
}


;         Protocol        :    Data     ;
; ahk-protocol-example-one:my-test-data ;

Delimiter := InStr(URI, ":")
Protocol := SubStr(URI, 1, Delimiter)

Delimiter++
Data := SubStr(URI, Delimiter)


; SETUP: Modify existing or add more Cases here, one for each protocol. Any protocols not
; listed here will result in "Unknown Protocol". Each Case string should start with
; "ahk-protocol-", followed by a string specified in one of the Protocols.Push
; lines above, followed by ":".
Switch Protocol {









	Case "ahk-protocol-temp-mail:":
	Clipboard := Data
	MsgBox,, % "Protocol Handler", % "Temporary Mail Address:`n`n" . Data









	;Case "ahk-protocol-example-two:":
	;	MsgBox,, % "Protocol Handler", % "Example Two:`n`n" . Data

	;Case "ahk-protocol-another-example:":
	;	MsgBox,, % "Protocol Handler", % "Another Example:`n`n" . Data

	Default:
		MsgBox,, % "Protocol Handler", % "Unknown Protocol"
		ExitApp

}

Return ; End of auto-execute section.


Install:

; https://www.autohotkey.com/docs/commands/Run.htm#RunAs
FullCommandLine := DllCall("GetCommandLine", "Str")

If !(A_IsAdmin or RegExMatch(FullCommandLine, " /restart(?!\S)")) {

	Try {

		MsgBox, 1, % "Protocol Handler", % "Starting installation.`n`nUser Account Control may ask you to allow changes.`n`nAccess is required to add entries to the Windows Registry which will allow your web browser to call this script."

		IfMsgBox, Cancel
		{ ; Braces must be on their own lines for IfMsgBox.
			MsgBox,, % "Protocol Handler", % "Installation cancelled."
			ExitApp
		}

		If A_IsCompiled {
			Run *RunAs "%A_ScriptFullPath%" /restart
		} Else {
			Run *RunAs "%A_AhkPath%" /restart "%A_ScriptFullPath%"
		}

	}

	MsgBox,, % "Protocol Handler", % "Installation unsuccessfull.`n`nUnable to obtain the required level of access."
	ExitApp

}

; Remove existing protocol handler Registry entries and add ones for this script.
For Index, Protocol in Protocols {

	RegDelete, HKCR\ahk-protocol-%Protocol%

	RegWrite, REG_SZ, HKCR\ahk-protocol-%Protocol%,, URL:ahk-protocol-%Protocol%
	RegWrite, REG_SZ, HKCR\ahk-protocol-%Protocol%, URL Protocol
	RegWrite, REG_SZ, HKCR\ahk-protocol-%Protocol%\shell,, open

	If A_IsCompiled {
		RegWrite, REG_SZ, HKCR\ahk-protocol-%Protocol%\shell\open\command,, "%A_ScriptFullPath%" "`%1"
	} Else {
		RegWrite, REG_SZ, HKCR\ahk-protocol-%Protocol%\shell\open\command,, "%A_AhkPath%" "%A_ScriptFullPath%" "`%1"
	}

}

; Check if protocol handler Registry entries were added successfully.
For Index, Protocol in Protocols {

	RegRead, HKCR_ahk_protocol_shell_open_command, HKCR\ahk-protocol-%Protocol%\shell\open\command

	If InStr(HKCR_ahk_protocol_shell_open_command, A_ScriptFullPath) {
		Continue
	} Else {
		MsgBox,, % "Protocol Handler", % "Installation unsuccessful."
		ExitApp
	}

}

MsgBox,, % "Protocol Handler", % "Installation successful.`n`nRegistry entries have been added."

ExitApp


Uninstall:

; https://www.autohotkey.com/docs/commands/Run.htm#RunAs
FullCommandLine := DllCall("GetCommandLine", "Str")

If !(A_IsAdmin or RegExMatch(FullCommandLine, " /restart(?!\S)")) {

	Try {

		MsgBox, 1, % "Protocol Handler", % "Starting uninstallation.`n`nUser Account Control may ask you to allow changes.`n`nAccess is required to remove entries from the Windows Registry which allow your web browser to call this script."

		IfMsgBox, Cancel
		{ ; Braces must be on their own lines for IfMsgBox.
			MsgBox,, % "Protocol Handler", % "Uninstallation cancelled."
			ExitApp
		}

		If A_IsCompiled {
			Run *RunAs "%A_ScriptFullPath%" /restart "uninstall"
		} Else {
			Run *RunAs "%A_AhkPath%" /restart "%A_ScriptFullPath%`" uninstall"
		}

	}

	MsgBox,, % "Protocol Handler", % "Uninstallation unsuccessfull.`n`nUnable to obtain the required level of access."
	ExitApp

}

; Remove existing protocol handler Registry entries.
For Index, Protocol in Protocols {

	RegDelete, HKCR\ahk-protocol-%Protocol%

}

; Check if protocol handler Registry entries were removed successfully.
For Index, Protocol in Protocols {

	RegRead, HKCR_ahk_protocol, HKCR\ahk-protocol-%Protocol%

	If ErrorLevel { ; Protocol handler Registry entry could not be found.
		Continue
	} Else {
		MsgBox,, % "Protocol Handler", % "Uninstallation unsuccessful.`n`nRegistry entries may need to be manually removed. For example:`n`n[HKEY_CLASSES_ROOT\ahk-protocol-" . Protocol . "]"
		ExitApp
	}

}

MsgBox,, % "Protocol Handler", % "Uninstallation successful.`n`nRegistry entries have been removed."

ExitApp

