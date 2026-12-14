; Create the popup menu by adding some items to it.
Menu, MyMenu, Add, Item&1 Ctrl+n, MenuHandler1
Menu, MyMenu, Add, Item&2 Ctrl+m, MenuHandler2
Menu, MyMenu, Add  ; Add a separator line.

; Create another menu destined to become a submenu of the above menu.
Menu, Submenu1, Add, Item&1 Ctrl+o, MenuHandlerS1
Menu, Submenu1, Add, Item&2 Ctrl+p, MenuHandlerS2

; Create a submenu in the first menu (a right-arrow indicator). When the user selects it, the second menu is displayed.
Menu, MyMenu, Add, My &Submenu, :Submenu1

Menu, MyMenu, Add  ; Add a separator line below the submenu.
Menu, MyMenu, Add, Item&3 Ctrl+q, MenuHandler3  ; Add another menu item beneath the submenu.
return  ; End of script's auto-execute section.

^n::
MenuHandler1:
ThisMenuItem = Item1
ThisMenu = MyMenu
MsgBox You selected %ThisMenuItem% from the menu %ThisMenu%.
return

^m::
MenuHandler2:
ThisMenuItem = Item2
ThisMenu = MyMenu
MsgBox You selected %ThisMenuItem% from the menu %ThisMenu%.
return

^o::
MenuHandlerS1:
ThisMenuItem = Item1
ThisMenu = Submenu1
MsgBox You selected %ThisMenuItem% from the menu %ThisMenu%.
return

^p::
MenuHandlerS2:
ThisMenuItem = Item2
ThisMenu = Submenu1
MsgBox You selected %ThisMenuItem% from the menu %ThisMenu%.
return

^q::
MenuHandler3:
ThisMenuItem = Item3
ThisMenu = MyMenu
MsgBox You selected %ThisMenuItem% from the menu %ThisMenu%.
return


#z::Menu, MyMenu, Show  ; i.e. press the Win-Z hotkey to show the menu.