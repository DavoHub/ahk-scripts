/*
Title: Tooltip Library v0.0.2

Group: Overview

Tooltips are small informational windows that appear automatically, or pop up,
when the user pauses the mouse pointer over a GUI control or some other window
boundary.  The tooltip window disappears when the user clicks a mouse button,
moves the pointer away from the control/boundary, or automatically after a few
seconds.  This library was created to give the AutoHotkey developer better
access to the tooltip control.

*History*
=========
According to some anecdotal history that I found on Wikipedia, the term
"tooltip' originally came from older Microsoft applications (like Microsoft Word
95), which had a toolbar where moving the mouse over the buttons (the toolbar
icons) displayed a short description of the function of the tool in the toolbar.
A tooltip is now a general purpose GUI control but many of the "tool" terms
remain.

*Terminology*
=============
The terms used to describe the attributes of a tooltip or the actions performed
on a tooltip can sometimes be nonsensical, ambiguous, or contradictory.  The
following are a few terms that may have multiple or conflicting definitions.
These terms are used throughout the library.

Term(s) - *Definition*

Activate, Deactivate - In general, "activate" means to show a tooltip and
    "deactivate" means to close or hide a tooltip.  However, for the entire
    tooltip control, "activate" means to enable tooltips to be shown and
    "deactivate" means to disable tooltips from being shown.

Monitor, Monitoring - A description of the library feature that allows the
    application to respond to certain tooltip notifications.

Pop - For tracking tooltips, "pop" means to close the tooltip window.  For
    tooltips attached to a GUI control or window boundary, "pop" means to
    deactivate or hide the tooltip window.  In general, tooltips attached to a
    GUI control or boundary are automatically closed.  The word "pop" is a play
    on words, like what someone with a needle might do to a balloon.  One type
    of tooltip is a balloon tooltip and so... "pop" (balloon) tooltip can be
    interpreted as to "close" a tooltip.  This definition is what the "Pop"
    portion of "AutoPopDelayTime" means. Not to be confused with "Popup" or
    "Pop-Up".

PopUp - To show the tooltip window.  Not to be confused with "Pop".

Tool -  A subcomponent of a tooltip control that contains the text for the
    tooltip.  A tooltip control may have more than one tool.  The term "tool"
    is a leftover from the days when the tooltip control was only used by the
    toolbar control.

.

*Understanding Tooltips*
========================
A tooltip is composed of a "tooltip control" and at least one "tool".  A tooltip
control is a standard Microsoft GUI control and it determines most attributes of
the tooltip window including font, color, delay times, etc.  A tool is a
subcomponent of the tooltip control and contains the text of the tooltip and a
few other attributes that determine how the tooltip is displayed.  A tooltip
control can have more than one tool but if more than one, each tool must have
unique attributes that attach the tool to a specific window and/or GUI control.
All tools inherit the attributes of the tooltip control so if different
attributes are required (Ex: One tooltip with a green background, another with a
monospaced font, etc.), multiple tooltip controls must be created.

*Tooltip Types*
===============
From a developer perspective, there are two types of tooltips: Tracking and
Non-tracking.

_Tracking tooltips_ are tooltips created with the TTF_TRACK flag. They are
designed to be positioned independently and/or follow (i.e. track) the mouse
pointer.  They may or may not be attached to a specific GUI control and/or
window.  The application is responsible for all actions of a tracking tooltip
including activating and deactivating the tooltip (TTM_TRACKACTIVATE message)
and positioning the tooltip (TTM_TRACKPOSITION message).

Note: The AutoHotkey <Tooltip at
http://www.autohotkey.com/docs/commands/ToolTip.htm> command creates a limited
tracking tooltip. The tooltip is activated when the command is called with
parameters and remains activated until the command is called again without
parameters or until the the script ends. The position of the tooltip is
determined by the X and/or Y parameters of the command or if not defined, the
tooltip is positioned near the mouse pointer.

_Non-tracking tooltips_ (tooltips created _without_ the TTF_TRACK flag) are
designed to be attached to a specific GUI control or some boundary within a
window.  Once created, no additional intervention from the application is
required.  When the mouse pointer hovers over the control or boundary, the
tooltip will automatically activate.  The position of the tooltip will be
relative to the mouse pointer.  The tooltip is deactivated when the user clicks
a mouse button, moves the pointer away from the control/boundary, or
automatically after a few seconds.

*Tooltip Shapes*
================
From an end-user perspective, there are #####


*Helper Functions*
==================
This library includes one or more "helper" functions.  These are somewhat
non-standard functions that may or may not be useful to the developer in certain
situations.  As opposed to add-on functions, these functions remain in the core
library because they are small and relatively simple.  If circumstances and/or
functionality change, a helper function may be repackaged as an add-on function.

*Requirements*
==============
The minimum supported operating system is Windows 2000.  Exceptions, if any, are
noted in the documentation written for each function.

This library can be used on all versions of AutoHotkey including AutoHotkey
Basic/Classic and AutoHotkey v1.1+ (32 and 64 bit).

Group: Links

    Tooltip Control Reference (Windows)
    - <http://msdn.microsoft.com/en-us/library/windows/desktop/ff486069(v=vs.85).aspx>

Group: Functions
*/

