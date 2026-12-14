Tab::Tab


tab & 1::ShiftAltTab
tab & 2::AltTab


tab & q::AltTab
tab & w::ShiftAltTab


;old: tab 1 and tab q = AltTab 
;     tab 2 and tab w = ShiftAltTab



;ShiftAltTab
;AltTab

;;make tab work with q
;q & tab::Send {tab}
;1 & tab::Send {tab}
;w & tab::Send {tab}

;scroll wheels and mouse side buttons move it
#If GetKeyState("Tab", "P")
    WheelUp::Left
    WheelDown::Right
    XButton1::Left
    XButton2::Right
#If
