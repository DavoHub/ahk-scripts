F2::
   ClipSaved := ClipboardAll   ; Save the entire clipboard to a variable of your choice.
   ; ... here make temporary use of the clipboard, such as for pasting Unicode text via Transform Unicode ...
   Clipboard := "" ; Clear the clipboard
   Send, {CTRLDOWN}c{CTRLUP}
   if (Clipboard = "") {
      ;msgbox you didn't select anything
	Run, "chrome.exe" "https://www.youtube.com"

   } else {
      ;msgbox you selected >>>%clipboard%<<<
	Run, https://www.youtube.com/results?search_query=%clipboard%

   }
   Clipboard := ClipSaved   ; Restore the original clipboard. Note the use of Clipboard (not ClipboardAll).
   ClipSaved =   ; Free the memory in case the clipboard was very large.
return