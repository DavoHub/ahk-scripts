SetKeyDelay 150,50

Gui OSD:New,+AlwaysOnTop +ToolWindow -Caption         ;Create Gui
Gui OSD:Font,s48                                      ;Set a 'Can you see me now?!' font size
Gui OSD:Add,Text,x0 y0 r1 Center -E0x200,Time to go?  ;Make a box to show the text

!x::

Gui OSD:Show,w340 h80,OSD                        ;Show the Gui on Ctrl+1 (hopefully clipped to text)

#If WinExist("OSD")                                   ;Hotkeys below take over only if the Gui is visible
sleep 3000

;phys
$p::                                               ;Enter pressed?
  Gui OSD:Hide
Run, https://lms.school.edu/
sleep 3600
click 301, 424
sleep 1500
click 671, 430
Sleep 500
Send ^w
sleep 500

Run, https://lms.school.edu/ultra/courses/_118246_1/cl/outline
Return   



;stats 1
$s::                                               ;Enter pressed?
  Gui OSD:Hide
Run, https://lms.school.edu/
sleep 3600
click 301, 424
sleep 1500
click 671, 430
Sleep 500
Send ^w
sleep 500

Run, https://lms.school.edu/ultra/courses/_120279_1/cl/outline
Return   



;stats 2?
$d::                                               ;Enter pressed?
  Gui OSD:Hide
Run, https://lms.school.edu/
sleep 3600
click 301, 424
sleep 1500
click 671, 430
Sleep 500
Send ^w
sleep 500

Run, https://lms.school.edu/ultra/courses/_121802_1/cl/outline
Return 



;germ
$g::                                               ;Enter pressed?
  Gui OSD:Hide
Run, https://lms.school.edu/
sleep 3600
click 301, 424
sleep 1500
click 671, 430
Sleep 500
Send ^w
sleep 500

Run, https://lms.school.edu/ultra/courses/_116625_1/cl/outline
Return   






                                            
$Esc::Gui OSD:Hide                                    ;Hide the Gui+don't catch own 'Esc'
#If                                                   ;Don't affect any hotkeys below
