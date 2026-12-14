CoordMode ToolTip

$Ctrl::
  Taps++
  SetTimer CtrlClick,-200
Return

#If (Flag=1)
Tab::Send ^c
#If (Flag=2)
Tab::Send ^v
#If

CtrlClick(){
  Global Static Flag,Taps
  Flag:=(Taps=2)?((Flag=1)?0:1):(Taps=3)?((Flag=2)?0:2):0
  If (Taps>1){
    tTab:=(!Flag)?"Tab.":(Flag=1)?"Copy.":"Paste."
    ToolTip % "Tab: " tTab,0,A_ScreenHeight
    SetTimer ClearTT,-500
  }
  Taps:=0
}

ClearTT(){
  ToolTip
}