;------------------------------
;
; Function: TTM_Activate
;
; Description:
;
;   Activates or deactivates a tooltip control.
;
; Parameters:
;
;   p_Activate - Set to TRUE (the default) to activate the tooltip or to FALSE
;       to deactivate the tooltip.
;
; Remarks:
;
;   By default, a tooltip control is activated (enabled) after it has been
;   created.
;
;-------------------------------------------------------------------------------
TTM_Activate(hTT,p_Activate=True)
    {
    Static TTM_ACTIVATE:=0x401                          ;-- WM_USER + 1
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_ACTIVATE,p_Activate,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_AddTool
;
; Description:
;
;   Registers a tool with a tooltip control.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   p_Flags - [Advanced Feature] Additional TOOLINFO uFlags. [Optional]  The
;       default is null (no additional flags).  See the *Remarks* section for
;       more information.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
;   For this function, the value of the TOOLINFO uFlags member is automatically
;   determined by the parameter values.  Although the flags set using this
;   method will handle the needs of most developers, there are a few flags that
;   could provide additional value.  The p_Flags parameter is used to _add_
;   additional flags to TOOLINFO uFlags member.  See the function's static
;   variables for a list of possible flag values.  Warning: This is an advanced
;   feature.  Including invalid or conflicting flags may produce unexpected
;   results.  Be sure to test thoroughly.
;
;-------------------------------------------------------------------------------
TTM_AddTool(hTT,hControl,hWindow,p_Text,p_Flags="")
    {
    Static Dummy0944

          ;-- TOOLINFO uFlags
          ,TTF_IDISHWND:=0x1
                ;-- Indicates that the uId member is the window handle to the
                ;   tool.  If this flag is not set, uId is the identifier of the
                ;   tool.

          ,TTF_CENTERTIP:=0x2
                ;-- Centers the ToolTip window below the tool specified by the
                ;   uId member.

          ,TTF_RTLREADING:=0x4
                ;-- Indicates that the tooltip text will be displayed in the
                ;   opposite direction to the text in the parent window.

          ,TTF_SUBCLASS:=0x10
                ;-- Indicates that the ToolTip control should subclass the
                ;   window for the tool in order to intercept messages, such
                ;   as WM_MOUSEMOVE.  If you do not set this flag, you must use
                ;   the TTM_RELAYEVENT message to forward messages to the
                ;   ToolTip control.  For a list of messages that a ToolTip
                ;   control processes, see TTM_RELAYEVENT.

          ,TTF_TRACK:=0x20
                ;-- Positions the ToolTip window next to the tool to which it
                ;   corresponds and moves the window according to coordinates
                ;   supplied by the TTM_TRACKPOSITION messages.  You must
                ;   activate this type of tool using the TTM_TRACKACTIVATE
                ;   message.

          ,TTF_ABSOLUTE:=0x80
                ;-- Positions the ToolTip window at the same coordinates as
                ;   provided by TTM_TRACKPOSITION. You must use this flag with
                ;   the TTF_TRACK flag.

          ,TTF_TRANSPARENT:=0x100
                ;-- Causes the ToolTip control to forward mouse event messages
                ;   to the parent window. This forwarding is limited to mouse
                ;   events that occur within the bounds of the ToolTip window.

          ,TTF_PARSELINKS:=0x1000
                ;-- Indicates that links in the tooltip text should be parsed.
                ;   Windows XP+

          ;-- Messages
          ,TTM_ADDTOOLA:=0x404                          ;-- WM_USER + 4
          ,TTM_ADDTOOLW:=0x432                          ;-- WM_USER + 50

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- ##### Under construction
    ;-- Set uFlags
    uFlags:=0
    if p_Flags
        if p_Flags is Integer
            uFlags|=p_Flags

;;;;;    ;-- ##### Experimental
;;;;;    uFlags|=TTF_CENTERTIP
;;;;;    ;-- ##### End experimental
    
    if hControl
        uFlags|=TTF_IDISHWND|TTF_SUBCLASS

;;;;;    outputdebug uFlags=%uFlags%
    ;-- ##### End construction

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(uFlags,  TOOLINFO,4,"UInt")                  ;-- uFlags
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId
    NumPut(&p_Text, TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
        ;-- lpszText

    ;-- Add tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_ADDTOOLW:TTM_ADDTOOLA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel    
    }


;------------------------------
;
; Function: TTM_AddToolForRect
;
; Description:
;
;   Registers a boundary-specific tool with a tooltip control.
;
; Parameters:
;
;   hControl - The handle to GUI control.  Set to 0 if no control is to be
;       specified.  ##### Wording.
;
;   hWindow - Handle to the window that contains the tool. 
;
;   p_Text - Tooltip text.
;
;   RECT - Variable that contains the RECT structure.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
/*
  #####
  Not sure if this function will work if a non-zero hControl value is specified.
  Under most circumstances, the TTF_IDISHWND and TTF_SUBCLASS flags are added
  when a non-zero hControl is specified (##### not added here (yet)). The RECT
  member of the TOOLINFO structure is ignored if the TTF_IDISHWND flag is used.
  Need to test.
  #####
*/
;-- ##### Under construction/Experimental
;-- ##### Mostly working.  Need to confirm the flags
TTM_AddToolForRect(hTT,hControl,hWindow,p_Text,ByRef RECT)
    {
    Static Dummy8942

          ;-- TOOLINFO uFlags
          ,TTF_IDISHWND:=0x1
                ;-- Indicates that the uId member is the window handle to the
                ;   tool.  If this flag is not set, uId is the identifier of the
                ;   tool.

          ,TTF_CENTERTIP:=0x2
                ;-- Centers the ToolTip window below the tool specified by the
                ;   uId member.

          ,TTF_RTLREADING:=0x4
                ;-- Indicates that the tooltip text will be displayed in the
                ;   opposite direction to the text in the parent window.

          ,TTF_SUBCLASS:=0x10
                ;-- Indicates that the ToolTip control should subclass the
                ;   window for the tool in order to intercept messages, such
                ;   as WM_MOUSEMOVE. If you do not set this flag, you must use
                ;   the TTM_RELAYEVENT message to forward messages to the
                ;   ToolTip control.  For a list of messages that a ToolTip
                ;   control processes, see TTM_RELAYEVENT.

          ,TTF_TRACK:=0x20
                ;-- Positions the ToolTip window next to the tool to which it
                ;   corresponds and moves the window according to coordinates
                ;   supplied by the TTM_TRACKPOSITION messages. You must
                ;   activate this type of tool using the TTM_TRACKACTIVATE
                ;   message.

          ,TTF_ABSOLUTE:=0x80
                ;-- Positions the ToolTip window at the same coordinates as
                ;   provided by TTM_TRACKPOSITION. You must use this flag with
                ;   the TTF_TRACK flag.

          ,TTF_TRANSPARENT:=0x100
                ;-- Causes the ToolTip control to forward mouse event messages
                ;   to the parent window. This forwarding is limited to mouse
                ;   events that occur within the bounds of the ToolTip window.

          ,TTF_PARSELINKS:=0x1000
                ;-- Indicates that links in the tooltip text should be parsed.
                ;   Windows XP+

          ;-- Messages
          ,TTM_ADDTOOLA:=0x404                          ;-- WM_USER + 4
          ,TTM_ADDTOOLW:=0x432                          ;-- WM_USER + 50

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- ##### Under construction
    ;-- Set uFlags
    uFlags:=TTF_SUBCLASS
;;;;;    uFlags:=0
;;;;;    if p_Flags
;;;;;        if p_Flags is Integer
;;;;;            uFlags|=p_Flags
;;;;;    
;;;;;;;;;;    if hWindow
;;;;;;;;;;        uFlags|=TTF_SUBCLASS
;;;;;
;;;;;    if hControl
;;;;;        uFlags|=TTF_IDISHWND|TTF_SUBCLASS

    ;-- ##### End construction

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(uFlags,  TOOLINFO,4,"UInt")                  ;-- uFlags
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId

    DllCall("CopyRect",PtrType,&TOOLINFO+((A_PtrSize=8) ? 24:16),PtrType,&RECT)
        ;-- RECT

    NumPut(&p_Text, TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
        ;-- lpszText

    ;-- Add tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_ADDTOOLW:TTM_ADDTOOLA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel    
    }


;------------------------------
;
; Function: TTM_AddToolForClientArea
;
; Description:
;
;   Registers a tool with a tooltip control.  The boundary for the tool is the
;   client area of the specified window.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <TTM_AddToolForRect>
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
TTM_AddToolForClientArea(hTT,hControl,hWindow,p_Text)
    {
    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Collect the client RECT of the window
    VarSetCapacity(RECT,16,0)
    DllCall("GetClientRect",PtrType,hWindow,PtrType,&RECT)

    ;-- Add tool
    Return TTM_AddToolForRect(hTT,hControl,hWindow,p_Text,RECT)
    }


;------------------------------
;
; Function: TTM_AddTrackingTool
;
; Description:
;
;   Same as <TTM_AddTool> except that the TTF_TRACK and TTF_ABSOLUTE flags are
;   automatically added.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <TTM_AddTool>
;
; Remarks:
;
;   The parameters for this function are the same as for <TTM_AddTool>.  See the
;   *TTM_AddTool* function for more information.
;
;-------------------------------------------------------------------------------
TTM_AddTrackingTool(hTT,hControl,hWindow,p_Text,p_Flags="")
    {
    Static Dummy1567

          ;-- Messages
          ,TTF_TRACK   :=0x20
          ,TTF_ABSOLUTE:=0x80

    l_Flags:=TTF_TRACK|TTF_ABSOLUTE
    if p_Flags is Integer
        l_Flags|=p_Flags

    Return TTM_AddTool(hTT,hControl,hWindow,p_Text,l_Flags)
    }


TTM_ADJUSTRECT(hTT)
    {
    Static TTM_ADJUSTRECT:=0x41F                        ;-- WM_USER + 31
    }


;------------------------------
;
; Function: TTM_CreateBallonTooltip
;
; Description:
;
;   Same as <TTM_CreateTooltip> except that the TTS_BALLOON and 
;   TTS_USEVISUALSTYLE styles are automatically added.
;
; Returns:
;
;   The handle to the Tooltip control.
;
; Calls To Other Functions:
;
; * <TTM_CreateTooltip>
;
; Remarks:
; 
; * This function is just a shell call to <TTM_CreateTooltip>.  The parameters,
;   requirements, and return values are the same.  See the *TTM_CreateTooltip*
;   function for more information.
;
; * The TTS_CLOSE style is _not_ automatically added by this function.  If a
;   Close button for the balloon tooltip is desired, be sure to add the style
;   to the p_Style parameter.
;
;-------------------------------------------------------------------------------
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
TTM_CreateBalloonTooltip(hParent=0,p_Style="")
    {
    Static Dummy3888

          ;-- Tooltip styles
          ,TTS_BALLOON:=0x40
                ;-- Indicates that the tooltip control has the appearance of a
                ;   cartoon "balloon," with rounded corners and a stem pointing
                ;   to the item.

          ,TTS_CLOSE:=0x80
                ;-- Displays a Close button on the tooltip.  Valid only when the
                ;   tooltip has the TTS_BALLOON style and a title.
                ;   #####  Observation: A title is required but the TTS_BALLOON
                ;   style is not.

          ,TTS_USEVISUALSTYLE:=0x100
                ;-- Uses themed hyperlinks.  The theme will define the styles
                ;   for any links in the tooltip.  This style always requires
                ;   TTF_PARSELINKS to be set.

    ;-- Style
    l_Style:=TTS_BALLOON|TTS_USEVISUALSTYLE
    if p_Style is Integer
        l_Style|=p_Style

    ;-- Create tooltip
    Return TTM_CreateTooltip(hParent,l_Style)
    }


;------------------------------
;
; Function: TTM_CreateTooltip
;
; Description:
;
;   Creates a tooltip control.
;
; Parameters:
;
;   hParent - Handle to a parent window. [Optional].  If specified, the tooltip
;       control will be owned by the specified window and will automatically be
;       destroyed if/when the parent window is destroyed.  If not specified (the
;       default), the window is attached to the desktop.  See the *Remarks*
;       section for more information.
;
;   p_Style - [Advanced feature] Style(s) to _add_ to the predetermined list of
;       styles. [Optional] See the *Remarks* section for more information.
;
; Returns:
;
;   The handle to the Tooltip control.
;
; Remarks:
;
; * The function uses a predetermined list of styles when creating a tooltip.
;   Although the default styles will handle the needs of most developers, there
;   are a few styles that could add additional value.  The p_Style parameter is
;   used to _add_ one or more additional styles.  See the function's static
;   variables for a list of possible style values.  Warning: This is an advanced
;   feature.  Including invalid or conflicting styles may produce unexpected
;   results.  Be sure to test thoroughly.
;
; * Use <TTM_DestroyTooltip> to destroy the tooltip control.
;
; * Tooltips that will monitored must contain a valid parent window.  If no
;   logical parent window exists, <TTM_GetScriptDebugWindow> can be used to find
;   the script's default window.
;
;-------------------------------------------------------------------------------
TTM_CreateTooltip(hParent=0,p_Style="")
    {
    Static Dummy7366

          ;-- Misc. constants
          ,CW_USEDEFAULT:=0x80000000
          ,HWND_DESKTOP :=0

          ;-- Tooltip styles
          ,TTS_ALWAYSTIP:=0x1
                ;-- Indicates that the ToolTip control appears when the cursor
                ;   is on a tool, even if the ToolTip control's owner window is
                ;   inactive.  Without this style, the ToolTip appears only when
                ;   the tool's owner window is active.

          ,TTS_NOPREFIX:=0x2
                ;-- Prevents the system from stripping ampersand characters from
                ;   a string or terminating a string at a tab character.
                ;   Without this style, the system automatically strips
                ;   ampersand characters and terminates a string at the first
                ;   tab character.  This allows an application to use the same
                ;   string as both a menu item and as text in a ToolTip control.

          ,TTS_NOANIMATE:=0x10
                ;-- Disables sliding tooltip animation on Windows 98 and Windows
                ;   2000 systems.  This style is ignored on earlier systems.

          ,TTS_NOFADE:=0x20
                ;-- Disables fading tooltip animation on Windows 2000 systems.
                ;   This style is ignored on earlier Windows NT systems, and on
                ;   Windows 95 and Windows 98.

          ,TTS_BALLOON:=0x40
                ;-- Indicates that the tooltip control has the appearance of a
                ;   cartoon "balloon," with rounded corners and a stem pointing
                ;   to the item.

          ,TTS_CLOSE:=0x80
                ;-- Displays a Close button on the tooltip.  Valid only when the
                ;   tooltip has the TTS_BALLOON style and a title.
                ;   #####  Observation: A title is required but the TTS_BALLOON
                ;   style is not.

          ,TTS_USEVISUALSTYLE:=0x100
                ;-- Uses themed hyperlinks.  The theme will define the styles
                ;   for any links in the tooltip.  This style always requires
                ;   TTF_PARSELINKS to be set.

          ,WS_EX_TOOLWINDOW:=0x80
                ;-- The window is intended to be used as a floating toolbar.
                ;   According to the Microsoft documentation, this style is
                ;   automatically added to the tooltip control regardless of
                ;   whether it is specified or not.

          ,WS_POPUP:=0x80000000
                ;-- The windows is a pop-up window. This style cannot be used
                ;   with the WS_CHILD style.

          ;-- Extended styles
          ,WS_EX_TOPMOST:=0x8
                ;-- Specifies that a window created with this style should be
                ;   placed above all nontopmost windows and stay above them even
                ;   when the window is deactivated.

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Style
    l_Style:=WS_POPUP|TTS_ALWAYSTIP|TTS_NOPREFIX
    if p_Style is Integer
        l_Style|=p_Style

    ;-- Create Tooltip window
    hTT:=DllCall("CreateWindowEx"
            ,"UInt",WS_EX_TOPMOST                       ;-- dwExStyle
            ,"Str","TOOLTIPS_CLASS32"                   ;-- lpClassName
            ,PtrType,0                                  ;-- lpWindowName
            ,"UInt",l_Style                             ;-- dwStyle
            ,"UInt",CW_USEDEFAULT                       ;-- x
            ,"UInt",CW_USEDEFAULT                       ;-- y
            ,"UInt",CW_USEDEFAULT                       ;-- nWidth
            ,"UInt",CW_USEDEFAULT                       ;-- nHeight
            ,PtrType,hParent                            ;-- hWndParent
            ,PtrType,0                                  ;-- hMenu
            ,PtrType,0                                  ;-- hInstance
            ,PtrType,0                                  ;-- lpParam
            ,PtrType)                                   ;-- Return type

    ;-- Set the maximum width for the tooltip window
    TTM_SetMaxTipWidth(hTT,A_ScreenWidth)
        ;-- This step sets the maximum tip width to the width of the primary
        ;   monitor.  Setting the maximum tip width to any value other than the
        ;   default (-1) allows the developer to create a hard line break by
        ;   including a NL (newline) character (i.e. "`n") within the tooltip
        ;   text.

    ;-- Return to sender
    Return hTT
    }


;------------------------------
;
; Function: TTM_DelTool
;
; Description:
;
;   Removes a tool from a tooltip control.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;-------------------------------------------------------------------------------
TTM_DelTool(hTT,hControl=0,hWindow=0)
    {
    Static TTM_DELTOOLA:=0x405                          ;-- WM_USER + 5
          ,TTM_DELTOOLW:=0x433                          ;-- WM_USER + 51

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId

    ;-- Delete tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_DELTOOLW:TTM_DELTOOLA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_DestroyTooltip
;
; Description:
;
;   Destroys a tooltip control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * A thread cannot use the DestroyWindow API to destroy a window created by a
;   different thread.
;
; * If a tooltip control is owned by another window, the control will
;   automatically be destroyed if/when the parent window is destroyed.
;
;-------------------------------------------------------------------------------
TTM_DestroyTooltip(hTT)
    {
    Return DllCall("DestroyWindow",(A_PtrSize=8) ? "Ptr":"UInt",hTT) ? True:False
    }


TTM_ENUMTOOLS(hTT)
    {
    Static TTM_ENUMTOOLSA:=0x40E                        ;-- WM_USER + 14
          ,TTM_ENUMTOOLSW:=0x43A                        ;-- WM_USER + 58
    }


;------------------------------
;
; Function: TTM_GetAutoHotkeyTooltip
;
; Description:
;
;   Retrieves information about the tooltip(s) created by the AutoHotkey
;   <Tooltip at http://www.autohotkey.com/docs/commands/ToolTip.htm> command.
;
; Type:
;
;   Helper function.
;
; Parameters:
;
;   p_Cmd - Command.  Valid values include the following:
;
;       (start code)
;       Value   Action
;       -----   ------
;       ID      Get the handle to the first (or only) tooltip that matches the 
;               search parameter(s).
;   
;       Count   Count all of the tooltips that match the search critiera.
;       (end)
;
;   p_IncludeText - If null (the default), all tooltips are included, otherwise
;       only tooltips that contain the specified text are included.
;
;   p_ExcludeText - If null (the default), no tooltips are excluded, otherwise
;       all tooltips that contain the specified text are excluded.  Note: This
;       test is performed last and therefore has precedence.
;
;   p_CaseSense - If set to FALSE (the default), the include and exclude tests
;       will not be case sensitive .  If set to TRUE, these tests will be case
;       sensitive.
;
; Returns:
;
;   If p_Cmd is "ID", the first handle that matches the search criteria is
;   returned.  If p_Cmd is "Count", the total number of tooltips that matches
;   the search critira is returned.  If not successful, i.e. no matching
;   tooltips, FALSE is returned.   
;
; Calls To Other Functions:
;
; * <TTM_GetText>
;
; Remarks:
;
; * This is a limited-use function that can be used to get the handle to a
;   tooltip that was created using the AutoHotkey
;   <Tooltip at http://www.autohotkey.com/docs/commands/ToolTip.htm> command.
;   However, this function can't tell the difference between tooltips created by
;   the AutoHotkey *Tooltip* command amd tooltips created by this library so
;   care should be take when using this function.  If needed, the p_IncludeText
;   and/or p_ExcludeText parameters can be used to find the desired tooltip.
;
; * Only tooltips created by the current process are evaluated.
;
;-------------------------------------------------------------------------------
TTM_GetAutoHotkeyTooltip(p_Cmd="ID",p_IncludeText="",p_ExcludeText="",p_CaseSense=False)
    {
    ;-- Initialize 
    hTT    :=0
    l_Count:=0
    StringUpper p_Cmd,p_Cmd
    
    ;-- Get the current process ID (value loaded to ErrorLevel)
    Process Exist
    
    ;-- Find tooltip(s)
    WinGet l_IDList,List,ahk_pid %ErrorLevel%
    Loop %l_IDList%
        {
        WinGetClass l_Class,% "ahk_ID " . l_IDList%A_Index%
        if (l_Class="tooltips_class32")
            {
            hTT:=l_IDList%A_Index%

            ;-- Include and/or exclude parameters?
            if (StrLen(p_IncludeText) or StrLen(p_ExcludeText))
                {
                ;-- Get the tooltip text
                ;   Programming note: Tooltips created via the AutoHotkey 
                ;   "Tooltip" command are tracking tooltips that are created
                ;   without any attachment to a window or a control.
                l_Text:=TTM_GetText(hTT)

                ;-- Include?
                if StrLen(p_IncludeText)
                    if not InStr(l_Text,p_IncludeText,p_CaseSense)
                        {
                        hTT:=0
                        Continue
                        }

                ;-- Exclude?
                if StrLen(p_ExcludeText)
                    if InStr(l_Text,p_ExcludeText,p_CaseSense)
                        {
                        hTT:=0
                        Continue
                        }
                }

            ;-- We've made it this far.  Valid tooltip.
            l_Count++

            ;-- Are we done or should we keep looking?
            if (p_CMD="ID")
                Break
            }
        }

    ;-- Return to sender
    if (p_CMD="ID")
        Return hTT
     else
        Return l_Count
    }


;------------------------------
;
; Function: TTM_GetAutoPopDelayTime
;
; Description:
;
;   Retrieves the pop-up duration currently set for a tooltip control.
;
; Calls To Other Functions:
;
; * <TTM_GetDelayTime>
;
;-------------------------------------------------------------------------------
TTM_GetAutoPopDelayTime(hTT)
    {
    Static TTDT_AUTOPOP:=2
    Return TTM_GetDelayTime(hTT,TTDT_AUTOPOP)
    }


;------------------------------
;
; Function: TTM_GetBubbleSize
;
; Description:
;
;   Retrieves the width and height of a tracking tooltip.
;
; Parameters:
;
;   r_Width, r_Height - Output variables. [Optional]
;
; Returns:
;
;   The width of the tooltip in the low word and the height in the high word if
;   successful, otherwise FALSE.
;
;   If the output variables have been defined (r_Width and r_Height), the
;   width and height of the tooltip window are stored in these variables. 
;
; Remarks:
;
;   WARNING: This message will generate an access violation (AutoHotkey will
;   crash) if sent when a tooltip window is not showing.  Be sure to activate
;   the tooltip <TTM_TrackActivate> before sending this message.  If unsure
;   whether the tooltip has been activated (is showing) or not, use
;   <TTM_IsShowing> or similar test before sending this message.
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
/*
  Remarks:
  Observations:
  * The TTM_GETBUBBLESIZE message fails (returns FALSE) if the current tool does
    not have the TTF_TRACK flag.  ##### Need to re-test this observation.

  * This message returns accurate values under most circumstances however, if
    the tooltip includes a title (with or without an icon), the values returned
    are no longer accurate.  In my tests, the width returned was 20 pixels less
    than the actual width and the height was 16 pixels less than the actual
    height.  Important: These are just observations.  Your results will vary.
*/
TTM_GetBubbleSize(hTT,ByRef r_Width="",ByRef r_Height="")
    {
    Static Dummy4676
;;;;;          ,TOOLINFO

          ;-- Message
          ,TTM_GETBUBBLESIZE:=0x41E                     ;-- WM_USER + 30

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
;;;;;    VarSetCapacity(r_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    NumPut(cbSize,TOOLINFO,0,"UInt")                    ;-- cbSize
;;;;;    NumPut(&r_Text,TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
;;;;;        ;-- lpszText

    ;-- Get bubble size
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETBUBBLESIZE,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- Extract values
    if ErrorLevel
        {
        r_Width :=ErrorLevel&0xFFFF                     ;-- LOWORD
        r_Height:=ErrorLevel>>16                        ;-- HIWORD
        outputdebug Function: %A_ThisFunc% - Width=%r_Width%, Height=%r_Height%
        Return ErrorLevel
        }
     else
        {
        r_Width:=r_Height:=0
        outputdebug Function: %A_ThisFunc% - Message returned FALSE
        Return False
        }
    }


;------------------------------
;
; Function: TTM_GetCurrentTool
;
; Description:
;
;   Retrieves the information for the current tool in a tooltip control.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Returns:
;
;   Address of TOOLINFO structure (tests as TRUE) if successful, otherwise
;   FALSE.
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
/*
  ##### Haven't figured out when/where/why to use this function.  Need to figure
  out a practical use for this function and then create an example.

  ##### Reliability of this message is in question.  See the comments in the
  TTM_IsCurrentTool function for more information.
*/
TTM_GetCurrentTool(hTT,ByRef hControl=0,ByRef hWindow=0,ByRef r_Text="")
    {
    Static Dummy6427
          ,MaxTCHARs:=32768
          ,TOOLINFO

          ;-- Messages
          ,TTM_GETCURRENTTOOLA:=0x40F                   ;-- WM_USER + 15
          ,TTM_GETCURRENTTOOLW:=0x43B                   ;-- WM_USER + 59

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    VarSetCapacity(r_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    NumPut(cbSize, TOOLINFO,0,"UInt")                   ;-- cbSize
    NumPut(&r_Text,TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
        ;-- lpszText

    ;-- Get current tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_GETCURRENTTOOLW:TTM_GETCURRENTTOOLA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- Extract values
    if ErrorLevel
        {
        hWindow :=NumGet(TOOLINFO,8,PtrType)            ;-- hwnd
        hControl:=NumGet(TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
            ;-- uId
        VarSetCapacity(r_Text,-1)
            ;-- Ensure that the internally-stored length is set correctly
        Return &TOOLINFO
        }
     else
        {
        hControl:=hWindow:=0
        r_Text:=""
        Return False
        }
    }


;------------------------------
;
; Function: TTM_GetDelayTime
;
; Description:
;
;   Retrieves the initial, pop-up, and reshow durations currently set for a
;   tooltip control.
;
; Parameters:
;
;   p_Flag - Tooltip delay flag.  See the function's static variables for a list
;       of possible values.
;
; Returns:
;
;   The specified duration in milliseconds.
;
;-------------------------------------------------------------------------------
TTM_GetDelayTime(hTT,p_Flag)
    {
    Static Dummy8884

          ;-- Tooltip delay time constants
          ,TTDT_RESHOW:=1
                ;-- Retrieve the amount of time it takes for subsequent tooltip
                ;   windows to appear as the pointer moves from one tool to
                ;   another.

          ,TTDT_AUTOPOP:=2
                ;-- Retrieve the amount of time the tooltip window remains
                ;   visible if the pointer is stationary within a tool's
                ;   bounding rectangle.

          ,TTDT_INITIAL:=3
                ;-- Retrieve the amount of time the pointer must remain
                ;   stationary within a tool's bounding rectangle before the
                ;   tooltip window appears.

          ;-- Message
          ,TTM_GETDELAYTIME:=0x415                      ;-- WM_USER + 21

    ;-- Get/Return delay time
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETDELAYTIME,p_Flag,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel    
    }


;------------------------------
;
; Function: TTM_GetFont
;
; Description:
;
;   Retrieves the font with which the Tooltip control is currently drawing its
;   text.
;
; Returns:
;
;   The handle to the font (HFONT) used by the Tooltip control or 0 if using the
;   the system font.
;
;-------------------------------------------------------------------------------
TTM_GetFont(hTT)
    {
    Static WM_GETFONT:=0x31
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage WM_GETFONT,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel    
    }


;------------------------------
;
; Function: TTM_GetInitialDelayTime
;
; Description:
;
;   Retrieves the initial delay duration currently set for a tooltip control.
;
; Calls To Other Functions:
;
; * <TTM_GetDelayTime>
;
;-------------------------------------------------------------------------------
TTM_GetInitialDelayTime(hTT)
    {
    Static TTDT_INITIAL:=3
    Return TTM_GetDelayTime(hTT,TTDT_INITIAL)
    }


;------------------------------
;
; Function: TTM_GetMargin
;
; Description:
;
;   Retrieves the top, left, bottom, and right margins set for a tooltip window.
;   A margin is the distance, in pixels, between the tooltip window border and
;   the text contained within the tooltip window.
;
; Parameters:
;
;   r_Left..r_Bottom - Output variables. [Optional]
;
; Returns:
;
;   The address to a RECT structure that contains the tooltip margins.  
;
;   If defined, the output variables (r_Left..r_Bottom) are updated to contain
;   the tooltip margins.
;
; Remarks:
;
;   All four margins default to zero when the tooltip control is created.
;
;-------------------------------------------------------------------------------
TTM_GetMargin(hTT,ByRef r_Left="",ByRef r_Top="",ByRef r_Right="",ByRef r_Bottom="")
    {
    Static Dummy0151
          ,RECT

          ;-- Message
          ,TTM_GETMARGIN:=0x41B                         ;-- WM_USER + 27

    ;-- Create and initialize RECT structure
    VarSetCapacity(RECT,16,0)

    ;-- Get margins
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETMARGIN,0,&RECT,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- Populate output variables and return
    r_Left  :=NumGet(RECT,0,"Int")
    r_Top   :=NumGet(RECT,4,"Int")
    r_Right :=NumGet(RECT,8,"Int")
    r_Bottom:=NumGet(RECT,12,"Int")
    Return &RECT
    }


;------------------------------
;
; Function: TTM_GetMaxTipWidth
;
; Description:
;
;   Retrieves the maximum tooltip width.
;
; Returns:
;
;   An integer value that represents the maximum tooltip width, in pixels.  If
;   no maximum width was set previously, -1 is returned.
;
;-------------------------------------------------------------------------------
TTM_GetMaxTipWidth(hTT)
    {
    Static TTM_GETMAXTIPWIDTH:=0x419                    ;-- WM_USER + 25
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETMAXTIPWIDTH,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;------------------------------
;
; Function: TTM_GetRECTValues
;
; Description:
;
;   Gets the individual values of a RECT structure.
;
; Parameters:
;
;   pRECT - Address to a RECT structure.
;
;   r_Left..r_Bottom - Output variables. [Optional]
;
; Returns:
;
;   A comma (",") delimited list of rectangle values in "Left,Top,Right,Bottom"
;   format.
;
;   If defined, the output variables (r_Left..r_Bottom) are updated with the
;   rectangle values.
;
;-------------------------------------------------------------------------------
TTM_GetRECTValues(pRECT,ByRef r_Left="",ByRef r_Top="",ByRef r_Right="",ByRef r_Bottom="")
    {
    r_Left  :=NumGet(pRECT+0,0,"Int")
    r_Top   :=NumGet(pRECT+0,4,"Int")
    r_Right :=NumGet(pRECT+0,8,"Int")
    r_Bottom:=NumGet(pRECT+0,12,"Int")
    Return r_Left . "," . r_Top . "," . r_Right . "," . r_Bottom
    }


;------------------------------
;
; Function: TTM_GetReshowDelayTime
;
; Description:
;
;   Retrieves the reshow duration currently set for a tooltip control.
;
; Calls To Other Functions:
;
; * <TTM_GetDelayTime>
;
;-------------------------------------------------------------------------------
TTM_GetReshowDelayTime(hTT)
    {
    Static TTDT_RESHOW:=1
    Return TTM_GetDelayTime(hTT,TTDT_RESHOW)
    }


;------------------------------
;
; Function: TTM_GetScriptDebugWindow
;
; Description:
;
;   Returns the handle to the script's built-in debug window.
;
; Type:
;
;   Helper function.
;
; Remarks:
;
;   Every AutoHotkey script creates a debug window that is used to display
;   script variables, key history, etc.  This window can be assigned as the
;   parent window of a dialog in the rare instance when a parent window does not
;   exist and a parent window is required (Ex: event monitoring).  Since the
;   debug window is not destroyed until the script is terminated, there is no
;   danger that a tooltip will be prematurely destroyed.
;
;-------------------------------------------------------------------------------
TTM_GetScriptDebugWindow()
    {
    Static hScriptDebugWindow

    ;-- Return saved value if already found
    if hScriptDebugWindow
        Return hScriptDebugWindow

    ;-- Use system variable if available (AutoHotkey v1.1.01+)
    if A_ScriptHwnd
        {
        hScriptDebugWindow:=A_ScriptHwnd
        Return hScriptDebugWindow
        }

    ;-- Initialize
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On

    ;-- Get the process ID for the current (this) script
    ;   Note: The process ID is returned in ErrorLevel
    Process Exist

    ;-- Generate a list of windows attached to the PID and find the one
    ;   generated by AHK for this script.  Note: This method ensures that only
    ;   the built-in AutoHotkey window is identified.
    ;
    WinGet l_Instance,List,ahk_pid %ErrorLevel%
    Loop %l_Instance%
        {
        hScriptDebugWindow:=l_Instance%A_Index%
        WinGetTitle l_WinTitle,% "ahk_id " . hScriptDebugWindow
        if (Instr(l_WinTitle,A_ScriptFullPath)=1)
            Break
        }

    ;-- Reset DetectHiddenWindows
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- Return to sender
    Return hScriptDebugWindow
    }


;------------------------------
;
; Function: TTM_GetText
;
; Description:
;
;   Retrieves the text for a specific tooltip tool.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Returns:
;
;   xxxxx
;
; Requirements:
;
;   xxxxx
;
; Calls To Other Functions:
;
; * <TTM_Unicode2ANSI>
;
; Remarks:
;
;   xxxxxx
;
; Programming notes:
;
; * To support Windows XP and earlier, the value of the wParam parameter
;   (TTM_GETTEXT message) is set to zero.  There is no way to predetermine the
;   required buffer size.
;
; * Due to a bug or a design restriction, the TTM_GETTEXTA message is never
;   used because it returns a maximum of 80 characters.
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
TTM_GetText(hTT,hControl=0,hWindow=0)
    {
    Static Dummy3071
          ,MaxTCHARs   :=32768

          ;-- Message
;;;;;          ,TTM_GETTEXTA:=0x40B                          ;-- WM_USER + 11
          ,TTM_GETTEXTW:=0x438                          ;-- WM_USER + 56

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    VarSetCapacity(l_Text,MaxTCHARs*2,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId
    NumPut(&l_Text, TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
        ;-- lpszText

    ;-- Get text
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETTEXTW,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- Return text
    if A_IsUnicode
        {
        VarSetCapacity(l_Text,-1)
        Return l_Text
        }
     else
        {
        TTM_Unicode2ANSI(&l_Text,aText)
        Return aText
        }
    }


;------------------------------
;
; Function: TTM_GetTipBkColor
;
; Description:
;
;   Retrieves the background color of the tooltip window.
;
; Parameters:
;
;   p_ConvertRGB - If TRUE (the default), the color is converted from BGR format
;       to RGB format.
;
;-------------------------------------------------------------------------------
TTM_GetTipBkColor(hTT,p_Convert2RGB=True)
    {
    Static TTM_GETTIPBKCOLOR:=0x416                     ;-- WM_USER + 22

    ;-- Get background color
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETTIPBKCOLOR,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    l_Color:=ErrorLevel    

    ;-- Convert to RGB if requested
    if p_Convert2RGB
        l_Color:=((l_Color&0xFF)<<16)+(l_Color&0xFF00)+((l_Color>>16)&0xFF)
    
    Return l_Color
    }


;------------------------------
;
; Function: TTM_GetTipTextColor
;
; Description:
;
;   Retrieves the text color in a tooltip window.
;
; Parameters:
;
;   p_ConvertRGB - If TRUE (the default), the color is converted from BGR format
;       to RGB format.
;
;-------------------------------------------------------------------------------
TTM_GetTipTextColor(hTT,p_Convert2RGB=True)
    {
    Static TTM_GETTIPTEXTCOLOR:=0x417                   ;-- WM_USER + 23

    ;-- Get text color
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETTIPTEXTCOLOR,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    l_Color:=ErrorLevel    

    ;-- Convert to RGB if requested
    if p_Convert2RGB
        l_Color:=((l_Color&0xFF)<<16)+(l_Color&0xFF00)+((l_Color>>16)&0xFF)
    
    Return l_Color
    }


;------------------------------
;
; Function: TTM_GetTitle
;
; Description:
;
;   Retrieves the title of a tooltip control.
;
; Requirements:
;
;   Windows XP+
;
;-------------------------------------------------------------------------------
TTM_GetTitle(hTT)
    {
    Static Dummy8437
          ,MaxTitleTCHARs:=100

          ;-- Message
          ,TTM_GETTITLE:=0x423                          ;-- WM_USER + 35

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TTGETTITLE structure
    dwSize:=VarSetCapacity(TTGETTITLE,(A_PtrSize=8) ? 24:16,0)
    NumPut(dwSize,        TTGETTITLE,0,"UInt")          ;-- dwSize
    NumPut(MaxTitleTCHARs,TTGETTITLE,8,"UInt")          ;-- cch

    VarSetCapacity(l_Title,MaxTitleTCHARs*(A_IsUnicode ? 2:1),0)
    NumPut(&l_Title,      TTGETTITLE,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- pszTitle

    ;-- Get title
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETTITLE,0,&TTGETTITLE,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- Return title
    if A_IsUnicode
        {
        VarSetCapacity(l_Title,-1)
        Return l_Title
        }
     else
        {
        TTM_Unicode2ANSI(&l_Title,aTitle)
        Return aTitle
        }
    }


;------------------------------
;
; Function: TTM_GetToolCount
;
; Description:
;
;   Retrieves a count of the tools maintained by a tooltip control.
;
;-------------------------------------------------------------------------------
TTM_GetToolCount(hTT)
    {
    Static TTM_GETTOOLCOUNT:=0x40D                      ;-- WM_USER + 13
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_GETTOOLCOUNT,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel    
    }


;------------------------------
;
; Function: TTM_GetToolInfo
;
; Description:
;
;   Retrieves the information that a tooltip control maintains about a tool.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Returns:
;
;   The address of a TOOLINFO structure if successful, otherwise FALSE.
;
;-------------------------------------------------------------------------------
TTM_GetToolInfo(hTT,hControl=0,hWindow=0)
    {
    Static Dummy4349
          ,MaxTCHARs:=32768

          ;-- Static data
          ,TOOLINFO
                ;-- TOOLINFO structure.

          ,s_Text
                ;-- Tooltip text within the TOOLINFO structure.

          ;-- Messages
          ,TTM_GETTOOLINFOA:=0x408                      ;-- WM_USER + 8
          ,TTM_GETTOOLINFOW:=0x435                      ;-- WM_USER + 53

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    VarSetCapacity(s_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId
    NumPut(&s_Text, TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
        ;-- lpszText

    ;-- Get tool info
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_GETTOOLINFOW:TTM_GETTOOLINFOA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel ? &TOOLINFO:False
    }


;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- Returns the most recent theme handle from OpenThemeData.  If no visual style
;   is applied, NULL is returned.
TTM_GetWindowTheme(hTT)
    {
    Return DllCall("uxtheme\GetWindowTheme",(A_PtrSize=8) ? "Ptr":"UInt",hTT)
    }

;------------------------------
;
; Function: TTM_GetWindowSize
;
; Description:
;
;   Retrieves the size of the tooltip window.
;
; Parameters:
;
;   r_Width, r_Height - Output variables. [Optional]
;
; Returns:
;
;   The address of a RECT structure that contains the coordinates of the
;   upper-left and lower-right corners of the tooltip window if successful,
;   otherwise FALSE.
;
;   If the output variables have been defined (r_Width and r_Height), the
;   width and height of the tooltip window are stored in these variables. 
;
; Observations:
;
; * Under most circumstances, this function returns the same values as
;   <TTM_GetBubbleSize>.  However, if the tooltip includes a title (with or
;   without an icon), the values returned from this function appear to be
;   significantly more accurate.  Your results will vary.
;
; * If the tooltip control exists, this function will return values even if the
;   tooltip window is not showing.  If needed, use <TTM_IsShowing> or similar
;   test before calling this routine.
;
;-------------------------------------------------------------------------------
TTM_GetWindowSize(hTT,byRef r_Width="",byRef r_Height="")
    {
    Static RECT

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Determine the width and height of the tooltip window
    VarSetCapacity(RECT,16,0)
    if DllCall("GetWindowRect",PtrType,hTT,PtrType,&RECT)
        {
        r_Width:=NumGet(RECT,8,"Int")-NumGet(RECT,0,"Int")
            ;-- Width=right-left

        r_Height:=NumGet(RECT,12,"Int")-NumGet(RECT,4,"Int")
            ;-- Height=bottom-top

        Return &RECT
        }
     else
        {
        r_Width:=r_Height=-1
            ;-- ##### I'm not sure this (or setting any integer value) provides 
            ;   value. OTOH, -1 is just as good as anything for the width and
            ;   height.

        Return False
        }
    }


;------------------------------
;
; Function: TTM_HitTest
;
; Description:
;
;   Tests a point to determine whether it is within the bounding rectangle of
;   the specified tool.
;
; Parameters:
;
;   hControl - xxxxx.
;
;   X, Y - Client coordinates of the point to test.
;
; Returns:
;
;;;;;;   TRUE if the tool occupies the specified point, or FALSE otherwise.
;   If the tool occupies the specified point, the address to a TOOLINFO
;   structure (tests as TRUE) is returned, otherwise FALSE is returned.
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
;-- ##### Can't get this work.  Always returns FALSE.
;-- ##### Can't get this work.  Always returns FALSE.
;-- ##### Can't get this work.  Always returns FALSE.
TTM_HitTest(hTT,hControl,X,Y)
    {
    Static Dummy1511
          ,TTHITTESTINFO

          ;-- Messages
          ,TTM_HITTESTA:=0x40A                          ;-- WM_USER + 10
          ,TTM_HITTESTW:=0x437                          ;-- WM_USER + 55
    
    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TTHITTESTINFO structure
    VarSetCapacity(TTHITTESTINFO,(A_PtrSize=8) ? 80:56,0)
    NumPut(hControl,TTHITTESTINFO,0,PtrType)            ;-- hwnd
    NumPut(X,       TTHITTESTINFO,(A_PtrSize=8) ? 8:4,"Int")
        ;-- pt.x
    NumPut(Y,       TTHITTESTINFO,(A_PtrSize=8) ? 12:8,"Int")
        ;-- pt.y

    cbSize:=(A_PtrSize=8) ? 64:44
    NumPut(cbSize,  TTHITTESTINFO,(A_PtrSize=8) ? 16:12,"UInt")
        ;-- ti.cbsize

    ;-- Hit test
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_HITTESTW:TTM_HITTESTA,0,&TTHITTESTINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
;;;;;    outputdebug ErrorLevel from TTM_HITTESTx: %ErrorLevel%
    Return ErrorLevel ? &TTHITTESTINFO+((A_PtrSize=8) ? 16:12):False
    }


;;;;;;-- Determines if a tool for the specified window/control has been registered
;;;;;;   (added).
;;;;;;-- Returns TRUE if successful, or FALSE otherwise.
;;;;;TTM_IsToolRegistered(hTT,hControl=0,hWindow=0)
;;;;;    {
;;;;;    Static Dummy5637
;;;;;          ,MaxTCHARs:=32768
;;;;;
;;;;;          ;-- Messages
;;;;;          ,TTM_GETTOOLINFOA:=0x408                      ;-- WM_USER + 8
;;;;;          ,TTM_GETTOOLINFOW:=0x435                      ;-- WM_USER + 53
;;;;;
;;;;;    ;-- Workaround for AutoHotkey Basic
;;;;;    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
;;;;;
;;;;;    ;-- Create, initialize, and populate TOOLINFO structure
;;;;;    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
;;;;;    VarSetCapacity(l_Text,MaxTCHARs*(A_IsUnicode ? 2:1),0)
;;;;;    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
;;;;;    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
;;;;;    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
;;;;;        ;-- uId
;;;;;    NumPut(&l_Text, TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
;;;;;        ;-- lpszText
;;;;;
;;;;;    ;-- Registered or not?
;;;;;    l_DetectHiddenWindows:=A_DetectHiddenWindows
;;;;;    DetectHiddenWindows On
;;;;;    SendMessage A_IsUnicode ? TTM_GETTOOLINFOW:TTM_GETTOOLINFOA,0,&TOOLINFO,,ahk_id %hTT%
;;;;;    DetectHiddenWindows %l_DetectHiddenWindows%
;;;;;    Return ErrorLevel    
;;;;;    }


;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
/*
  ##### Bug/Design problem:

  Under most circumstances, the function correctly returns TRUE if the pointer
  is over a control that has an attached tool.  However, if the autopop delay
  time expires (i.e. the tooltip window has been hidden), this function will
  continue to return TRUE even after the pointer has moved to a non-GUI object
  area.  The problem persists until the pointer is moved over another control
  that has a tool attached.  Note: Moving the mouse over a control without tool
  attached _does not_ reset the bug/problem.

  So... while the bug/problem is occurring, the pointer may or may not be over a
  control with an attached tool.

  Very frustrating bug.  If a fix or workaround cannot be found, this function
  is effectively useless because the results cannot be trusted.
*/
TTM_IsCurrentTool(hTT)
    {
    Static TTM_GETCURRENTTOOLA:=0x40F                   ;-- WM_USER + 15
          ,TTM_GETCURRENTTOOLW:=0x43B                   ;-- WM_USER + 59

    ;-- Mouse over a control that has a registered tool?
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_GETCURRENTTOOLW:TTM_GETCURRENTTOOLA,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    outputdebug Function: %A_ThisFunc% - ErrorLevel: %ErrorLevel%
    Return ErrorLevel ? True:False
    }


;------------------------------
;
; Function: TTM_IsShowing
;
; Description:
;
;   Determines if a tooltip window is showing or not.
;
; Returns:
;
;   TRUE if a tooltip window is showing, otherwise FALSE.
;
;-------------------------------------------------------------------------------
TTM_IsShowing(hTT)
    {
    Return DllCall("IsWindowVisible",(A_PtrSize=8) ? "Ptr":"UInt",hTT)
    }


;------------------------------
;
; Function: TTM_IsToolRegistered
;
; Description:
;
;   Determines if a tool for the specified window/control has been registered
;   (added).
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Returns:
;
;   TRUE if the tool is registered, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <TTM_GetToolInfo>
;
;-------------------------------------------------------------------------------
TTM_IsToolRegistered(hTT,hControl=0,hWindow=0)
    {
    Return TTM_GetToolInfo(hTT,hControl,hWindow) ? True:False
    }


;------------------------------
;
; Function: TTM_MonitorTooltip
;
; Description:
;
;   This function is used to 1) enable and disable monitoring of one or more
;   tooltips, 2) monitor notification codes sent via the WM_NOTIFY message, and
;   3) call a developer-created custom function when specific tooltip
;   notification codes are sent.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;
;   wParam - If enabling or disabling the monitoring of a tooltip, set to the
;       handle to the tooltip.  If this function is used by the OnMessage
;       command to monitor a tooltip, this parameter is not used (usually set to
;       0) and should be ignored.
;
;   lParam - If establishing the monitoring of a tooltip, set to to "On".  If
;       disabling the monitoring of a tooltip, set to "Off". If this function is
;       used by the OnMessage command to monitor a tooltip, this parameter will
;       contain the address to an NMHDR structure that contains the notification
;       code and additional information.
;
;   msg - If establishing the monitoring of a tooltip, set to the name of a
;       developer-defined function used to evaluate and process the
;       notifications from the tooltip.  See <TTM_MonitorTooltipOn> for more
;       information.  If this function is used by the OnMessage command to
;       monitor a tooltip, this parameter will always contain WM_NOTIFY (0x4E)
;       and can be ignored.
;
;   wParam - If enabling or disabling the monitoring of a tooltip, this
;       parameter is not used and can be ignored.  If this function is used by
;       the OnMessage command to monitor a tooltip, this parameter contains the
;       handle to the window that the tooltip is attached to.
;
; Returns:
;
;   If processing a request to enable or disable monitoring, TRUE is returned if
;   successful, otherwise FALSE.  If processing the WM_NOTIFY message, null is
;   returned.  See the *Programming Notes* section for more information.
;
; Requirements:
;
;   xxxxx
;
; Calls To Other Functions:
;
; * <TTM_GetText>
;
; Remarks:
;
; * See the documentation in <TTM_MonitorTooltipOn> and <TTM_MonitorTooltipOff>
;   for additional information.
;
; Programming notes:
;
; * When processing a WM_NOTIFY message, this function always returns null so
;   that the message will be processed by the OS.  If anything other than null
;   is returned, the message will be ignored by the OS.  Under most
;   circumstances, allowing the OS to ignore a WM_NOTIFY message is a bad thing.
;
; * This function does not use the *Critical* command because it may interfere
;   with operation of a GUI window within the script.  For best results, do not
;   add the *Critical* command to the Handler function regardless of what tasks
;   are being performed.  If needed, spawn an independent thread to perform any
;   tasks that need the *Critical* command.
;
;-------------------------------------------------------------------------------
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
TTM_MonitorTooltip(wParam,lParam,msg,hWnd)
    {
    Global hWindow          ;-- ##### Temporary/Experimental

    Static Dummy6031
          ,s_HandlerTable:=""

          ;-- Tooltip notification codes
          ,TTN_FIRST    :=-520
          ,TTN_SHOW     :=-521    ;-- TTN_FIRST-1
          ,TTN_POP      :=-522    ;-- TTN_FIRST-2
          ,TTN_LINKCLICK:=-523    ;-- TTN_FIRST-3

          ;-- Message 
          ,WM_NOTIFY    :=0x4E

    ;-- Workarounds for AutoHotkey Basic and x64
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    PtrSize:=A_PtrSize ? A_PtrSize:4

    ;[==========]
    ;[  Enable  ]
    ;[==========]
    if (InStr(lParam,"On")=1)
        {
        ;-- Custom function specified?
        if msg is Space
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                Unable to set OnMessage trap for the WM_NOTIFY message because
                no custom function name was specified.  Request to enable
                monitoring aborted.
               )

            Return False
            }

        ;-- Custom function exists?
        if not IsFunc(msg)
            {
            outputdebug,
               (ltrim join
                Function: %A_ThisFunc% -
                Custom function "%msg%" not found.  Request to enable monitoring
                aborted.
               )

            Return False
            }

        ;-- Add/Replace the custom function to/in the Handler table.
        ;   Programming note: The wParam parameter contains the handle to the
        ;   tooltip control and the msg parameter contains the name of the
        ;   custom function.
        ;
        l_ReplaceExisting:=False
        l_HandlerTable   :=""  ;-- Temporary handler table
        Loop Parse,s_HandlerTable,`n
            {
            StringSplit l_LoopField,A_LoopField,`,

            ;-- Overwrite custom function (l_LoopField2) if needed
            if (wParam=l_LoopField1)
                {
                l_LoopField2     :=msg
                l_ReplaceExisting:=True
                }

            ;-- Load to temporary Handler table
            l_HandlerTable.=(StrLen(l_HandlerTable) ? "`n":"")
                . l_LoopField1 . "," . l_LoopField2
            }

        ;-- Append the new data to the Handler table if not loaded otherwise
        if not l_ReplaceExisting
            l_HandlerTable.=(StrLen(l_HandlerTable) ? "`n":"")
                . wParam . "," . msg

        ;-- Save to the static Handler table
        s_HandlerTable:=l_HandlerTable
        outputdebug Handler table after enabling="%s_HandlerTable%"

        ;---------------------
        ;-- Enable monitoring
        ;---------------------
        l_OMFunctionName:=OnMessage(WM_NOTIFY)

        ;-- Already monitoring?
        if (l_OMFunctionName=A_ThisFunc)
            Return True
         else
            ;-- Monitoring already set to another function?
            if l_OMFunctionName is not Space
                {
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    OnMessage trap for the WM_NOTIFY message is already attached
                    to the "%l_OMFunctionName%" function.  Request to enable
                    monitoring aborted.
                   )
    
                Return False
                }
             else
                ;-- Begin monitoring
                {
                OnMessage(WM_NOTIFY,A_ThisFunc)

                ;-- ##### Temporary
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    OnMessage trap for the WM_NOTIFY message successfully set
                    to the "%A_ThisFunc%" function.
                   )

                Return True
                }
        }

    ;[===========]
    ;[  Disable  ]
    ;[===========]
    if (InStr(lParam,"Off")=1)
        {
        ;-- Remove custom function from the Handler table.
        ;   Programming note: The wParam parameter contains the handle to the
        ;   specified tooltip control.
        ;
        l_HandlerTable:=""  ;-- Temporary handler table
        Loop Parse,s_HandlerTable,`n
            {
            StringSplit l_LoopField,A_LoopField,`,

            ;-- Skip if this row contains the specified tooltip handle
            if (wParam=l_LoopField1)
                Continue

            ;-- Load to the temporary Handler table
            l_HandlerTable.=(StrLen(l_HandlerTable) ? "`n":"")
                . l_LoopField1 . "," . l_LoopField2
            }

        ;-- Save to the static Handler table
        s_HandlerTable:=l_HandlerTable
        outputdebug Handler table after disabling="%s_HandlerTable%"

        ;----------------------------
        ;-- Check/Disable monitoring
        ;----------------------------
        l_OMFunctionName:=OnMessage(WM_NOTIFY)

        ;-- Monitoring errors
        if l_OMFunctionName is Space
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                Unable to disable monitoring because monitoring is not currently
                enabled.
               )

            Return False
            }

        if (l_OMFunctionName<>A_ThisFunc)
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                OnMessage trap for the WM_NOTIFY message is currently attached
                to the "%l_OMFunctionName%" function.  Request to disable
                monitoring aborted.
               )

            Return False
            }

        ;-- If there are no more tooltips in the Handler table, stop monitoring
        ;   the WM_NOTIFY message.
        if s_HandlerTable is Space
            {
            OnMessage(WM_NOTIFY,"")

            ;-- ##### Temporary
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                OnMessage trap for the WM_NOTIFY message successfully disabled.
               )
            }

        Return True
        }

    ;[========================]
    ;[  Process notification  ]
    ;[========================]
    ;-- Extract data the NMHDR structure
    hTT               :=NumGet(lParam+0,0,PtrType)
        ;-- hWndFrom

    l_idFrom          :=NumGet(lParam+0,PtrSize,PtrType)
        ;-- idFrom
        
;;;;;    l_Code:=NumGet(lParam+0,PtrSize*2,"UInt")<<32>>32
;;;;;        ;-- Convert UInt to Int

    l_Code:=NumGet(lParam+0,PtrSize*2,"Int")
        ;-- Code (aka Notification Code)
        ;   Note: Field is supposed to be UINT but is read as INT here to allow
        ;   for negative values.

    l_LinkIndex          :=NumGet(lParam+0,(PtrSize*2)+8,"Int")+1
        ;-- ##### I'm just guessing at the name and the data type here.  Can't
        ;   seem to find the documentation for this.

    if (l_Code<>-12) ;-- ##### Temporary
        {
        outputdebug wParam=%wParam%, lParam=%lParam%, msg=%msg%, hWnd=%hWnd%
        outputdebug hTT=%hTT%, hWindow=%hWindow%, l_idFrom=%l_idFrom%, l_Code=%l_Code%
        }

    ;-- Link has been clicked
    if (l_Code=TTN_LINKCLICK)
        {
        ;-- Collect the text from the tooltip
        l_Text:=TTM_GetText(hTT,0,hWnd)

        ;-- Find the link that was clicked
        Loop % l_LinkIndex
            StringTrimLeft,l_Text,l_Text,% InStr(l_Text,"<a")+1

        ;-- Find href attribute (if it exists)
        ;   Note: Invalid syntax at any point stops the URL extraction 
        l_LinkAttrib:=SubStr(l_Text,1,InStr(l_Text,">")-1)
        if l_StartHRefPos:=InStr(l_LinkAttrib,"href")
            {
            ;-- Reposition l_StartHRefPos to the start of text (just after 1st DQ)
            if l_StartHRefPos:=InStr(l_LinkAttrib,"""",False,l_StartHRefPos)
                {
                l_StartHRefPos++
            
                ;-- Find end DQ
                if l_EndHRefPos:=InStr(l_LinkAttrib,"""",False,l_StartHRefPos)
                    {
                    ;-- Extract URL
                    l_LinkURL:=SubStr(l_LinkAttrib,l_StartHRefPos,l_EndHRefPos-l_StartHRefPos)
                    l_LinkURL=%l_LinkURL%  ;-- AutoTrim
                    }
                }
            }

        ;-- Extract the link text
        StringTrimLeft,l_Text,l_Text,% InStr(l_Text,">")
        l_LinkText:=SubStr(l_Text,1,InStr(l_Text,"</a>")-1)
        l_LinkText=%l_LinkText%  ;-- AutoTrim

        ;-- Call custom function
        Loop Parse,s_HandlerTable,`n
            {
            StringSplit l_LoopField,A_LoopField,`,
            if (hTT=l_LoopField1)
                {
                %l_LoopField2%(hTT,l_Code,l_LinkIndex,l_LinkText,l_LinkURL)
                Break
                }
            }

        Return ""   ;-- Return null (not processing message) - ###### Temporary?
        }

    ;-- Close
    ;   Note: This notification only occurs if the tooltip is showing a Close
    ;   button and the user clicks on it.
    if (l_Code=TTN_POP)
        {
        ;-- Call custom function
        Loop Parse,s_HandlerTable,`n
            {
            StringSplit l_LoopField,A_LoopField,`,
            if (hTT=l_LoopField1)
                {
                %l_LoopField2%(hTT,l_Code,"","","")
                Break
                }
            }

        Return ""   ;-- Return null (not processing message) - ###### Temporary?
        }

;;;;;    outputdebug Unknown message received.  l_Code=%l_Code%
;;;;;        ;-- ##### Temporary.  All other notification codes will just be ignored
;;;;;        ;   by this function.

    Return ""   ;-- Return null (not processing message) - ###### Temporary?
    }

