	Title := "Title"
	Prompt := "Prompt"
	HIDE := 0
	Width := 58
	Height := 158
	X := (A_ScreenWidth/2)
	Y := (A_ScreenHeight/2)
	Font := ""
	Timeout := 10
	Default := ""
	
	InputBox, UserInput, % Title, % Prompt, % HIDE, % Width, % Height, % X, % Y, % Font, % Timeout, % Default
	
	MsgBox, % "You entered " UserInput