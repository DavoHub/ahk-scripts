;XButton1::Shift        ;bottom		;for roblox shift mode
;XButton2::ctrl            ;top		;for idk



;====Right click====================================================================
;changed because it would right click when let go

;#If GetKeyState("RButton", "P") 

;*WheelUp::Volume_Up
;*WheelDown::Volume_Down

;*MButton::Send       {Media_Play_Pause}     

;*WheelLeft::Send        {Media_Prev}
;*WheelRight::Send       {Media_Next}
;#If        


XButton1::ctrl        ;bottom
XButton2::alt            ;top
;====XButton2 - Top one================================================================
XButton2 & WheelUp::Volume_Up
XButton2 & WheelDown::Volume_Down

XButton2 & MButton::Send       {Media_Play_Pause}

XButton2 & WheelLeft::Send        {Media_Prev}
XButton2 & WheelRight::Send       {Media_Next}





;XButton2 & WheelUp::send ^(c)
;XButton2 & WheelDown::send ^(v)