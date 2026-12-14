#SingleInstance, Force

VisibleToggle := 1

gui, add, button, vControlA, control A
gui, add, button, vControlB gControlB, control B
gui, add, button, vControlC gControlC, control C
gui, add, button, gControlD, control D
gui, show

Return

ControlB:
Msgbox B

Return

ControlC:

Msgbox Button

Return

ControlD:

If VisibleToggle = 1 
           
{
           
       GuiControlShowHide("ControlA|ControlB|ControlC","hide")                                          
       VisibleToggle = 0
           
}

Else If VisibleToggle = 0 
           
{
           
       GuiControlShowHide("ControlA|ControlB|ControlC","show")                                   
       VisibleToggle = 1
           
}


Return

;-------------------------------------------------------------

GuiControlShowHide(controls,showhide="Hide"){

           Loop,Parse,controls,|

           GuiControl, %showhide%,%A_LoopField%

}

;-------------------------------------------------------------

esc::exitApp ; <- press escape to exit