;------------------------------
;
; Function: TTM_MonitorTooltipOff
;
; Description:
;
;   Disable monitoring of a tooltip.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <TTM_MonitorTooltip>
;
; Remarks:
;
; * This function disables (turns off) monitoring of tooltip which was enabled
;   via <TTM_MonitorTooltipOn>.  It should be called as soon as monitoring of
;   the tooltip is no longer needed.
;
; * <TTM_MonitorTooltipOn> can monitor multiple tooltips.  If more than one
;   tooltip is being monitored, the *OnMessage* trap is only disabled after
;   monitoring of _all_ tooltips has been disabled.  Be sure to call this
;   function for every tooltip that has been enabled via the
;   *TTM_MonitorTooltipOn* function.
;
; * If this function fails, i.e. returns FALSE, a developer-friendly message
;   describing the problem is dumped to the debugger.  Use a debugger or debug
;   viewer to see the message.
;
;-------------------------------------------------------------------------------
TTM_MonitorTooltipOff(hTT)
    {
    Return TTM_MonitorTooltip(hTT,"Off",0,0) 
    }



;------------------------------
;
; Function: TTM_MonitorTooltipOn
;
; Description:
;
;   Enable monitoring of a tooltip.
;
; Parameters:
;
;   p_Handler - The name of a developer-defined function used to evaluate and/or
;       process the actions of  the tooltip.  See the *Handler* section for the
;       details on how to create this function.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Requirements:
;
;   xxxxx
;
; Calls To Other Functions:
;
; * <TTM_MonitorTooltip>
;
; Requirements:
;
;   Windows XP+
;
; Why Monitor?:
;
;   For interactive tooltips, i.e. tooltips that contain hyperlinks and/or a
;   Close button, monitoring the tooltip allows the application to respond to
;   the user clicking on a link or on the Close button.  See the *Remarks*
;   section for more information.
;
; Remarks:
;
; * This function is used together with the <TTM_MonitorTooltipOff> and
;   <TTM_MonitorTooltip> functions to monitor tooltip notification codes by
;   trapping the WM_NOTIFY message, processing the notification codes specific
;   to a tooltip, and then releasing the WM_NOTIFY trap.  This function should
;   not be called if the script needs to monitor the WM_NOTIFY message for other
;   reasons.   ##### Something about... an example has been written to show how
;   to work around this restriction.  See the example script that are published
;   with this library for the example. ##### To be written ######
;
; * ##### Still working on this one #####  In order for monitoring to work
;   correctly, a valid parent window must be specified when the tooltip is
;   created.  This is necessary because the WM_NOTIFIY message is sent to the
;   parent window, not to the control.  If a logical window is not available, a
;   dummy window can be used or the script's built-in debug window can be used.
;
; * If this function fails, i.e. returns FALSE, a developer-friendly message
;   describing the problem is dumped to the debugger.  Use a debugger or debug
;   viewer to see the message.
;
; * The WM_NOTIFY message is triggered hundreds (read: thousands) of times
;   throughout the life a window.  When trapped, i.e. calling this function,
;   additional processing load is added to script.  Be sure call
;   <TTM_MonitorTooltipOff> as soon as monitoring is no longer needed.
;
; Handler:
;
;   The "Handler" is a developer-created function used to evaluate and process
;   the actions of a tooltip.  At this time, the notification codes that are
;   trapped for processing are TTN_LINKCLICK (-523) and TTN_POP (-522).
;   Additional notification codes may be added in the future.
;
;   The handler must have at least 5 parameters.  Additional parameters are
;   allowed but must be optional (defined with a default value).  The required
;   parameters are defined/used as follows and in the following order:
;
;       (start code)
;       hTT - The handle to the Tooltip control.
;
;       p_Code - The notification code.  The following parameters are only
;           used if this parameter contains TTN_LINKCLICK (-523).
;
;       p_LinkIndex - The link number (in the display order) that was clicked.
;           If the first (or only) link is clicked, this parameter will contain
;           1.  If the second link is clicked, this parameter will contain 2.
;           And so on.
;
;       p_LinkText - The link text that was clicked.
;
;       p_LinkURL - If the link contains a URL (must be defined correctly using
;           the href attribute), this parameter will contain the link's URL.
;           If the link does not contain a URL (or is incorrectly defined),
;           this parameter will be null.
;       (end)
;
;   The handler is responsible for performing any and all tasks that need to be
;   executed immediately after the notification has occurred.  This may include
;   (but is not limited to) 1) performing actions associated to clicking on a
;   link, 1) closing, hiding, and/or destroying the tooltip control, and 3)
;   turning off monitoring, i.e. calling <TTM_MonitorTooltipOff>.
;
;   1) _Link actions_.  Almost anything can be performed after the user clicks
;   on a link.  Common actions include opening a web site, displaying a help
;   document, running a program, or displaying a message.  Important: The
;   developer-created handler function is called from a library function that
;   monitors the notifications of the tooltip control.  All commands executed
;   within the handler function should should either 1) finish quickly or 2)
;   should spawn an independent thread to complete the task.  If a new thread is
;   not spawned, the handler function and the library monitor function will not
;   complete until the request has completed.
;
;   2) _Close_ (aka "pop"), _hide_ (aka "deactivate"), _or destroy the tooltip_.
;   If needed, it's up to the handler to close, hide, or destroy the tooltip
;   after a user action has occurred.  Use the appropriate library function(s)
;   to perform these actions.  Exception: If the user clicks on the tooltip's
;   "Close" button (if it exists), the tooltip is automatically closed
;   ("popped"). There is no need to call a library function to perform this
;   action.
;
;   3) _Turn off monitoring_.  If the user action results in the closing and/or
;   destruction of the tooltip, monitoring of the tooltip should also be
;   disabled.  Be sure to call <TTM_MonitorTooltipOff> in these cases.
;
;   A few notes;
;
;    *  If constructed incorrectly, the handler function may cause the script to
;       fail or the tooltip or parent window to operate erratically.  Be sure to
;       test thoroughly.
;
;    *  For best results, do not add the *Critical* command to the Handler
;       function (it can interfere with the operation of the parent window)
;       regardless of the tasks are being performed.  If needed, spawn an
;       independent thread to perform any tasks that need the *Critical*
;       command.
;
;-------------------------------------------------------------------------------
TTM_MonitorTooltipOn(hTT,p_Handler)
    {
    Return TTM_MonitorTooltip(hTT,"On",p_Handler,0) 
    }


