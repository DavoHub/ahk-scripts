!/::
		Gui, HoldKeys:Destroy
		Gui, HoldKeys:Add, Text, w500  +Center, ENTER KEYS
		Gui, HoldKeys:Add, Edit, wp vKeys
		Gui, HoldKeys:Add, Button, wp gStart, Start 
		Gui, HoldKeys:Show
		Return
		
		
		Start:
		Gui, HoldKeys:Submit
		
		Loop 50
		{
			Send % Keys
			Sleep 100
		}

		Return