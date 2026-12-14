SetKeyDelay 150,50

Gui OSD:New,+AlwaysOnTop +ToolWindow -Caption         ;Create Gui
Gui OSD:Font,s48                                      ;Set a 'Can you see me now?!' font size
Gui OSD:Add,Text,x0 y0 r1 Center -E0x200,Time to go?  ;Make a box to show the text

^!5::Gui OSD:Show,w340 h80,OSD                        ;Show the Gui on Ctrl+1 (hopefully clipped to text)

#If WinExist("OSD")                                   ;Hotkeys below take over only if the Gui is visible
Enter::                                               ;Enter pressed?
  Gui OSD:Hide                                        ;  Hide the Gui
  Send {Esc}l{Enter}                                  ;  Send {Esc}{Shift+l}{Enter}
Return                                                ;End code block
$Esc::Gui OSD:Hide                                    ;Hide the Gui+don't catch own 'Esc'
#If                                                   ;Don't affect any hotkeys below