;------------------------------
;
; Function: TTM_MonitorTooltipPop
;
; Description:
;
;   Monitors a tooltip for the TTN_POP notification.  This allows the
;   application to respond when the user clicks on the Close button on a
;   tooltip.  See the *Remarks* section for more information.
;
; Parameters:
;
;   p_Label - The name of a label in the script that will be called when the
;       user clicks on the tooltip's Close button.
;
; Returns:
;
;   FALSE if the p_Label parameter does not contain a label that exists,
;   otherwise the return code from <TTM_MonitorTooltipOn>.
;
; Calls To Other Functions:
;
; * <TTM_MonitorTooltipOn>
; * <TTM_MonitorTooltipPop_Handler>
;
; Remarks:
;
; * This is a specialized monitor routine that responds when the user clicks on
;   a tooltip's Close button.  This routine will 1) enable monitoring of the
;   tooltip, 2) respond when the user clicks on the Close button, and then 3)
;   disable monitoring of the tooltip.  These tasks are accomplished by enabling
;   monitoring of the tooltip by using the standard <TTM_MonitorTooltipOn>
;   function but setting the p_Handler parameter to
;   <TTM_MonitorTooltipPop_Handler> which is a specialized handler function.
;   When the user clicks on the tooltip's Close button,
;   <TTM_MonitorTooltipPop_Handler> is called which will call the
;   developer-specified label and then disables monitoring by calling
;   <TTM_MonitorTooltipOff>.
;
; * This routine _only_ monitors for the TTN_POP notification which is sent when
;   the user clicks on tooltip's Close button.  Do not use this function if the
;   tooltip does not have a Close button (TTS_CLOSE style added when the tooltip
;   was created).  If monitoring of other notifications is needed, use the
;   standard <TTM_MonitorTooltipOn> and <TTM_MonitorTooltipOff> functions which
;   require a custom Handler function. Do _not_ call this function AND the
;   <TTM_MonitorTooltipOn> function.
;
; * See the documentation in <TTM_MonitorTooltipOn> and <TTM_MonitorTooltipOff>
;   for additional information and restrictions.
;
; * If this function fails, i.e. returns FALSE, a developer-friendly message
;   describing the problem is dumped to the debugger.  Use a debugger or debug
;   viewer to see the message.
;
;-------------------------------------------------------------------------------
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
TTM_MonitorTooltipPop(hTT,p_Label)
    {
    ;-- AutoTrim
    p_Label=%p_Label%

    ;-- Label exists in the script?
    if not IsLabel(p_Label)
        {
        outputdebug,
           (ltrim join`s
            Function: %A_ThisFunc% -
            Specified label does not exist: %p_Label%
           )

        Return False
        }

    ;-- Add or replace label
    TTM_MonitorTooltipPop_Handler(hTT,"Add",p_Label)

    ;-- Enable monitor
    Return TTM_MonitorTooltipOn(hTT,"TTM_MonitorTooltipPop_Handler")
    }


;------------------------------
;
; Function: TTM_MonitorTooltipPop_Handler
;
; Description:
;
;   Specialized handler for <TTM_MonitorTooltipPop>.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   See the documentation in <TTM_MonitorTooltipOn> ("Handler" section) for a
;   description of all the parameters.
;
; Calls To Other Functions:
;
; * <TTM_MonitorTooltipOff>
;
; Remarks:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
TTM_MonitorTooltipPop_Handler(hTT,p_Code,p_LinkIndex,p_LinkText="",p_LinkURL="")
    {
    Static Dummy2394
          ,s_LabelTable:=""

          ;-- Tooltip notification codes
          ,TTN_FIRST    :=-520
          ,TTN_POP      :=-522    ;-- TTN_FIRST-2
          ,TTN_LINKCLICK:=-523    ;-- TTN_FIRST-3

    ;-- Add label?
    if (InStr(p_Code,"Add")=1)
        {
        ;-- Add/Replace the developer-specified label to/in the Label table.
        ;   Programming note: The hTT parameter contains the handle to the
        ;   tooltip control and the p_LinkIndex parameter contains the name of
        ;   script label.
        ;
        l_ReplaceExisting:=False
        l_LabelTable     :=""  ;-- Temporary Label table
        Loop Parse,s_LabelTable,`n
            {
            StringSplit l_LoopField,A_LoopField,`,

            ;-- Overwrite custom label (l_LoopField2) if needed
            if (hTT=l_LoopField1)
                {
                l_LoopField2     :=p_LinkIndex
                l_ReplaceExisting:=True
                }

            ;-- Load to temporary Label table
            l_LabelTable.=(StrLen(l_LabelTable) ? "`n":"")
                . l_LoopField1 . "," . l_LoopField2
            }

        ;-- Append the new data to the Label table if not loaded otherwise
        if not l_ReplaceExisting
            l_LabelTable.=(StrLen(l_LabelTable) ? "`n":"")
                . hTT . "," . p_LinkIndex

        ;-- Save to the static Label table
        s_LabelTable:=l_LabelTable
        outputdebug Label table after pushing new label="%s_LabelTable%"
        return
        }

    ;-- Function triggered by WM_NOTIFY message
    ;   Bounce if not TTN_POP notification
    if (p_Code<>TTN_POP)
        return

    ;-- Find and remove the label record from the Label table
    l_LabelTable:=""  ;-- Temporary Label table
    Loop Parse,s_LabelTable,`n
        {
        StringSplit l_LoopField,A_LoopField,`,

        ;-- Is this the record?
        if (hTT=l_LoopField1)
            {
            l_Label:=l_LoopField2
            Continue
            }

        ;-- Load to the temporary Label table
        l_LabelTable.=(StrLen(l_LabelTable) ? "`n":"")
            . l_LoopField1 . "," . l_LoopField2
        }

    ;-- Save to the static Label table
    s_LabelTable:=l_LabelTable
    outputdebug Label table after removing record="%s_LabelTable%"

    ;-- Spawn independent thread to run the specified label
    if StrLen(l_Label)
        SetTimer %l_Label%,-1
     else
        outputdebug,
           (ltrim join`s
            Function: %A_ThisFunc% -
            Label for the specified tooltip control not found. 
           )

    ;-- Turn off monitoring for this tooltip
    TTM_MonitorTooltipOff(hTT)
    return
    }


;------------------------------
;
; Function: TTM_NewClientAreaRect
;
; Description:
;
;   Call to <TTM_NewToolRect> using the client rect of the hWindow parameter.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Calls To Other Functions:
;
; * <TTM_NewToolRect>
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
TTM_NewClientAreaRect(hTT,hControl,hWindow)
    {
    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create and initialize RECT structure
    VarSetCapacity(RECT,16,0)

    ;-- Collect the client RECT of the window
    DllCall("GetClientRect",PtrType,hWindow,PtrType,&RECT)

    ;-- Update the RECT for the tool attached to the client area of hWindow
    TTM_NewToolRect(hTT,hControl,hWindow,RECT)
    }


;------------------------------
;
; Function: TTM_NewToolRect
;
; Description:
;
;   Sets a new bounding rectangle for a tool.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   RECT - Variable that contains the RECT structure.
;
;-------------------------------------------------------------------------------
TTM_NewToolRect(hTT,hControl,hWindow,ByRef RECT)
    {
    Static Dummy7201

          ;-- Messages
          ,TTM_NEWTOOLRECTA:=0x406                      ;-- WM_USER + 6
          ,TTM_NEWTOOLRECTW:=0x434                      ;-- WM_USER + 52

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId
    DllCall("CopyRect",PtrType,&TOOLINFO+((A_PtrSize=8) ? 24:16),PtrType,&RECT)
        ;-- RECT

    ;-- Set new RECT for the tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_NEWTOOLRECTW:TTM_NEWTOOLRECTA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_Pop
;
; Description:
;
;   Removes a displayed tooltip window from view.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
/*
  ##### Seems useful but haven't figured out if/when/why to use this.  Need to
  figure out a value and create an example.
 
  ##### Observation: Once popped, TTM_PopUp does not popup/show the tooltip
  window.  Once closed via TTM_Pop or by clicking on the close button, there is
  no way (read: I haven't figured out a way) to (re)show the tooltip.
*/
TTM_Pop(hTT)
    {
    Static TTM_POP:=0x41C                               ;-- WM_USER + 28
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_POP,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_PopUp
;
; Description:
;
;   Causes the tooltip to display at the coordinates of the last mouse message.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
; Requirements:
;
;   Windows XP+
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
/*
  Observations: 
    Sending this message will override the tooltip AutoPop delay time value.
    However, the tooltip will flicker (seems to hide and then immediately
    reshow) every AutoPop interval.
    ##### Need more testing on this one before calling this the final word.

  ##### Working on an example for this one.
*/
TTM_PopUp(hTT)
    {
    Static TTM_POPUP:=0x422                             ;-- WM_USER + 34
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_POPUP,0,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
/*
  ##### 
  Don't know how to properly build the MSG structure needed by this message
  without doing a bunch of trial and error testing.  Need to do research for
  guidance.

  Update: 20130605 - Very preliminary research indicates that this message will
  only work if relaying actual messages.  Interpretation: Using this message to
  emulate a mouse movement/click will not work.  Not sure if/when/why/where this
  message provides value for this library.
  #####
*/
TTM_RelayEvent(hTT,p_Event)
    {
    Static Dummy1213

          ;-- Accepted events
          ,WM_LBUTTONDOWN:=0x201
          ,WM_LBUTTONUP  :=0x202
          ,WM_RBUTTONDOWN:=0x204
          ,WM_RBUTTONUP  :=0x205
          ,WM_MBUTTONDOWN:=0x207
          ,WM_MBUTTONUP  :=0x208
          ,WM_MOUSEMOVE  :=0x200

          ;-- Message
          ,TTM_RELAYEVENT:=0x407                        ;-- WM_USER + 7

    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_RELAYEVENT,0,&MSG,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;;;;;TTM_RelayMouseMove(hTT)
;;;;;    {
;;;;;    Static TTM_RELAYEVENT:=0x407                        ;-- WM_USER + 7
;;;;;    l_DetectHiddenWindows:=A_DetectHiddenWindows
;;;;;    DetectHiddenWindows On
;;;;;    SendMessage TTM_POPUP,0,0,,ahk_id %hTT%
;;;;;    DetectHiddenWindows %l_DetectHiddenWindows%
;;;;;    }

;------------------------------
;
; Function: TTM_DisableVisualStyles
;
; Description:
;
;   Removes/Disables the visual style of a tooltip control.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
; Requirements:
;
;   Windows XP+
;
; Remarks:
;
;   Visual styles used by Windows Themes can be very restrictive, especially
;   for tooltips.  For some themes, messages that change the the visual
;   characteristics of a tooltip (Ex: TTM_SETMARGIN, TTM_SETTIPBKCOLOR,
;   TTM_SETTIPTEXTCOLOR, etc.) are effectively ignored.  The only way to get
;   these messages to work is to disable the visual styles that are applied by
;   a theme.  Calling this function will set the tooltip to the default visual
;   style.
;
;   Hint: If needed, call this function immediately (or as soon as possible)
;   after the tooltip has been created.
;
; Observations:
;
;   xxxxx
;
;-------------------------------------------------------------------------------
TTM_DisableVisualStyles(hTT)
    {
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Remove/Disable visual styles
    ;   Note: This version of the command works on all versions of AutoHotkey.
    ;   The syntax is critical.  Do not change.
    DllCall("uxtheme\SetWindowTheme",PtrType,hTT,PtrType,0,"UIntP",0)
    }


;------------------------------
;
; Function: TTM_SetAutoPopDelayTime
;
; Description:
;
;   Sets the pop-up duration for a tooltip control.
;
; Parameters:
;
;   p_DelayTime - Delay time in milliseconds.  Set to -1 to reset the delay to
;       it's default value.
;
; Calls To Other Functions:
;
; * <TTM_SetDelayTime>
;
;-------------------------------------------------------------------------------
TTM_SetAutoPopDelayTime(hTT,p_DelayTime)
    {
    Static TTDT_AUTOPOP:=2
    TTM_SetDelayTime(hTT,TTDT_AUTOPOP,p_DelayTime)
    }


;------------------------------
;
; Function: TTM_SetDelayTime
;
; Description:
;
;   Sets the initial, pop-up, and reshow durations for a tooltip control.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Flag - Tooltip delay time flag.  Set the function's static variables for
;       a list of possible values.
;
;   p_DelayTime - Delay time in milliseconds.  Set to -1 to reset the delay to
;       it's default value.  Note: The maximum delay time is 32767 (0x7FFF).
;
; Remarks:
;
;   The default delay times are based on the double-click time.  For the default
;   double-click time of 500 ms, the initial, autopop, and reshow delay times
;   are 500 ms, 5000 ms, and 100 ms respectively.
;
;-------------------------------------------------------------------------------
TTM_SetDelayTime(hTT,p_Flag,p_DelayTime)
    {
    Static Dummy0555

          ;-- Tooltip delay time constants
          ,TTDT_AUTOMATIC:=0
                ;-- Set all three delay times to default proportions. The
                ;   autopop time will be ten times the initial time and the
                ;   reshow time will be one fifth the initial time.  If this
                ;   flag is set, use a positive value of lParam to specify the
                ;   initial time, in milliseconds.  Set p_DelayTime to a
                ;   negative value to return all three delay times to their
                ;   default values.

          ,TTDT_RESHOW:=1
                ;-- Set the amount of time it takes for subsequent tooltip
                ;   windows to appear as the pointer moves from one tool to
                ;   another.  To return the reshow delay time to its default
                ;   value, set p_DelayTime to -1.

          ,TTDT_AUTOPOP:=2
                ;-- Set the amount of time a tooltip window remains visible if
                ;   the pointer is stationary within a tool's bounding
                ;   rectangle.  To return the autopop delay time to its default
                ;   value, set p_DelayTime to -1.

          ,TTDT_INITIAL:=3
                ;-- Set the amount of time a pointer must remain stationary
                ;   within a tool's bounding rectangle before the tooltip window
                ;   appears. To return the initial delay time to its default
                ;   value, set p_DelayTime to -1.

          ;-- Message
          ,TTM_SETDELAYTIME:=0x403                      ;-- WM_USER + 3

    ;-- Set delay time
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_SETDELAYTIME,p_Flag,p_DelayTime,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_SetFont
;
; Description:
;
;   Sets the font that the Tooltip control is to use when drawing text.
;
; Parameters:
;
;   hTT - The handle to the Tooltip control.
;
;   hFont - The handle to the font (HFONT).  Set to 0 to use the default system
;       font.
;
;   p_Redraw - Specifies whether the control should be redrawn immediately upon
;       setting the font.  If set to TRUE, the control redraws itself.
;       Recommendation:  If the tooltip is showing, set to TRUE, otherwise leave
;       at FALSE.
;
; Observations:
;
; * Unlike other GUI controls, the size of the tooltip control changes as a
;   result of receiving this message.  [##### The following may not be true.  Need to
;   re-observe] However, only the space allocated for the tooltip text is
;   changed.  The space allocated for the tooltip title is not modified.  
;
;-------------------------------------------------------------------------------
TTM_SetFont(hTT,hFont,p_Redraw=False)
    {
    Static WM_SETFONT:=0x30
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage WM_SETFONT,hFont,p_Redraw,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_SetInitialDelayTime
;
; Description:
;
;   Sets the initial delay duration for a tooltip control.
;
; Parameters:
;
;   p_DelayTime - Delay time in milliseconds.  Set to -1 to reset the delay to
;       it's default value.
;
; Calls To Other Functions:
;
; * <TTM_SetDelayTime>
;
;-------------------------------------------------------------------------------
TTM_SetInitialDelayTime(hTT,p_DelayTime)
    {
    Static TTDT_INITIAL:=3
    TTM_SetDelayTime(hTT,TTDT_INITIAL,p_DelayTime)
    }


;------------------------------
;
; Function: TTM_SetMargin
;
; Description:
;
;   Sets the top, left, bottom, and right margins for a tooltip window.  A
;   margin is the distance, in pixels, between the tooltip window border and the
;   text contained within the tooltip window.
;
; Parameters:
;
;   Left..Bottom - Margin parameters.  Set to a positive non-zero value to set a
;       margin, in pixels.  Set to zero (0) to set no margin.
;
; Remarks (msdn):
;
;   This message has no effect when the application runs on Windows Vista and
;   visual styles are enabled for the tooltip. You can disable visual styles for
;   the tooltip by using SetWindowTheme.  ##### Need to test this on any Vista+
;   machine.
;
; Observations:
;
; * Setting a non-zero margin will increase the width and/or height of the
;   tooltip window.
;
; * The maximum tip width is not affected by setting a non-zero left and/or
;   right margin.  See <TTM_SetMaxTipWidth> for more information.
;
;-------------------------------------------------------------------------------
TTM_SetMargin(hTT,Left,Top,Right,Bottom)
    {
    Static TTM_SETMARGIN:=0x41A                         ;-- WM_USER + 26

    ;-- Create and populate RECT structure
    TTM_SetRECTValues(RECT,Left,Top,Right,Bottom)

    ;-- Set margins
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_SETMARGIN,0,&RECT,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_SetMaxTipWidth
;
; Description:
;
;   Sets the maximum width for a tooltip window.
;
; Parameters:
;
;   p_Width - Maximum tooltip window width, or -1 (the default) to allow any
;   width.
;
; Returns:
;
;   The previous maximum tooltip width.
;
; Remarks:
;
; * The maximum width value does not indicate a tooltip window's actual width.
;   Rather, if a tooltip string exceeds the maximum width, the control breaks
;   the text into multiple lines, using spaces to determine line breaks.  If the
;   text cannot be segmented into multiple lines, it is displayed on a single
;   line, which may exceed the maximum tooltip width.
;
; * Setting p_Width to A_ScreenWidth will #####
; 
; Observations:
;
; * Setting p_Width to 0 will allow for any width but does allow for multi-line
;   tooltips.  ##### Huh? Is this not the same as setting to -1?
;
; * For some reason, the accuracy of the "maximum tip width" as it relates to
;   the final tooltip window size is significantly diminished if the tooltip has
;   a title.  The tooltip window size can change by a significant amount (10 to
;   20+ pixels) with just a small change in the "maximum tip width" size.
;
;-------------------------------------------------------------------------------
TTM_SetMaxTipWidth(hTT,p_Width=-1)
    {
    Static TTM_SETMAXTIPWIDTH:=0x418                    ;-- WM_USER + 24
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_SETMAXTIPWIDTH,0,p_Width,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;------------------------------
;
; Function: TTM_SetRECTValues
;
; Description:
;
;   Creates (if it doesn't already exist) and sets the values to a RECT
;   structure.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   RECT - Output variable that contains the RECT structure.
;
;   Left..Bottom - Values that are loaded to the RECT structure.
;
;-------------------------------------------------------------------------------
TTM_SetRECTValues(ByRef RECT,Left,Top,Right,Bottom)
    {
    VarSetCapacity(RECT,16,0)
    NumPut(Left,  RECT,0,"Int")
    NumPut(Top,   RECT,4,"Int")
    NumPut(Right, RECT,8,"Int")
    NumPut(Bottom,RECT,12,"Int")
    }


;------------------------------
;
; Function: TTM_SetReshowDelayTime
;
; Description:
;
;   Sets the reshow delay duration for a tooltip control.
;
; Parameters:
;
;   p_DelayTime - Delay time in milliseconds.  Set to -1 to reset the delay to
;       it's default value.
;
; Calls To Other Functions:
;
; * <TTM_SetDelayTime>
;
;-------------------------------------------------------------------------------
TTM_SetReshowDelayTime(hTT,p_DelayTime)
    {
    Static TTDT_RESHOW:=1
    TTM_SetDelayTime(hTT,TTDT_RESHOW,p_DelayTime)
    }


;------------------------------
;
; Function: TTM_SetTipBkColor
;
; Description:
;
;   Sets the background color in a tooltip window.
;
; Parameters:
;
;   p_Color - Background color.
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Remarks:
;
;   msdn: When visual styles are enabled, this message has no effect.
;
; Observations:
;
;   The Tooltip control does not support a method to set the tooltip background
;   color to the "default" color, something like CLR_DEFAULT.  If restoring the
;   background color back to the default is desired, use <TTM_GetTipBkColor> to
;   collect the current background color before calling this function.
;
;-------------------------------------------------------------------------------
TTM_SetTipBkColor(hTT,p_Color,p_Convert2BGR=True)
    {
    Static TTM_SETTIPBKCOLOR:=0x413                     ;-- WM_USER + 19

    ;-- Convert to BGR it requested
    if p_Convert2BGR
        p_Color:=((p_Color&0xFF)<<16)+(p_Color&0xFF00)+((p_Color>>16)&0xFF)

    ;-- Set background color
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_SETTIPBKCOLOR,p_Color,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;;;;;;------------------------------
;;;;;;
;;;;;; Function: TTM_SetTipTextColor
;;;;;;
;;;;;; Description:
;;;;;;
;;;;;;   Sets the text color in a tooltip window.
;;;;;;
;;;;;; Parameters:
;;;;;;
;;;;;;   p_Color - Text color.
;;;;;;
;;;;;;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;;;;;;       parameter is converted from RGB format to BGR format.  If FALSE, the
;;;;;;       color value in the p_Color parameter is assumed to already be in BGR
;;;;;;       format.
;;;;;;
;;;;;; Remarks:
;;;;;;
;;;;;;   msdn: When visual styles are enabled, this message has no effect.
;;;;;;
;;;;;; Observations:
;;;;;;
;;;;;;   It appears that the Tooltip control does not support a method to set the
;;;;;;   tooltip text color to the "default" color, i.e. something like CLR_DEFAULT.
;;;;;;   If restoring the text color back to the default is desired, use
;;;;;;   <TTM_GetTipTextColor> to collect the current text color before calling this
;;;;;;   function.
;;;;;;
;;;;;;-------------------------------------------------------------------------------
;;;;;TTM_SetTipTextColor(hTT,p_Color,p_Convert2BGR=True)
;;;;;    {
;;;;;    Static TTM_SETTIPTEXTCOLOR:=0x414                   ;-- WM_USER + 20
;;;;;
;;;;;    ;-- Convert to BGR it requested
;;;;;    if p_Convert2BGR
;;;;;        p_Color:=((p_Color&0xFF)<<16)+(p_Color&0xFF00)+((p_Color>>16)&0xFF)
;;;;;
;;;;;    ;-- Set text color
;;;;;    l_DetectHiddenWindows:=A_DetectHiddenWindows
;;;;;    DetectHiddenWindows On
;;;;;    SendMessage TTM_SETTIPTEXTCOLOR,p_Color,0,,ahk_id %hTT%
;;;;;    DetectHiddenWindows %l_DetectHiddenWindows%
;;;;;    }


;------------------------------
;
; Function: TTM_SetTipTextColor
;
; Description:
;
;   Sets the text color in a tooltip window.
;
; Parameters:
;
;   p_Color - Text color.  Set to null or any non-integer value to have the
;       function automatically generate a text color that is complementary to
;       the current tooltip background color.
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.  Note: This parameter is only evaluated if p_Color contains an
;       integer.
;
; Remarks:
;
;   msdn: When visual styles are enabled, this message has no effect.
;
; Observations:
;
; * The tooltip control does not support a method to set the text color to the
;   "default" color, something like CLR_DEFAULT.  If restoring the text color
;   back to the default is desired, use <TTM_GetTipTextColor> to collect the
;   current text color before calling this function.
;
; * The calculated complementary tooltip text color is very accurate (and
;   complementary) for most background colors but can be a bit difficult to read
;   for a few background colors.
;
;-------------------------------------------------------------------------------
TTM_SetTipTextColor(hTT,p_Color,p_Convert2BGR=True)
    {
    Static TTM_SETTIPTEXTCOLOR:=0x414                   ;-- WM_USER + 20

    ;-- Set to complimentary color?
    if p_Color is not Integer
        p_Color:=~TTM_GetTipBkColor(hTT,False)&0xFFFFFF
    else
        ;-- Convert to BGR it requested
        if p_Convert2BGR
            p_Color:=((p_Color&0xFF)<<16)+(p_Color&0xFF00)+((p_Color>>16)&0xFF)

    ;-- Set text color
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_SETTIPTEXTCOLOR,p_Color,0,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_SetTitle
;
; Description:
;
;   Adds a title and a standard icon to a tooltip.
;
; Parameters:
;
;   p_Title - Tooltip title.  Limited to 99 characters.  The title is
;       automatically truncated to 99 characters if needed.
;
;   p_Icon - Tooltip icon. [Optional] See the *Remarks* section for more
;       information.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * The title of a tooltip appears above the text, in a different font. It is
;   not sufficient to have a title; the tooltip must have text as well, or it is
;   not displayed.
;   
; * When wParam contains an HICON, a copy of the icon is created by the tooltip
;   window.  ##### Rewrite so that it makes sense.  Delete if needed.
;   
; * When calling TTM_SETTITLE, the string pointed to by lParam must not exceed
;   100 TCHARs in length, including the terminating NULL.  Observation:  The
;   TTM_SETTITLE message will fail (return FALSE) if the title is more than 100
;   TCHARS in length, including the terminating NULL.  To avoid failure, the
;   title is automatically truncated to the first 99 characters if needed.
;   ##### Rewrite this entire paragraph.
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
TTM_SetTitle(hTT,p_Title,p_Icon=0x0)
    {
    Static Dummy2613

          ;-- Tooltip icons
          ,TTI_NONE   :=0
          ,TTI_INFO   :=1
          ,TTI_WARNING:=2
          ,TTI_ERROR  :=3

          ;-- Messages
          ,TTM_SETTITLEA:=0x420                         ;-- WM_USER + 32
          ,TTM_SETTITLEW:=0x421                         ;-- WM_USER + 33

    ;-- If needed, truncate the title
    if (StrLen(p_Title)>99)
        p_Title:=SubStr(p_Title,1,99)

    ;-- Set title
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_SETTITLEW:TTM_SETTITLEA,p_Icon,&p_Title,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel
    }


;------------------------------
;
; Function: TTM_SetToolInfo
;
; Description:
;
;   Sets the information that a tooltip control maintains for a tool.
;
; Parameters:
;
;   pTOOLINFO - Address to a TOOLINFO structure.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Remarks:
;
; * This function only updates the TOOLINFO structure for an existing tool.  All
;   updates to the TOOLINFO structure are performed outside of this function.
;   All information regarding the exact tool to be updated are determined by
;   hwnd and uId members of the TOOLINFO structure.
;
; * Some internal properties of a tool are established when the tool is created,
;   and are not recomputed when a TTM_SETTOOLINFO message is sent.  If values
;   are assigned to a TOOLINFO structure and then passed on to the tooltip
;   control with a TTM_SETTOOLINFO message, these properties may be lost.  The
;   application should first request the tool's current TOOLINFO structure by
;   sending the tooltip control a TTM_GETTOOLINFO message.  Then, modify the
;   members of this structure as needed and pass it back to the tooltip control
;   with the TTM_SETTOOLINFO message.
;
; * When calling TTM_SETTOOLINFO, the string pointed to by the lpszText member
;   of the TOOLINFO structure must not exceed 80 TCHARs in length, including the
;   terminating NULL.  Observation 1: If the text is greater than 80 TCHARS in
;   length, the text is truncated to 80 TCHARS.  Observation 2: The text is only
;   truncated if running in an ANSI environment.
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
TTM_SetToolInfo(hTT,pTOOLINFO)
    {
    Static TTM_SETTOOLINFOA:=0x409                      ;-- WM_USER + 9
          ,TTM_SETTOOLINFOW:=0x436                      ;-- WM_USER + 54

    ;-- Set tool info
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_SETTOOLINFOW:TTM_SETTOOLINFOA,0,pTOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;-- ##### Under construction/experimental
;-- ##### Incomplete.  Not sure these is a need for this function.
TTM_SetWindowTheme(hTT,p_TooltipVisualStyle="")
    {
    Static TTM_SETWINDOWTHEME:=0x200B
        ;-- CCM_SETWINDOWTHEME (CCM_FIRST (0x2000) + 0xB)

    ;-- ##### NTS: p_TooltipVisualStyle must be a Unicode string.

    DetectHiddenWindows On
    SendMessage TTM_SETWINDOWTHEME,0,p_TooltipVisualStyle,,ahk_id %hTT%
    outputdebug After SendMessage TTM_SETWINDOWTHEME... ErrorLevel=%ErrorLevel%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_TrackActivate
;
; Description:
;
;   Activates or deactivates a tracking tooltip.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   p_Activate - Set to TRUE (the default) to activate the tooltip.  Set to
;       FALSE to deactivate the tooltip.
;
; Observations:
;
;   When deactivating (p_Activate=False), the hControl and hWindow parameters
;   are effectively ignored.  The tooltip is deactivated regardless of the
;   values of the hControl and hWindow parameters.
;
;-------------------------------------------------------------------------------
TTM_TrackActivate(hTT,hControl=0,hWindow=0,p_Activate=True)
    {
    Static TTM_TRACKACTIVATE:=0x411                     ;-- WM_USER + 17

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId

    ;-- Activate/Deactivate tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_TRACKACTIVATE,p_Activate,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel
    }


;------------------------------
;
; Function: TTM_TrackDeactivate
;
; Description:
;
;   Deactivates a tracking tooltip.
;
;-------------------------------------------------------------------------------
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
/*
    #####
    This function is an experiment to see/show that the hControl and hWindow
    parameters are not used to deactivate a tracking tooltip.  According to
    initial tests, the tracking tooltip will be deactivated regardless of the
    values of the hControl and hWindow parameters.  This function does not
    assign values to uId (hControl) or hwnd (hWindow) members so they are null
    when the message is sent.

    Results?: So far, the tooltip always deactivates.
    #####
*/
TTM_TrackDeactivate(hTT)
    {
    Static TTM_TRACKACTIVATE:=0x411                     ;-- WM_USER + 17

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,TOOLINFO,0,"UInt")                    ;-- cbSize

    ;-- Deactivate tool
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_TRACKACTIVATE,False,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    Return ErrorLevel
    }


;------------------------------
;
; Function: TTM_TrackPosition
;
; Description:
;
;   Sets the position of a tracking tooltip.
;
; Parameters:
;
;   X, Y - The coordinates of the point at which the tracking tooltip will be
;       displayed. [Optional] See the *Remarks* section for more information.
;
;   p_CoordMode - The coordinate mode for the X and Y parameters. [Optional] If
;       set to FALSE (the default), the X and Y coordinate values are considered
;       to be relative to the active window.  If set to TRUE, the coordinates
;       are considered to be relative to the desktop (entire screen).  This
;       parameter is ignored if both the X and Y parameters are null.
;
; Remarks:
;
; * If the X and/or Y parameters are null (the default), the tooltip will be
;   shown near the mouse cursor.  Since the size of the tooltip window can
;   determine where the window is positioned, this function should only be 
;   called AFTER updating the tip text.
;
; Credit:
;
;   Most of the code to automatically position the tooltip window extracted from
;   the AutoHotkey source.
;
;-------------------------------------------------------------------------------
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
;-- ##### Experimental/Under construction
TTM_TrackPosition(hTT,X="",Y="",p_CoordMode=False)
    {
    Static Dummy0594

          ;-- System metric constants
          ,SM_CXVIRTUALSCREEN:=76
          ,SM_CYVIRTUALSCREEN:=77
          ,SM_XVIRTUALSCREEN :=78
          ,SM_YVIRTUALSCREEN :=79

          ;-- System metric values
          ,s_CXVIRTUALSCREEN
          ,s_CYVIRTUALSCREEN
          ,s_XVIRTUALSCREEN
          ,s_YVIRTUALSCREEN

          ;-- Virtual desktop values
          ,vdt_Left
          ,vdt_Top
          ,vdt_Right
          ,vdt_Bottom
          ,vdt_Width
          ,vdt_Height

          ;-- Message
          ,TTM_TRACKPOSITION:=0x412                     ;-- WM_USER + 18

    ;-- Workarounds for AutoHotkey Basic and x64
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    PtrSize:=A_PtrSize ? A_PtrSize:4

    ;-- Initialize
    one_or_both_coords_specified  :=(X<>"" or Y<>"")
    one_or_both_coords_unspecified:=(X="" or Y="")

    ;-- Collect/Calculate virtual desktop values
    if not s_CXVIRTUALSCREEN
        {
        SysGet s_XVIRTUALSCREEN,%SM_CXVIRTUALSCREEN%
        SysGet s_YVIRTUALSCREEN,%SM_CYVIRTUALSCREEN%
        SysGet s_CXVIRTUALSCREEN,%SM_XVIRTUALSCREEN%
        SysGet s_CYVIRTUALSCREEN,%SM_YVIRTUALSCREEN%

        vdt_Left  :=s_XVIRTUALSCREEN
        vdt_Top   :=s_YVIRTUALSCREEN
        vdt_Right :=s_CXVIRTUALSCREEN+s_XVIRTUALSCREEN
        vdt_Bottom:=s_YVIRTUALSCREEN+s_CYVIRTUALSCREEN
        vdt_Width :=vdt_Right-vdt_Left
        vdt_Height:=vdt_Bottom-vdt_Top
;;;;;        outputdebug vdt_Left=%vdt_Left%, vdt_Top=%vdt_Top%, vdt_Right=%vdt_Right%, vdt_Bottom=%vdt_Bottom%
        }

    ;-- If needed, collect the current cursor position and set the default
    ;   tracking position
    if one_or_both_coords_unspecified
        {
        ;-- Get the current cursor position
        VarSetCapacity(POINT,8,0)
        DllCall("GetCursorPos",PtrType,&POINT)
        l_CursorPosX:=NumGet(POINT,0,"Int")
        l_CursorPosY:=NumGet(POINT,4,"Int")
    
        ;-- Set the default position.  The offset (16|20) is used to prevent the
        ;   tooltip from overlapping large cursors.
        l_TrackPosX:=l_CursorPosX+16
;;;;;        l_TrackPosY:=l_CursorPosY+16
        l_TrackPosY:=l_CursorPosY+20

;;;;;        ;-- Set the default position.  16 is used to prevent the tooltip from
;;;;;        ;   overlapping large cursors.
;;;;;        l_TrackPosX:=l_CursorPosX
;;;;;        l_TrackPosY:=l_CursorPosY+s_CYCURSOR
        }

    ;-- One or both coordinates specified?
    if one_or_both_coords_specified
        {
        VarSetCapacity(RECT,16,0)  ;-- Sets all values to zero
        if not p_CoordMode
            {
            ;-- Get the RECT for the foreground (active) window
            if not DllCall("GetWindowRect",PtrType,DllCall("GetForegroundWindow",PtrType),PtrType,&RECT)
                Return  ;-- This only bounces if the DllCall fails (very rare)
            }

        ;-- If needed, convert relative coordinates to screen coordinates.  If
        ;   screen coordinates are specified (p_CoordMode=True), no conversion
        ;   is performed.
        if X is Integer
            l_TrackPosX:=X+NumGet(RECT,0,"Int")         ;-- left
    
        if Y is Integer
            l_TrackPosY:=Y+NumGet(RECT,4,"Int")         ;-- top
        }

;;;;;	RECT rect = {0};
;;;;;	if ((*aX || *aY) && !(g.CoordMode & COORD_MODE_TOOLTIP)) // Need the rect.
;;;;;	{
;;;;;		if (!GetWindowRect(GetForegroundWindow(), &rect))
;;;;;			return OK;  // Don't bother setting ErrorLevel with this command.
;;;;;	}
;;;;;	//else leave all of rect's members initialized to zero.
;;;;;
;;;;;	// This will also convert from relative to screen coordinates if rect contains non-zero values:
;;;;;	if (*aX)
;;;;;		pt.x = ATOI(aX) + rect.left;
;;;;;	if (*aY)
;;;;;		pt.y = ATOI(aY) + rect.top;


;;;;;    ;-- Get Tooltip window position and size
;;;;;    VarSetCapacity(RECT,16,0)
;;;;;    DllCall("GetWindowRect",PtrType,hTT,PtrType,&RECT)
;;;;;;;;;;    tt_Left  :=NumGet(RECT,0,"Int")
;;;;;;;;;;    tt_Top   :=NumGet(RECT,4,"Int")
;;;;;;;;;;    tt_Right :=NumGet(RECT,8,"Int")
;;;;;;;;;;    tt_Bottom:=NumGet(RECT,12,"Int")
;;;;;;;;;;    tt_Width :=tt_Right-tt_Left
;;;;;;;;;;    tt_Height:=tt_Bottom-tt_Top
;;;;;
;;;;;    tt_Width :=NumGet(RECT,8,"Int")-NumGet(RECT,0,"Int")
;;;;;        ;-- Width=Right-Left
;;;;;
;;;;;    tt_Height:=NumGet(RECT,12,"Int")-NumGet(RECT,4,"Int")
;;;;;        ;-- Height=Bottom-Top

    ;-- Get Tooltip window size
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    WinGetPos,,,tt_Width,tt_Height,ahk_ID %htt%
    DetectHiddenWindows %l_DetectHiddenWindows%

    ;-- If needed, update the track position so that the tooltip will fit within
    ;   the virtual desktop
	if (l_TrackPosX+tt_Width>=vdt_Right)
		{
;;;;;		l_TrackPosX:=vdt_Right-tt_Width-1
        l_TrackPosX:=(tt_Width>=vdt_Width) ? vdt_Left:vdt_Right-tt_Width-1
        outputdebug vdt_Right=%vdt_Right%, tt_Width=%tt_Width%
        outputdebug % "l_TrackPosX updated to: " . l_TrackPosX
		}

	if (l_TrackPosY+tt_Height>=vdt_Bottom)
		{
		l_TrackPosY:=vdt_Bottom-tt_Height-1
        outputdebug % "l_TrackPosY updated to: " . l_TrackPosY
		}

;;;;;	if (one_or_both_coords_unspecified)
;;;;;	{
;;;;;		// Since Tooltip is being shown at the cursor's coordinates, try to ensure that the above
;;;;;		// adjustment doesn't result in the cursor being inside the tooltip's window boundaries,
;;;;;		// since that tends to cause problems such as blocking the tray area (which can make a
;;;;;		// tooltip script impossible to terminate).  Normally, that can only happen in this case
;;;;;		// (one_or_both_coords_unspecified == true) when the cursor is near the buttom-right
;;;;;		// corner of the screen (unless the mouse is moving more quickly than the script's
;;;;;		// ToolTip update-frequency can cope with, but that seems inconsequential since it
;;;;;		// will adjust when the cursor slows down):
;;;;;		ttw.left = pt.x;
;;;;;		ttw.top = pt.y;
;;;;;		ttw.right = ttw.left + tt_width;
;;;;;		ttw.bottom = ttw.top + tt_height;
;;;;;		if (pt_cursor.x >= ttw.left && pt_cursor.x <= ttw.right && pt_cursor.y >= ttw.top && pt_cursor.y <= ttw.bottom)
;;;;;		{
;;;;;			// Push the tool tip to the upper-left side, since normally the only way the cursor can
;;;;;			// be inside its boundaries (when one_or_both_coords_unspecified == true) is when the
;;;;;			// cursor is near the bottom right corner of the screen.
;;;;;			pt.x = pt_cursor.x - tt_width - 3;    // Use a small offset since it can't overlap the cursor
;;;;;			pt.y = pt_cursor.y - tt_height - 3;   // when pushed to the the upper-left side of it.
;;;;;		}
;;;;;	}

    if one_or_both_coords_unspecified
        {
		;-- Since the Tooltip is being shown at the cursor's coordinates, try to
        ;   ensure that the above adjustment doesn't result in the cursor being
        ;   inside the tooltip's window boundaries, since that tends to cause
        ;   problems such as blocking the tray area (which can make a tooltip
        ;   script impossible to terminate).  Normally, that can only happen in
        ;   this case (one_or_both_coords_unspecified == true) when the cursor
        ;   is near the buttom-right corner of the screen (unless the mouse is
        ;   moving more quickly than the script's ToolTip update-frequency can
        ;   cope with, but that seems inconsequential since it will adjust when
        ;   the cursor slows down)
        if (l_CursorPosX>=l_TrackPosX
        and l_CursorPosX<=(l_TrackPosX+tt_Width)
        and l_CursorPosY>=l_TrackPosY
        and l_CursorPosY<=(l_TrackPosY+tt_height))
            {
			;-- Push the tool tip to the upper-left side, since normally the
            ;   only way the cursor can be inside its boundaries (when
            ;   one_or_both_coords_unspecified is TRUE) is when the cursor is
            ;   near the bottom right corner of the screen.
            ;
            ;   Use a small offset since it can't overlap the cursor when pushed
            ;   to the the upper-left side of it.
			l_TrackPosX:=l_CursorPosX-tt_width-3
			l_TrackPosY:=l_CursorPosY-tt_height-3
            }
        }

    ;-- Set position
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage TTM_TRACKPOSITION,0,l_TrackPosX&0xFFFF|(l_TrackPosY&0xFFFF)<<16,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;;;;;/*
;;;;;  Description:
;;;;;    Sets the position of a tracking tooltip.
;;;;;
;;;;;  Parameters:
;;;;;    X, Y - The coordinate of the point at which the tracking tooltip will be
;;;;;        displayed, in screen coordinates.
;;;;;
;;;;;  Remarks:
;;;;;    The tooltip control chooses where to display the tooltip window based on the
;;;;;    coordinates you provide with this message. This causes the tooltip window to
;;;;;    appear beside the tool to which it corresponds. To have tooltip windows
;;;;;    displayed at specific coordinates, include the TTF_ABSOLUTE flag in the
;;;;;    uFlags member of the TOOLINFO structure when adding the tool.
;;;;;*/
;;;;;TTM_TrackPosition(hTT,X,Y)
;;;;;    {
;;;;;    Static TTM_TRACKPOSITION:=0x412                     ;-- WM_USER + 18
;;;;;    l_DetectHiddenWindows:=A_DetectHiddenWindows
;;;;;    DetectHiddenWindows On
;;;;;    SendMessage TTM_TRACKPOSITION,0,X&0xFFFF|(Y&0xFFFF)<<16,,ahk_id %hTT%
;;;;;    DetectHiddenWindows %l_DetectHiddenWindows%
;;;;;    }


;------------------------------
;
; Function: TTM_NoTrackPosition
;
; Description:
;
;   ##### under construction. 
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
;   xxxxxx
;
;-------------------------------------------------------------------------------
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
/*
  #####
  The original thought was to use this function to auto-position a tooltip that
  is not a tracking tool and is not attached to a control.  However, this
  function appears to be useful by tooltips with a number of different
  attributes.  Need to identify and documented all of them.  In theory, this
  function shouldn't work at all for some tooltips but it does under certain
  conditions.  Need to figure out why it does what it does.

  Function name (TTM_NoTrackPosition) is good and bad.  Anything better?
  #####
*/
TTM_NoTrackPosition(hTT)
    {
    Static TTM_TRACKPOSITION:=0x412                     ;-- WM_USER + 18
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    Random RandomX,0x0000,0xFFFF
    Random RandomY,0x0000,0xFFFF
    SendMessage TTM_TRACKPOSITION,0,RandomX&0xFFFF|(RandomY&0xFFFF)<<16,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_Update
;
; Description:
;
;   Forces the current tooltip to be redrawn.
;
; Observations:
;
;   Under most circumstances, this message is not needed because the Tooltip
;   control does a good job of drawing/redrawing when needed.  However, there
;   are a few circumstances where this message comes in handy.
;
;-------------------------------------------------------------------------------
TTM_Update(hTT)
    {
    Static TTM_UPDATE:=0x41D                            ;-- WM_USER + 29
;;;;;    l_DetectHiddenWindows:=A_DetectHiddenWindows
;;;;;    DetectHiddenWindows On
    SendMessage TTM_UPDATE,0,0,,ahk_id %hTT%
;;;;;    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;------------------------------
;
; Function: TTM_UpdateTipText
;
; Description:
;
;   Sets (updates) the tooltip text for a tool.
;
; Parameters:
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
;   xxxxx - xxxxx.
;
; Remarks:
;
;   xxxxxx
;
; Observations:
;
; * The tooltip window will not show if the the tooltip text is null.
;   ##### Does it hide if showing and then text set to null?  Need to test.
;
; * ##### Anomaly: Updating the tool text while the tooltip is showing will
;   cause the position of the tooltip to move relative to the current mouse
;   cursor.  Not sure why.  ##### Update 20130514: Automatic repositioning does
;   not occur with a tracking tooltip attached to a GUI control.  There may be
;   other conditions. Need to check. 
;
; * ##### Updating the tool text while the tooltip is showing will reset the
;   AutoPop delay time.  Example: If the AutoPop delay time is 5 seconds and the
;   text is updated after showing for 2 seconds, the tip will not AutoPop until
;   after a total of 7 seconds.
;
; * For tracking tooltips (TTF_TRACK flag used), a tooltip is automatically
;   deactivated if the tooltip text is set to null.  The tooltip will remain
;   deactivated until the tooltip text is set to a non-null value _and_ the
;   tooltip is reactivated (TTM_TRACKACTIVATE message).  This information does
;   not appear to be documented anywhere.
;
;-------------------------------------------------------------------------------
TTM_UpdateTipText(hTT,hControl,hWindow,p_Text)
    {
    Static TTM_UPDATETIPTEXTA:=0x40C                    ;-- WM_USER + 12
          ,TTM_UPDATETIPTEXTW:=0x439                    ;-- WM_USER + 57

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Create, initialize, and populate TOOLINFO structure
    cbSize:=VarSetCapacity(TOOLINFO,(A_PtrSize=8) ? 64:44,0)
    NumPut(cbSize,  TOOLINFO,0,"UInt")                  ;-- cbSize
    NumPut(hWindow, TOOLINFO,8,PtrType)                 ;-- hwnd
    NumPut(hControl,TOOLINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- uId
    NumPut(&p_Text, TOOLINFO,(A_PtrSize=8) ? 48:36,PtrType)
        ;-- lpszText

    ;-- Update tooltip text
    l_DetectHiddenWindows:=A_DetectHiddenWindows
    DetectHiddenWindows On
    SendMessage A_IsUnicode ? TTM_UPDATETIPTEXTW:TTM_UPDATETIPTEXTA,0,&TOOLINFO,,ahk_id %hTT%
    DetectHiddenWindows %l_DetectHiddenWindows%
    }


;-----------------------------
;
; Function: TTM_Unicode2ANSI
;
; Description:
;
;   Maps a UTF-16 (wide character) string to a character string (ANSI).
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   lpWideCharStr - Address to UTF-16 (wide character) string.
;
;   MultiByteStr - Variable to store character string (ANSI).
;
; Credit:
;
;   Function adapted from the COM library.  Original author: Sean
;
;-------------------------------------------------------------------------------
TTM_Unicode2ANSI(lpWideCharStr,ByRef MultiByteStr)
    {
    Static CP_ACP:=0    ;-- The system default Windows ANSI code page.

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Collect size
    nSize:=DllCall("WideCharToMultiByte"
            ,"UInt",CP_ACP
                ;-- CodePage [UINT,in]
            ,"UInt",0
                ;-- dwFlags [DWORD,in]
            ,PtrType,lpWideCharStr
                ;-- lpWideCharStr [LPCWSTR,in].  Pointer to Unicode string.
            ,"Int",-1
                ;-- cchWideChar [Int,in].  Size, in characters, of the string
                ;   indicated by lpWideCharStr.  -1=String is null terminated.
            ,PtrType,0
                ;-- lpMultiByteStr [LPSTR,out].  Pointer to a buffer that
                ;   receives the converted string.  Not used/specified here.
            ,"Int",0
                ;-- cbMultiByte [Int,in].  Size, in bytes, of the buffer
                ;   indicated by lpMultiByteStr.  When set to 0, the function
                ;   returns the required buffer size for lpMultiByteStr.
            ,PtrType,0
                ;-- lpDefaultChar [LPCSTR,in].  Not used.
            ,PtrType,0)
                ;-- lpUsedDefaultChar [LPBOOL,out].  Not used.

    ;-- Convert to ANSI
    VarSetCapacity(MultiByteStr,nSize,0)  ;-- Size includes terminating null
    DllCall("WideCharToMultiByte"
            ,"UInt",CP_ACP
                ;-- CodePage [UINT,in]
            ,"UInt",0
                ;-- dwFlags [DWORD,in]
            ,PtrType,lpWideCharStr
                ;-- lpWideCharStr [LPCWSTR,in].  Pointer to Unicode string.
            ,"Int",nSize
                ;-- cchWideChar [Int,in].  Size, in characters, of the string
                ;   indicated by lpWideCharStr.  For this function, nSize
                ;   includes the terminating null if found.
            ,"Str",MultiByteStr
                ;-- lpMultiByteStr [LPSTR,out].  Pointer to a buffer that
                ;   receives the converted string.
            ,"Int",nSize
                ;-- cbMultiByte [Int,in].  Size, in bytes, of the buffer
                ;   indicated by lpMultiByteStr.
            ,PtrType,0
                ;-- lpDefaultChar [LPCSTR,in].  Not used.
            ,PtrType,0)
                ;-- lpUsedDefaultChar [LPBOOL,out].  Not used.

    Return &MultiByteStr
    }


TTM_WINDOWFROMPOINT(hTT)
    {
    Static TTM_WINDOWFROMPOINT:=0x410                   ;-- WM_USER + 16
    }
