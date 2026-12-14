/*
Title: ListView Library v0.0.3

Understanding This Library:

Unlike the related AutoHotkey commands and functions, this library uses
Microsoft terms and index ranges when possible.  This means there is little or
no term conversion when referencing Microsoft documentation and little or no
conversion when a library function calls a Microsoft API, sends a message to a
Microsoft control, or calls another function in this library.  The following are
the most important differences:


*Terminology Differences*
=========================
AutoHotkey primarily uses the term "ListView" when referring to the ListView
control.  Microsoft uses "List View", "list view", "ListView", "listview",
"List-View", "List-view", and "list-view" interchangeably.  Note: Although
Microsoft uses the term "List View" to refer to the ListView control, be aware
that "List" is one of the five ListView viewing modes and so the term "List
View" can also mean one of the five viewing modes.  Yes, I know it's confusing.

To describe the dimensions of the ListView control, AutoHotkey uses the term
"Row" to describe the X dimension and "Column" to describe the Y dimension.
"Column" is used  to describe all elements of a specific column
(Ex: LV_ModifyCol(Column) or a single element of a specific row
(Ex: LV_GetText(x,Row,Column)).  Microsoft uses "Item" to describe the X
dimension.  For the Y dimension, Microsoft uses the terms "Column" and
"Subitem".  Microsoft usually uses the term "Column" to describe the entire Y
dimension.  Ex: Column 2 for all items.  A "Subitem" is a specific column for a
specific item.  Ex: Item 23, Subitem 2.

Note: In the Microsoft documentation, "Subitem" is many times referred to as a
one-based index.  It is a one-based index, but _only_ in Microsoft thinking.  If
a ListView control has only one column, the control, in Microsoft thinking, does
not have any subitems and so therefore the subitem index value for the one and
only column is zero (0).  If a ListView control has 2 columns, the control has
text for the item and text for the one subitem and so therefore the subitem
index is one (1).  Although it's important to understand how we got here, it's
best, IMHO, to skip past the Microsoft thinking in this case and refer to the
subitem as a zero-based index where the first column is index 0, the second
column is index 1, and so on.

AutoHotkey consistently uses the term "Report" as one of the five viewing modes
of the ListView control.  Microsoft uses the terms "Report" and "Details"
interchangeably.

AutoHotkey uses the term "IconSmall" as the label for one of the five viewing
modes.  Microsoft uses the term "small icon" instead.


*Indexes*
=========
In AutoHotkey, all ListView indexes are 1-based, i.e. the first element is 1,
the second element is 2, and so on.  This includes the Row, Column, and Icon
indexes.  For 1-based indexes, the value 0 is out of range or is used as an
indicator of "all" elements.  Many times a AutoHotkey ListView function will
return 0 to indicate that the request failed.  Accordingly, the developer can
use the return value of ListView function as part of a simple boolean test.  For
example, the test "if LV_GetNext(23)" will test as FALSE if there are no
selected rows past row 23.

In this library, all indexes are zero-based, i.e. the first element is 0, the
second element is 1, and so on.  This includes the Item, Subitem, and Icon
indexes.  For zero-based indexes, zero (0) is a valid in-range element.  When
specified as a parameter, -1 is many times used to indicate "all" elements or to
indicate the beginning of the ListView control.  When returned from a function,
-1 is many times an indication of failure or error.  Using the function as part
of a simple boolean test may not work as expected because testing against -1 will
return TRUE.  Consider the return value very carefully when performing "if"
tests.  Many of the the library functions return boolean values (TRUE or FALSE)
but others return an zero-based index value and -1 can be returned.  For these
functions, be sure to include the index value as part of the test.  For example,
"If (LVM_GetNext(hLV,43)>-1)" will test as TRUE if a selected item past item
index 43 exists.


*Requirements*
==============
Unless specifically stated otherwise, the minimum supported operating system is
Windows 2000.  Exceptions, if any, are noted in the documentation written for
each function.

Reference:
    Title:  List View Messages
    Link:   http://msdn.microsoft.com/en-us/library/ff485961(v=VS.85).aspx

Documentation note:

    LVM_FIRST:=0x1000  ;-- 4096 decimal

Group: Overview

    This library xxxxx


Group: Notes

xxxxx

Debugging:

    *<OutputDebug at http://www.autohotkey.com/docs/commands/OutputDebug.htm>*
    statements in the core of some of the functions that only execute on
    condition are permanent and are provided to help the developer find and
    eliminate errors.


Group: Links

    LVM Reference Guide
    - <http://msdn.microsoft.com/en-us/library/ff485961(v=VS.85).aspx>


Group: Credit

    This library was partially inspired by ListView handle library by *Solar*.
    <http://www.autohotkey.com/board/topic/41650-ahk-l-60-listview-handle-library-101/>
    and the #####


Group: Functions
*/


;-----------------------------
;
; Function: LVM_ActivateParent
;
; Description:
;
;   Activates (makes foremost) the parent window of the ListView control if
;   needed.  If the window is minimized, it is automatically restored prior to
;   being activated.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Calls To Other Functions:
;
; * <LVM_GetParent>
;
; Remarks:
;
; * This function only actives the parent window of the ListView control.  It
;   does not give focus to the ListView control.  If needed, call <LVM_SetFocus>
;   instead of or in addition to this function.
;
;-------------------------------------------------------------------------------
LVM_ActivateParent(hLV)
    {
    ;-- Get handle to the parent window
    hParent:=LVM_GetParent(hLV)

    ;-- Activate if needed
    IfWinNotActive ahk_id %hParent%
        {
        WinActivate ahk_id %hParent%

        ;-- Still not active? (rare)
        IfWinNotActive ahk_id %hParent%
            {
            ;-- Give the window an additional 350 ms to activate
            WinWaitActive ahk_id %hParent%,,0.35
            if ErrorLevel
                Return False
            }
        }

    Return True
    }


;-----------------------------
;
; Function: LVM_ANSI2Unicode
;
; Description:
;
;   Maps a character string (ANSI) to a UTF-16 (wide character) string.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   lpMultiByteStr - Address to a character string (ANSI).
;
;   WideCharStr - Variable to store UTF-16 (wide character) string.
;
; Credit:
;
;   Function adapted from the COM library.  Original author: Sean
;
;-------------------------------------------------------------------------------
LVM_ANSI2Unicode(lpMultiByteStr,ByRef WideCharStr)
    {
    Static CP_ACP:=0    ;-- The system default Windows ANSI code page

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Collect size, in characters
    nSize:=DllCall("MultiByteToWideChar"
            ,"UInt",CP_ACP
                ;-- CodePage [UINT,in]
            ,"UInt",0
                ;-- dwFlags [DWORD,in]
            ,PtrType,lpMultiByteStr
                ;-- lpMultiByteStr [LPCSTR,in].  Pointer to the character
                ;   string to convert.
            ,"Int",-1
                ;-- cbMultiByte [Int,in].  Size, in bytes, of the string
                ;   indicated by the lpMultiByteStr parameter.  -1=Process the
                ;   entire string, including terminating null.
            ,PtrType,0
                ;-- lpWideCharStr [LPWSTR,out].  Pointer to a buffer that
                ;   receives the converted string.  Not used here.
            ,"Int",0)
                ;-- cchWideChar [Int,in].  Size, in characters, of the buffer
                ;   indicated by lpWideCharStr.  If 0, the function returns the
                ;   required buffer size, in characters, including any
                ;   terminating null character.

    ;-- Convert
    VarSetCapacity(WideCharStr,nSize*2,0)  ;-- Size in bytes
    DllCall("MultiByteToWideChar"
            ,"UInt",CP_ACP
                ;-- CodePage [UINT,in]
            ,"UInt",0
                ;-- dwFlags [DWORD,in]
            ,PtrType,lpMultiByteStr
                ;-- lpMultiByteStr [LPCSTR,in].  Pointer to the character
                ;   string to convert.
            ,"Int",nSize
                ;-- cbMultiByte [Int,in].  Size, in bytes, of the string
                ;   indicated by the lpMultiByteStr parameter.
            ,"Str",WideCharStr
                ;-- lpWideCharStr [LPWSTR,out].  Pointer to a buffer that
                ;   receives the converted string.
            ,"Int",nSize)
                ;-- cchWideChar [Int,in].  Size, in characters, of the buffer
                ;   indicated by lpWideCharStr.

    Return &WideCharStr
    }


;-- ##### Under construction
/*

  Description: Internal function used by the LVM_AddItem, LVM_InsertItem, and
    LVM_ModifyItem functions.

  Parameters:

    p_Mode - Operation mode of the function.  Valid values are "Add", "Insert",
        and "Modify".

    p_Item - Zero-based item index.  For the "Add" mode, this parameter is
        ignored.  For the "Modify" mode, this option can be set to -1 to
        indicate that the request will be applied to all items.

    p_Options - A string containing zero or more space-delimited options that
        add, change, or remove attributes from one or more items.  These options
        are modeled after the Options parameter of AutoHotkey LV_Add, LV_Insert,
        and LV_Modify functions.

        (start code)
        Option
        ------

                Description
                -----------

        Check
        +Check

                Check (show a checkmark on the) item.

        -Check

                Uncheck (remove checkmark from the) item.

        Cut
        +Cut

                Mark the item for a cut-and-paste operation.

        -Cut

                Unmark the item for a cut-and-paste operation.

        Col

                Specify "Col" followed immediately the column index at which to
                begin applying the p_Textx parameter values.  Ex: "Col47".  If
                not specified, "Col0" is assumed.

        Drop
        DropH
        DropHilited
        +Drop
        +DropH
        +DropHilited

                Highlight the item as a drag-and-drop target.

        -Drop
        -DropH
        -DropHilited

                Unhighlight the item as a drag-and-drop target.

        Focus
        +Focus

                Sets keyboard focus (often used in conjunction with the 'Select"
                or "+Select" options).  Important: Only one item can have
                keyboard focus at a time.  Using this option with a p_Item value
                of -1 (all items) may cause this message to fail.

        -Focus

                Removes keyboard focus from the item.

        Icon

                Specify "Icon" followed immediately by the desired icon index.
                Ex: "Icon4".  If not specified on creation (Add or Insert),
                "Icon0" is assumed.

        Indent

                Specify "Indent" followed immediately by the desired indention
                level.  Ex: "Indent2".

        Select
        +Select
                Selects the item.

        -Select

                Unselects the item.

        Vis
        +Vis

                Ensures that the item is completely visible, scrolling the
                ListView if necessary.  This option is only considered if
                p_Mode="Modify" and p_Item is not -1 (all items).
        (end)

    p_Text1...p_Text20 - These optional parameters contain the column text for
        the specified item.  If p_Mode="Modify" and p_Item=-1 (all items), these
        parameters are ignored.  Note: This function can only populate the text
        of 20 consecutive columns at a time.  To update more than 20 columns,
        simply call this function again and set the "Col" option to the
        appropriate column index.  Ex: "Col20".

  Returns:

    If "Add" or "Insert" mode, returns the index of the new item if successful,
    or -1 otherwise.  If "Modify" mode, returns TRUE if successful, or FALSE
    otherwise.

  Remarks:

    This function duplicates, for the most part, the functionality of the
    LV_Add, LV_Insert, and LV_Modify AutoHotkey functions.  It was written to
    allow the developer to access multiple ListView objects simultaneously.
    When adding, inserting, or modifying a small or medium number of items, this
    function operates with surprising efficiency.  However, when a large or very
    large number of items are affected, the deficiency of this function can
    become a limiting factor.  To improve response, use the built-in AutoHotkey
    functions whenever needed, especially when adding or updating a large number
    of items.
*/

LVM_AddInsModItem:  ;-- ##### Temporary label
return

LVM_AddInsModItem(hLV
    ,p_Mode
    ,p_Item
    ,p_Options
    ,p_Text1 ="#@!^`%$}|*&"
    ,p_Text2 ="#@!^`%$}|*&"
    ,p_Text3 ="#@!^`%$}|*&"
    ,p_Text4 ="#@!^`%$}|*&"
    ,p_Text5 ="#@!^`%$}|*&"
    ,p_Text6 ="#@!^`%$}|*&"
    ,p_Text7 ="#@!^`%$}|*&"
    ,p_Text8 ="#@!^`%$}|*&"
    ,p_Text9 ="#@!^`%$}|*&"
    ,p_Text10="#@!^`%$}|*&"
    ,p_Text11="#@!^`%$}|*&"
    ,p_Text12="#@!^`%$}|*&"
    ,p_Text13="#@!^`%$}|*&"
    ,p_Text14="#@!^`%$}|*&"
    ,p_Text15="#@!^`%$}|*&"
    ,p_Text16="#@!^`%$}|*&"
    ,p_Text17="#@!^`%$}|*&"
    ,p_Text18="#@!^`%$}|*&"
    ,p_Text19="#@!^`%$}|*&"
    ,p_Text20="#@!^`%$}|*&")
    {
;;;;;    outputdebug Function: %A_ThisFunc%
;;;;;    outputdebug hLV=%hLV%, p_Mode=%p_Mode%, p_Item=%p_Item%, p_Options=%p_Options%, p_Text1=%p_Text1%, p_Text2=%p_Text2%
    Static Dummy8382
          ,FirstCall:=True
          ,MAXINT             :=0x7FFFFFFF
          ,PtrType
          ,s_TextParamNotSet  :="#@!^`%$}|*&"
          ,sizeofLVITEM

          ,LVIF_TEXT          :=0x1
          ,LVIF_IMAGE         :=0x2
          ,LVIF_PARAM         :=0x4
          ,LVIF_STATE         :=0x8
          ,LVIF_INDENT        :=0x10
          ,LVIF_GROUPID       :=0x100
          ,LVIF_COLUMNS       :=0x200
          ,LVIF_NORECOMPUTE   :=0x800
          ,LVIF_DI_SETITEM    :=0x1000
          ,LVIF_COLFMT        :=0x10000

          ;-- State flags
          ,LVIS_FOCUSED       :=0x1
          ,LVIS_SELECTED      :=0x2
          ,LVIS_CUT           :=0x4
          ,LVIS_DROPHILITED   :=0x8
          ,LVIS_OVERLAYMASK   :=0xF00
          ,LVIS_UNCHECKED     :=0x1000
          ,LVIS_CHECKED       :=0x2000
          ,LVIS_STATEIMAGEMASK:=0xF000

          ;-- Messages
          ,LVM_INSERTITEMA    :=0x1007                  ;-- LVM_FIRST + 7
          ,LVM_INSERTITEMW    :=0x104D                  ;-- LVM_FIRST + 77
          ,LVM_SETITEMA       :=0x1006                  ;-- LVM_FIRST + 6
          ,LVM_SETITEMW       :=0x104C                  ;-- LVM_FIRST + 76
          ,LVM_SETITEMTEXTA   :=0x102E                  ;-- LVM_FIRST +  46
          ,LVM_SETITEMTEXTW   :=0x1074                  ;-- LVM_FIRST + 116

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    l_Column       :=0      ;-- Default if "Col" option not set
    l_Icon         :=-2     ;-- -2 indicates that "Icon" option is not set
    l_Indent       :=-1     ;-- -1 indicates that "Indent" option is not set
    l_Mask         :=0
    l_RC           :=True
    l_State        :=0
    l_StateMask    :=0
    l_EnsureVisible:=False

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;-- p_Item
    StringUpper p_Mode,p_Mode,T  ;-- Just in case StringCaseSense is On
    if p_Mode in A,Add
        p_Item:=MAXINT
     else
        if p_Mode in I,Insert
            if (p_Item<0)
                p_Item:=MAXINT

    ;-- p_Options
    p_Options=%p_Options%  ;-- AutoTrim
    Loop
        {
        ;-- Get rid of extraneous space characters
        StringReplace
            ,p_Options
            ,p_Options
            ,%A_Space%%A_Space%,%A_Space%
            ,UseErrorLevel

        if (ErrorLevel=0)
            Break
        }

    ;[===================]
    ;[  Process options  ]
    ;[===================]
    Loop Parse,p_Options,%A_Space%
        {
        ;-- Drop unattached "+" or "-" characters
        if A_LoopField in +,-
            Continue

        l_Option:=A_LoopField
        l_Adding:=True  ;-- Default for each option
        if (SubStr(l_Option,1,1)="+")
            StringTrimLeft l_Option,l_Option,1
         else
            if (SubStr(l_Option,1,1)="-")
                {
                l_Adding:=False
                StringTrimLeft l_Option,l_Option,1
                }

        if (SubStr(l_Option,1,3)="Col")     ;-- Column. Syntax is strict
            {
            t_Column:=SubStr(l_Option,4)
            if t_Column is Integer
                {
                l_MaxColumn:=LVM_GetColumnCount(hLV)-1
                if t_Column Between 0 and %l_MaxColumn%
                    l_Column:=t_Column
                }

            Continue
            }

        if (SubStr(l_Option,1,5)="Check")   ;-- "Check", "Checked", etc.
            {
            l_StateMask|=LVIS_STATEIMAGEMASK
            l_State|=(l_Adding) ? LVIS_CHECKED:LVIS_UNCHECKED
            Continue
            }

        if (SubStr(l_Option,1,3)="Cut")     ;-- "Cut"
            {
            l_StateMask|=LVIS_CUT
            if l_Adding
                l_State|=LVIS_CUT

            Continue
            }

        if (SubStr(l_Option,1,4)="Drop")    ;-- "Drop", "DropH", "DropHilited", etc.
            {
            l_StateMask|=LVIS_DROPHILITED
            if l_Adding
                l_State|=LVIS_DROPHILITED

            Continue
            }

        if (SubStr(l_Option,1,5)="Focus")   ;-- "Focus", "Focused", etc.
            {
            l_StateMask|=LVIS_FOCUSED
            if l_Adding
                l_State|=LVIS_FOCUSED

            Continue
            }

        if (SubStr(l_Option,1,4)="Icon")    ;-- Icon.
            {
            l_Icon:=-1
                ;-- Default value.  -1 is what AutoHotkey sets this value to if
                ;   a blank/null or invalid icon number is provided.

            t_Icon:=SubStr(l_Option,5)
            if t_Icon is Integer
                if (t_Icon>=-1) ;-- Minimum value is -1
                    l_Icon:=t_Icon

            Continue
            }

        if (SubStr(l_Option,1,6)="Indent")  ;-- Indent. Syntax is strict.
            {
            l_Indent:=0
                ;-- Default value if indent level is null/blank or contains an
                ;   invalid indent level.

            t_Indent:=SubStr(l_Option,7)
            if t_Indent is Integer
                if (t_Indent>-1)
                    l_Indent:=t_Indent

            Continue
            }

        if (SubStr(l_Option,1,6)="Select")  ;-- "Select", "Selected", etc.
            {
            l_StateMask|=LVIS_SELECTED
            if l_Adding
                l_State|=LVIS_SELECTED

            Continue
            }

        if (SubStr(l_Option,1,3)="Vis")     ;-- "Vis", "Visible", etc.
            {
            if l_Adding
                l_EnsureVisible:=True

            Continue
            }
        }

    ;[============]
    ;[  Set mask  ]
    ;[============]
    if (l_Icon>-2)
        l_Mask|=LVIF_IMAGE

    if (l_Indent>-1)
        l_Mask|=LVIF_INDENT

    if l_StateMask  ;-- At least one state option
        l_Mask|=LVIF_STATE

    if (l_Column=0 and p_Text1<>s_TextParamNotSet)
        l_Mask|=LVIF_TEXT

    ;[====================]
    ;[   Define/Populate  ]
    ;[  LVITEM Structure  ]
    ;[====================]
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(l_Mask,     LVITEM,0,"UInt")                 ;-- mask
    NumPut(p_Item,     LVITEM,4,"Int")                  ;-- iItem
    NumPut(l_State,    LVITEM,12,"UInt")                ;-- state
    NumPut(l_StateMask,LVITEM,16,"UInt")                ;-- stateMask
    NumPut(&p_Text1,   LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
        ;-- pszText
    NumPut(l_Icon,     LVITEM,(A_PtrSize=8) ? 36:28,"Int")
        ;-- iImage
    NumPut(l_Indent,   LVItem,(A_PtrSize=8) ? 48:36,"Int")
        ;-- iIndent

    ;[===============]
    ;[  Add, Insert  ]
    ;[===============]
    if p_Mode in A,Add,I,Insert
        {
        ;-- Set/Update p_Item
        if p_Mode in A,Add
            p_Item:=MAXINT
         else
            if (p_Item<0)
                p_Item:=MAXINT

        ;-- LVM_INSERTITEM message
        ;   Returns the index of the new item if successful, or -1 otherwise.
        SendMessage
            ,% A_IsUnicode ? LVM_INSERTITEMW:LVM_INSERTITEMA
            ,0
            ,&LVITEM
            ,,ahk_id %hLV%

        ;-- Bounce if insert failed
        if ((p_Item:=ErrorLevel<<32>>32)=-1)
            Return p_Item

        ;-- Check (add a check mark to) the item?
        ;   The LVM_INSERTITEM message ignores the state image index (checkbox)
        ;   portion of the state member.  A request to set the check state must
        ;   be handled separately.
        if l_State & LVIS_CHECKED
            LVM_SetCheckState(hLV,p_Item,True)
        }

    ;[==========]
    ;[  Modify  ]
    ;[==========]
    if p_Mode in M,Modify
        {
        ;--------------
        ;-- All items?
        ;--------------
        ;-- Note: Only state options ("Selected", "Checked", etc.) can be
        ;   applied to all items.  All other options are ignored if p_Item=-1
        if (p_Item=-1)
            {
            ;-- Set state for all items
            if l_StateMask  ;-- At least one state option for all items
                {
                l_RC:=LVM_SetItemState(hLV,p_Item,l_State,l_StateMask)
                if not l_RC
                    outputdebug,
                       (ltrim join`s
                        Function: %A_ThisFunc% -
                        Error returned from LVM_SetItemState function.
                       )
                }

            ;-- We're done here
            Return l_RC
            }

        ;---------------
        ;-- Single item
        ;---------------
        if l_Mask   ;-- At least one option
            {
            ;-- LVM_SETITEM message (returns TRUE if successful)
            SendMessage
                ,% A_IsUnicode ? LVM_SETITEMW:LVM_SETITEMA
                ,0
                ,&LVITEM
                ,,ahk_id %hLV%

            l_RC:=ErrorLevel
            if not l_RC
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    Error returned from LVM_SETITEM message.
                   )
            }
        }

    ;[=============]
    ;[  All Modes  ]
    ;[=============]
    ;----------------
    ;-- Subitem text
    ;----------------
    if l_RC
        {
        ;-- Initialize
        l_ColumnCount:=LVM_GetColumnCount(hLV)

        ;-- Redefine/Populate LVITEM structure for the LVM_SETITEMTEXT message
        VarSetCapacity(LVITEM,sizeofLVITEM,0)
        NumPut(LVIF_TEXT,LVITEM,0,"UInt")           ;-- mask
        NumPut(p_Item,   LVITEM,4,"Int")            ;-- iItem

        ;-- Set text
        Loop 20
            {
            ;-- Are we done?
            if (p_Text%A_Index%=s_TextParamNotSet)
                Break

            ;-- Skip column 0
            if (l_Column+A_Index-1=0)
                Continue

            ;-- More text than number of columns?
            if (l_Column+A_Index-1>l_ColumnCount-1)
                Break

            ;-- Update LVITEM
            NumPut(l_Column+A_Index-1,LVITEM,8,"Int")
                ;-- iSubItem

            NumPut(&p_Text%A_Index%,  LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
                ;-- pszText

            ;-- LVM_SETITEMTEXT message
            ;   Returns TRUE if successful or FALSE otherwise.
            SendMessage
                ,% A_IsUnicode ? LVM_SETITEMTEXTW:LVM_SETITEMTEXTA
                ,p_Item
                ,&LVITEM
                ,,ahk_id %hLV%

            if not (l_RC:=ErrorLevel)
                {
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    Error returned from LVM_SETITEMTEXT message.
                   )

                Break
                }
            }
        }

    ;-- If requested, ensure item is visible
    if l_RC and l_EnsureVisible
        if not l_RC:=LVM_EnsureVisible(hLV,p_Item)
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                Error returned from LVM_EnsureVisible function.
               )

    ;[==========]
    ;[  Return  ]
    ;[==========]
    if p_Mode in A,Add,I,Insert
        Return p_Item
     else
        Return l_RC
    }


LVM_AddItem:  ;-- ##### Temporary label
return

;-- Returns the index of the new item if successful, or -1 otherwise.
LVM_AddItem(hLV
    ,p_Options
    ,p_Text1 ="#@!^`%$}|*&"
    ,p_Text2 ="#@!^`%$}|*&"
    ,p_Text3 ="#@!^`%$}|*&"
    ,p_Text4 ="#@!^`%$}|*&"
    ,p_Text5 ="#@!^`%$}|*&"
    ,p_Text6 ="#@!^`%$}|*&"
    ,p_Text7 ="#@!^`%$}|*&"
    ,p_Text8 ="#@!^`%$}|*&"
    ,p_Text9 ="#@!^`%$}|*&"
    ,p_Text10="#@!^`%$}|*&"
    ,p_Text11="#@!^`%$}|*&"
    ,p_Text12="#@!^`%$}|*&"
    ,p_Text13="#@!^`%$}|*&"
    ,p_Text14="#@!^`%$}|*&"
    ,p_Text15="#@!^`%$}|*&"
    ,p_Text16="#@!^`%$}|*&"
    ,p_Text17="#@!^`%$}|*&"
    ,p_Text18="#@!^`%$}|*&"
    ,p_Text19="#@!^`%$}|*&"
    ,p_Text20="#@!^`%$}|*&")
    {
;;;;;    outputdebug Function: %A_ThisFunc%
    Return
        ,LVM_AddInsModItem(hLV
            ,"Add"      ;-- Mode
            ,-1         ;-- Item. For this mode, initial value is ignored.
            ,p_Options
            ,p_Text1
            ,p_Text2
            ,p_Text3
            ,p_Text4
            ,p_Text5
            ,p_Text6
            ,p_Text7
            ,p_Text8
            ,p_Text9
            ,p_Text10
            ,p_Text11
            ,p_Text12
            ,p_Text13
            ,p_Text14
            ,p_Text15
            ,p_Text16
            ,p_Text17
            ,p_Text18
            ,p_Text19
            ,p_Text20)
    }

;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
/*
  Function: LVM_ApproximateViewRECT

  Description:

    Calculates the approximate width and height required to display a given
    number of items.

  Parameters:

    p_NumberOfItems - The number of items to be displayed in the control.  If
        set to -1 (the default), the total number of items in the control is
        used.

    ProposedW, ProposedH - The proposed width and height of the ListView control,
        in pixels.  If set to -1 (the default), the current width and height are
        used.

    r_Width, r_Height - Output variables. [Optional]

  Returns:

    An integer that holds the approximate width (in the LOWORD) and height (in
    the HIWORD) needed to display the items, in pixels.  To extract these values
    from the return value, use the following logic:

        (start code)
        AVR:=LVM_ApproximateViewRECT(hLV,...)
        Width:=AVR & 0xFFFF     ;-- LOWORD
        Height:=AVR >> 16       ;-- HIWORD
        (end)

    ##### Any value returned width and height within a SIZE structure
    instead?

    If the output variables are defined (r_Width and r_Height), the calculated
    values are returned in these variables.

  Remarks (msdn):

    Setting the size of the ListView control based on the dimensions provided by
    this message can optimize redraw and reduce flicker.

  Observations:

  * No joy using this message for any view other than Report.

  * The ProposedW and ProposedH parameters don't seem to have any effect.  I
    can't find a reason why.
*/
LVM_ApproximateViewRECT(hLV,p_NumberOfItems=-1,ProposedW=-1,ProposedH=-1,ByRef r_Width="",ByRef r_Height="")
    {
    Static LVM_APPROXIMATEVIEWRECT:=0x1040              ;-- LVM_FIRST + 64

    ;-- Calculate approximate view
    SendMessage
        ,LVM_APPROXIMATEVIEWRECT
        ,p_NumberOfItems
;;;;;        ,% (ProposedW=-1 or ProposedH=-1) ? -1:(ProposedH<<16)|ProposedW
;;;;;        ,(ProposedH<<16)|(ProposedW&0xFFFF)
;;;;;        ,(ProposedW&0xFFFF)|(ProposedH&0xFFFF)<<16
        ,ProposedW&0xFFFF|(ProposedH&0xFFFF)<<16
        ,,ahk_id %hLV%

    ;-- Extract values (UShort) and assign to output variables
    r_Width :=ErrorLevel&0xFFFF ;-- LOWORD
    r_Height:=ErrorLevel>>16    ;-- HIWORD
;;;;;    MsgBox r_Width=%r_Width%, r_Height=%r_Height%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_Arrange
;
; Description:
;
;   Arranges items in the Icon and Small Icon view.
;
; Parameters:
;
;   p_Option - One of the arrange constants. [Optional] See the function's
;       static variables for a list of possible values.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_Arrange(hLV,p_Option=0x0)
    {
    Static Dummy6282

          ;-- Arrange constants
          ,LVA_DEFAULT   :=0x0
          ,LVA_ALIGNLEFT :=0x1
                ;-- Not implemented.  Apply the LVS_ALIGNLEFT style instead.
          ,LVA_ALIGNTOP  :=0x2
                ;-- Not implemented.  Apply the LVS_ALIGNTOP style instead.
          ,LVA_SNAPTOGRID:=0x5

          ;-- Message
          ,LVM_ARRANGE   :=0x1016                       ;-- LVM_FIRST + 22

    SendMessage LVM_ARRANGE,p_Option,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_CancelEditLabel
;
; Description:
;
;   Cancels an item text editing operation.
;
; Remarks:
;
;   This message causes an LVN_ENDLABELEDIT notification to be sent.
;
;-------------------------------------------------------------------------------
LVM_CancelEditLabel(hLV)
    {
    Static LVM_CANCELEDITLABEL:=0x10B3                  ;-- LVM_FIRST + 179
    SendMessage LVM_CANCELEDITLABEL,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_CleanDL
;
; Description:
;
;   Cleans up a delimited list.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_DL - A delimited list.
;
;   p_Delimiter - Character(s) that will delimit the values in the list.
;       [Optional] The default is a comma (",") character.  Important: The
;       delimiter cannot be a space or include a space character.
;
; Returns:
;
;   A delimited list devoid of extraneous space and delimiter characters.
;
; Remarks:
;
; * For the purposes of this function, there is no such thing as a null value.
;   Therefore, leading, trailing, and two contiguous delimiters are considered
;   an anomaly and are removed.
;
;-------------------------------------------------------------------------------
LVM_CleanDL(p_DL,p_Delimiter=",")
    {
    ;-- AutoTrim
    p_DL=%p_DL%

    ;-- Remove all spaces
    StringReplace p_DL,p_DL,%A_Space%,,All

    ;-- Remove leading, trailing, and extraneous delimiter characters (if any)
    Loop
        if InStr(p_DL,p_Delimiter . p_Delimiter)
            StringReplace p_DL,p_DL,%p_Delimiter%%p_Delimiter%,%p_Delimiter%,All
         else
            if (SubStr(p_DL,1,StrLen(p_Delimiter))=p_Delimiter)
                StringTrimLeft p_DL,p_DL,% StrLen(p_Delimiter)
             else
                if (SubStr(p_DL,1-StrLen(p_Delimiter))=p_Delimiter)
                    StringTrimRight p_DL,p_DL,% StrLen(p_Delimiter)
                 else
                    Break

    Return p_DL
    }


;------------------------------
;
; Function: LVM_Convert2Hex
;
; Description:
;
;   Converts an integer to hexadecimal format.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Integer - An integer in any format.
;
;   p_MinDigits - The minimum number of hexadecimal digits the return value
;       should have.  Set to 0 (the default) or 1 to use the smallest number of
;       digits needed.  See the *Remarks* section for more information.
;
; Returns:
;
;   An integer in hexadecimal format.
;
; Remarks:
;
; * This function converts an integer to hexadecimal format without using the
;   AutoHotkey
;   <SetFormat at http://www.autohotkey.com/docs/commands/SetFormat.htm>
;   command.
;
; * Only integer values that can be stored in a 64-bit signed integer are
;   supported.  Numbers smaller than -9223372036854775807 (-0x7FFFFFFFFFFFFFFF)
;   or larger than 9223372036854775807 (0x7FFFFFFFFFFFFFFF) will return
;   inconsistent results.
;
; * The p_MinDigits parameter can be used to set the return value to a fixed
;   number of hexadecimal digits.  For example, if p_MinDigits is to 0 (the
;   default), an integer value of 255 will be returned with the minimum number
;   of hexadecimal digits needed to represent this value, i.e. "0xFF".  If
;   p_MinDigits is set to 6, the same integer value of 255 will be returned with
;   6 hexadecimal digits, i.e. "0x0000FF".
;
;-------------------------------------------------------------------------------
LVM_Convert2Hex(p_Integer,p_MinDigits=0)
    {
    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Negative?
    if (p_Integer<0)
        {
        l_NegativeChar:="-"
        p_Integer:=-p_Integer
        }

    ;-- Determine the width (in characters) of the output buffer
    l_Size:=(p_Integer=0) ? 1:Floor(Ln(p_Integer)/Ln(16))+1
    if (p_MinDigits>l_Size)
        l_Size:=p_MinDigits+0

    ;-- Build Format string
    l_Format:="`%0" . l_Size . "I64X"

    ;-- Create and populate l_Argument
    VarSetCapacity(l_Argument,8)
    NumPut(p_Integer,l_Argument,0,"Int64")

    ;-- Convert and format
    VarSetCapacity(l_Buffer,A_IsUnicode ? l_Size*2:l_Size,0)
    DllCall(A_IsUnicode ? "msvcrt\_vsnwprintf":"msvcrt\_vsnprintf"
        ,"Str",l_Buffer             ;-- Storage location for output
        ,"UInt",l_Size              ;-- Maximum number of characters to write
        ,"Str",l_Format             ;-- Format specification
        ,PtrType,&l_Argument)       ;-- Argument

    ;-- Assemble and return the final value
    Return l_NegativeChar . "0x" . l_Buffer
    }


;------------------------------
;
; Function: LVM_CreateDragImage
;
; Description:
;
;   Creates a drag image list for the specified item.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   X, Y - Output variables. [Optional]
;
; Returns:
;
;   The handle to the drag image list if successful, or FALSE otherwise.
;
;   If defined, the output variables are set to the initial location of the
;   upper-left corner of the image, in view coordinates.  If the request is not
;   successful, all output variables are set to 0xFFFFFFFF.
;
; Remarks:
;
;   Use the AutoHotkey
;   *<IL_Destroy at http://www.autohotkey.com/docs/commands/ListView.htm#IL_Destroy>*
;   function to delete the image list when it is no longer needed.
;
;-------------------------------------------------------------------------------
LVM_CreateDragImage(hLV,p_Item,ByRef X="",ByRef Y="")
    {
    Static LVM_CREATEDRAGIMAGE:=0x1021                  ;-- LVM_FIRST + 33

    ;-- Create drag image
    VarSetCapacity(POINT,8,0)
    SendMessage LVM_CREATEDRAGIMAGE,p_Item,&POINT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        X:=NumGet(POINT,0,"Int")
        Y:=NumGet(POINT,4,"Int")
        }
     else
        X:=Y:=0xFFFFFFFF

    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_CreateSolidBitmap
;
; Description:
;
;   Create a solid color bitmap.
;
; Parameters:
;
;   hWnd - Handle to the window where the bitmap will be displayed.
;
;   p_Color - Color to paint the bitmap.
;
;   p_Width, p_Height - Width and height of the bitmap in pixels.
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Returns:
;
;   The handle to the bitmap object.
;
; Remarks:
;
;   The returned bitmap object remains in memory until deleted.  Use the
;   the "DeleteObject" API function to delete the object.
;
;-------------------------------------------------------------------------------
LVM_CreateSolidBitmap(hWnd,p_Color,p_Width,p_Height,p_Convert2BGR=True)
    {
    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Convert to BRG
    if p_Convert2BGR
        p_Color:=((p_Color&0xFF)<<16)+(p_Color&0xFF00)+((p_Color>>16)&0xFF)

    ;-- Get the device context for the specified window
    hDC:=DllCall("GetDC"
        ,PtrType,hWnd                                   ;-- hWnd
        ,PtrType)                                       ;-- Return type

    ;-- Create a temporary compatible device context to work with
    hMemDC:=DllCall("CreateCompatibleDC"
        ,PtrType,hDC                                    ;-- hdc
        ,PtrType)                                       ;-- Return type

    ;-- Create a compatible bitmap with the specified dimensions
    hBitmap:=DllCall("CreateCompatibleBitmap"
        ,PtrType,hDC                                    ;-- hdc
        ,"Int",p_Width                                  ;-- nWidth
        ,"Int",p_Height                                 ;-- nHeight
        ,PtrType)                                       ;-- Return type

    ;-- Select the bitmap into the temporary device context
    ;   Note: When a memory device context is created, it initially has a 1-by-1
    ;   monochrome bitmap selected into it.  This step is necessary to create a
    ;   color bitmap.
    DllCall("SelectObject"
        ,PtrType,hMemDC                                 ;-- hdc
        ,PtrType,hBitmap                                ;-- hgdiobj
        ,PtrType)                                       ;-- Return type

    ;-- Create a brush using the specified color
    hBrush:=DllCall("CreateSolidBrush"
        ,"UInt",p_Color                                 ;-- crColor
        ,PtrType)                                       ;-- Return type

    ;-- Fill the bitmap with the specified color using the specified dimensions
    VarSetCapacity(RECT,16,0)
    NumPut(p_Width, RECT,8,"Int")                       ;-- right
    Numput(p_Height,RECT,12,"Int")                      ;-- bottom
    DllCall("FillRect"
        ,PtrType,hMemDC                                 ;-- hDC
        ,PtrType,&RECT                                  ;-- *lprc
        ,PtrType,hBrush)                                ;-- hbr

    ;-- Delete the brush
    DllCall("DeleteObject",PtrType,hBrush)

    ;-- Delete the temporary device context
    DllCall("DeleteDC",PtrType,hMemDC)

    ;-- Release the original device context
    DllCall("ReleaseDC"
        ,PtrType,hWnd                                   ;-- hWnd
        ,PtrType,hDC)                                   ;-- hDC

    ;-- Return the handle to bitmap
    Return hBitmap
    }


;-----------------------------
;
; Function: LVM_DeleteAllItems
;
; Description:
;
;   Removes all items from a ListView control.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_DeleteAllItems(hLV)
    {
    Static LVM_DELETEALLITEMS:=0x1009                   ;-- LVM_FIRST + 9
    SendMessage LVM_DELETEALLITEMS,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_DeleteColumn
;
; Description:
;
;   Removes a column from a ListView control.
;
; Parameters:
;
;   p_Column - The zero-based index of the column to delete.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_DeleteColumn(hLV,p_Column)
    {
    Static LVM_DELETECOLUMN:=0x101C                     ;-- LVM_FIRST + 28
    SendMessage LVM_DELETECOLUMN,p_Column,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_DeleteItem
;
; Description:
;
;   Removes an item from a ListView control.
;
; Parameters:
;
;   p_Item - The zero-based index of the item to delete.  Set to -1 to delete
;       all items.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Calls To Other Functions:
;
; * <LVM_DeleteAllItems>
;
;-------------------------------------------------------------------------------
LVM_DeleteItem(hLV,p_Item)
    {
    Static LVM_DELETEITEM:=0x1008                       ;-- LVM_FIRST + 8
    if (p_Item=-1)
        Return LVM_DeleteAllItems(hLV)

    SendMessage LVM_DELETEITEM,p_Item,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_Disable
;
; Description:
;
;   Disables ("greys out") a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * For AutoHotkey GUIs, use the *<GUIControl at http://www.autohotkey.com/docs/commands/GuiControl.htm>*
;   command for improved efficiency.  Ex: GUIControl 24:Disable,MyListView
;
;-------------------------------------------------------------------------------
LVM_Disable(hLV)
    {
    Control Disable,,,ahk_id %hLV%
    Return ErrorLevel ? False:True
    }


;------------------------------
;
; Function: LVM_DisableAllScrollBars
;
; Description:
;
;   Disables the horizontal and vertical scroll bars.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_EnableScrollBar>
;
; Remarks:
;
;   See <LVM_EnableScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_DisableAllScrollBars(hLV)
    {
    Static SB_BOTH:=3,ESB_DISABLE_BOTH:=0x3
    Return LVM_EnableScrollBar(hLV,SB_BOTH,ESB_DISABLE_BOTH)
    }


;------------------------------
;
; Function: LVM_DisableHScrollBar
;
; Description:
;
;   Disables the horizontal scroll bar.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_EnableScrollBar>
;
; Remarks:
;
;   See <LVM_EnableScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_DisableHScrollBar(hLV)
    {
    Static SB_HORZ:=0,ESB_DISABLE_BOTH:=0x3
    Return LVM_EnableScrollBar(hLV,SB_HORZ,ESB_DISABLE_BOTH)
    }


;------------------------------
;
; Function: LVM_DisableVScrollBar
;
; Description:
;
;   Disables the vertical scroll bar.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_EnableScrollBar>
;
; Remarks:
;
;   See <LVM_EnableScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_DisableVScrollBar(hLV)
    {
    Static SB_VERT:=1,ESB_DISABLE_BOTH:=0x3
    Return LVM_EnableScrollBar(hLV,SB_VERT,ESB_DISABLE_BOTH)
    }


;-----------------------------
;
; Function: LVM_EditLabel
;
; Description:
;
;   Begins in-place editing of the specified item's text.
;
; Parameters:
;
;   p_Item - The zero-based index of item to edit.  To cancel editing, set to
;       -1.
;
; Returns:
;
;   The handle to the edit control that is used to edit the item text if
;   successful, or FALSE otherwise.
;
; Remarks:
;
; * Before sending this message, the ListView control must have input focus.
;   Focus can be set using *<GUIControl at http://www.autohotkey.com/docs/commands/GuiControl.htm>*
;   (Ex: GUIControl 73:Focus,MyListView), *<ControlFocus at http://www.autohotkey.com/docs/commands/ControlFocus.htm>*
;   (Ex: ControlFocus,,ahk_ID %hLV%), or by using <LVM_SetFocus> which uses
;   the *ControlFocus* command.
;
; * When the user completes or cancels editing, the edit control is destroyed
;   and the handle is no longer valid.
;
; Observations:
;
;   Under most circumstances, this message automatically unselects all other
;   items and then selects, sets focus, and makes visible the specified item
;   before showing the edit field.
;
;-------------------------------------------------------------------------------
LVM_EditLabel(hLV,p_Item)
    {
    Static LVM_EDITLABELA:=0x1017                       ;-- LVM_FIRST + 23
          ,LVM_EDITLABELW:=0x1076                       ;-- LVM_FIRST + 118

    SendMessage
        ,% A_IsUnicode ? LVM_EDITLABELW:LVM_EDITLABELA
        ,p_Item
        ,0
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_Enable
;
; Description:
;
;   Enables a ListView control if it was previously disabled.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * For AutoHotkey GUIs, use the *<GUIControl at http://www.autohotkey.com/docs/commands/GuiControl.htm>*
;   command for improved efficiency.  Ex: GUIControl 12:Enable,MyListView
;
;-------------------------------------------------------------------------------
LVM_Enable(hLV)
    {
    Control Enable,,,ahk_id %hLV%
    Return ErrorLevel ? False:True
    }


;------------------------------
;
; Function: LVM_EnableAllScrollBars
;
; Description:
;
;   Enables the horizontal and vertical scroll bars.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_EnableScrollBar>
;
; Remarks:
;
;   See <LVM_EnableScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_EnableAllScrollBars(hLV)
    {
    Static SB_BOTH:=3,ESB_ENABLE_BOTH:=0x0
    Return LVM_EnableScrollBar(hLV,SB_BOTH,ESB_ENABLE_BOTH)
    }


;------------------------------
;
; Function: LVM_EnableHScrollBar
;
; Description:
;
;   Enables the horizontal scroll bar.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_EnableScrollBar>
;
; Remarks:
;
;   See <LVM_EnableScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_EnableHScrollBar(hLV)
    {
    Static SB_HORZ:=0,ESB_ENABLE_BOTH:=0x0
    Return LVM_EnableScrollBar(hLV,SB_HORZ,ESB_ENABLE_BOTH)
    }


;------------------------------
;
; Function: LVM_EnableVScrollBar
;
; Description:
;
;   Enables the vertical scroll bar.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_EnableScrollBar>
;
; Remarks:
;
;   See <LVM_EnableScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_EnableVScrollBar(hLV)
    {
    Static SB_VERT:=1,ESB_ENABLE_BOTH:=0x0
    Return LVM_EnableScrollBar(hLV,SB_VERT,ESB_ENABLE_BOTH)
    }


;------------------------------
;
; Function: LVM_EnableScrollBar
;
; Description:
;
;   Enables or disables one or both scroll bar arrows.
;
; Parameters:
;
;   wSBflags - Specifies the scroll bar type.  See the function's static
;       variables for a list of possible values.
;
;   wArrows - Specifies whether the scroll bar arrows are enabled or disabled
;       and indicates which arrows are enabled or disabled.  See the function's
;       static variables for a list of possible values.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * The function will return FALSE (not successful) if the scroll bar(s) are
;   already in the requested state (enabled/disabled).  To determine if a scroll
;   bar is already enabled, use <LVM_IsHScrollBarEnabled> and/or
;   <LVM_IsVScrollBarEnabled>.
;
;-------------------------------------------------------------------------------
LVM_EnableScrollBar(hLV,wSBflags,wArrows)
    {
    Static Dummy5401

          ;-- Scrollbar type
          ,SB_HORZ:=0
                ;-- Enables or disables the arrows on the horizontal scroll bar
                ;   associated with the specified window.

          ,SB_VERT:=1
                ;-- Enables or disables the arrows on the vertical scroll bar
                ;   associated with the specified window.

          ,SB_CTL:=2
                ;-- Indicates that the scroll bar is a scroll bar control.  The
                ;   hWnd  must be the handle to the scroll bar control.

          ,SB_BOTH:=3
                ;-- Enables or disables the arrows on the horizontal and
                ;   vertical scroll bars associated with the specified window.

          ;-- Scrollbar arrows
          ,ESB_ENABLE_BOTH:=0x0
                ;-- Enables both arrows on a scroll bar.

          ,ESB_DISABLE_LEFT:=0x1
                ;-- Disables the left arrow on a horizontal scroll bar.

          ,ESB_DISABLE_BOTH:=0x3
                ;-- Disables both arrows on a scroll bar.

          ,ESB_DISABLE_DOWN:=0x2
                ;-- Disables the down arrow on a vertical scroll bar.

          ,ESB_DISABLE_UP:=0x1
                ;-- Disables the up arrow on a vertical scroll bar.

          ,ESB_DISABLE_LTUP:=0x1  ;-- Same as ESB_DISABLE_LEFT
                ;-- Disables the left arrow on a horizontal scroll bar or the up
                ;   arrow of a vertical scroll bar.

          ,ESB_DISABLE_RIGHT:=0x2
                ;-- Disables the right arrow on a horizontal scroll bar.

          ,ESB_DISABLE_RTDN:=0x2  ;-- Same as ESB_DISABLE_RIGHT
                ;-- Disables the right arrow on a horizontal scroll bar or the
                ;   down arrow of a vertical scroll bar.

    RC:=DllCall("EnableScrollBar"
        ,(A_PtrSize=8) ? "Ptr":"UInt",hLV               ;-- hWnd
        ,"UInt",wSBflags                                ;-- wSBflags
        ,"UInt",wArrows)                                ;-- wArrows

    Return RC ? True:False
    }


;-----------------------------
;
; Function: LVM_EnsureSubItemVisible
;
; Description:
;
;   Ensures that a ListVIew subitem (a specific column of an item) is visible,
;   scrolling the control if necessary.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Column - Zero-based column index.
;
;   [Future]
;   p_PartialOK - If TRUE, no scrolling occurs if the subitem is at least
;       partially visible.  If FALSE (the default), scrolling occurs if the
;       subitem is only partially visible.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Calls To Other Functions:
;
; * <LVM_GetColumnOrder>
; * <LVM_IsVScrollBarVisible>
; * <LVM_Scroll>
;
; Remarks:
;
; * This function fails (returns FALSE) if the window style includes
;   LVS_NOSCROLL.
;
; * This function can be used to ensure that the ListView control is scrolled
;   all the way to the left but keep in mind that the first column displayed is
;   not necessarily column 0.  It might be more practical to use <LVM_Scroll>
;   instead.
;
; * To improve performance, some calls to library functions were replaced with
;   direct *<SendMessage at http://www.autohotkey.com/docs/commands/PostMessage.htm>*
;   commands.
;
;-------------------------------------------------------------------------------
LVM_EnsureSubItemVisible(hLV,p_Item,p_Column=0)
    {
    Static Dummy7134

          ;-- RECT flags
          ,LVIR_BOUNDS       :=0x0
          ,LVIR_ICON         :=0x1
          ,LVIR_LABEL        :=0x2

          ;-- Messages
          ,LVM_ENSUREVISIBLE :=0x1013                   ;-- LVM_FIRST + 19
          ,LVM_GETSUBITEMRECT:=0x1038                   ;-- LVM_FIRST + 56)

    ;-- Define/Initialize RECT structure
    VarSetCapacity(RECT,16,0)

    ;-- Get the width of the ListView control
    ControlGetPos,,,l_LVWidth,,,ahk_id %hLV%

    ;-- Ensure that the item is visible
    SendMessage LVM_ENSUREVISIBLE,p_Item,False,,ahk_id %hLV%

    ;-- Get the rectangle of the subitem
    NumPut(LVIR_BOUNDS,RECT,0,"Int")                    ;-- left (flag)
    NumPut(p_Column,   RECT,4,"Int")                    ;-- top  (subitem index)
    SendMessage LVM_GETSUBITEMRECT,p_Item,&RECT,,ahk_id %hLV%

    ;-- Extract select RECT values
    l_Left :=NumGet(RECT,0,"Int")
    l_Right:=NumGet(RECT,8,"Int")

;;;;;    outputdebug Original:           l_LVWidth=%l_LVWidth%, l_Left=%l_Left%, l_Right=%l_Right%

    ;-- If the subitem (aka column) index is zero (0), the LVM_GETSUBITEMRECT
    ;   message returns invalid values for the Left and Right positions of the
    ;   rectangle.  If this is the case, derive the Left and Right values from
    ;   the columns that are displayed before and/or after column 0.
    if (p_Column=0)
        {
        l_Before     :=True
        l_ColumnOrder:=LVM_GetColumnOrder(hLV)
        Loop Parse,l_ColumnOrder,`,
            {
            ;-- Column 0?
            if (A_LoopField=0)
                {
                l_Before:=False
                Continue
                }

            ;-- Collect the RECT for this subitem
            NumPut(LVIR_BOUNDS,RECT,0,"Int")            ;-- left (flag)
            NumPut(A_LoopField,RECT,4,"Int")            ;-- top  (subitem index)
            SendMessage LVM_GETSUBITEMRECT,p_Item,&RECT,,ahk_id %hLV%

            ;-- Extract select RECT values
            t_Left :=NumGet(RECT,0,"Int")               ;-- left
            t_Right:=NumGet(RECT,8,"Int")               ;-- right

            ;-- Before column 0
            if l_Before
                {
                l_Left:=t_Right
                Continue
                }

            ;-- After column 0
            l_Right:=t_Left
            Break
            }
        }

;;;;;    outputdebug After col 0 adjust: l_LVWidth=%l_LVWidth%, l_Left=%l_Left%, l_Right=%l_Right%

    ;-- Adjust the width to compensate for the control borders (2 pixels) and
    ;   a column border (2 pixels).
    l_LVWidth-=4

    ;-- If needed, adjust the width to compensate for the vertical scroll bar
    if LVM_IsVScrollBarVisible(hLV)
        {
        SysGet CXVSCROLL,2
            ;-- Width of a vertical scroll bar, in pixels

        l_LVWidth-=CXVSCROLL
        }

    ;-- Already visible?
    if (l_Left>=0 and l_Right<=l_LVWidth)
        Return True

    ;-- Horizontal scroll if needed
    if (l_Left<0 or l_Left>=l_LVWidth or (l_Right-l_Left)>l_LVWidth)
        LVM_Scroll(hLV,l_Left)
     else
        LVM_Scroll(hLV,l_Right-l_LVWidth)

    Return True
    }


;-----------------------------
;
; Function: LVM_EnsureVisible
;
; Description:
;
;   Ensures that a ListView item is either entirely or partially visible,
;   scrolling the control if necessary.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_PartialOK - If TRUE, no scrolling occurs if the item is at least partially
;       visible.  If FALSE (the default), scrolling occurs if the item is only
;       partially visible.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Remarks:
;
;   The message fails if the window style includes LVS_NOSCROLL.
;
; Observation:
;
;   [Tested on Windows XP SP3 and Windows 7 SP1]
;   Setting p_PartialOK to TRUE doesn't work.  A partially showing item will
;   scroll anyway.
;
;-------------------------------------------------------------------------------
LVM_EnsureVisible(hLV,p_Item,p_PartialOK=False)
    {
    Static LVM_ENSUREVISIBLE:=0x1013                    ;-- LVM_FIRST + 19
    SendMessage LVM_ENSUREVISIBLE,p_Item,p_PartialOK,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_FindItem
;
; Description:
;
;   Searches for a ListView item with the specified characteristics.
;
; Parameters:
;
;   p_StartItem - The index of the item to begin the search with or -1 to start
;       from the beginning.  The specified item is itself excluded from the
;       search.
;
;   p_FindWhat - Search text.  See the *Remarks* section for more information.
;
;   p_Flags - Flag or combination of flags to determine what is searched.
;       [Optional]  The default is LVFI_PARTIAL (0x8).  This flag implies
;       use of LVFI_STRING flag.
;
; Returns:
;
;   The index of the item if successful, or -1 otherwise.
;
; Remarks:
;
; * The search is not case sensitive.
;
; * Assuming that the LVFI_STRING flag is included or implied, this message only
;   searches the text of the first column of each item and only an exact match
;   or partial match (from the beginning of the text) search is available.
;   However, this message is significantly more efficient than <LVM_FindText>
;   function and should be used whenever appropriate.
;
; Observations:
;
; * If p_FindWhat is null, the LVM_FINDITEM message will return the very next
;   item (p_StartItem + 1).  Exceptions: If p_StartItem is equal to the last
;   item, -1 is returned unless the LVFI_WRAP flag is included in which case,
;   the first item (0) is returned.
;
;-------------------------------------------------------------------------------
/*
#####
Additional thoughts:

Should there be a p_EndItem parameter?  If used, the search would be
programmatically limited to the specified range.  The p_EndItem parameter could
also allow for reverse searching.  However, the LVFI_WRAP flag probably should
be removed (i.e. programmatically disallowed) if p_StartItem>p_EndItem since the
the flag would cause major havoc when doing a reverse search.

Not much love for the idea.  Low use/value feature.
*/
LVM_FindItem(hLV,p_FindWhat,p_StartItem=-1,p_Flags=0x8)
    {
    Static Dummy5832

          ;-- FindItem flags
          ,LVFI_PARAM:=0x1
                ;-- Searches for a match between this structure's lParam member
                ;   and the lParam member of an item's LVITEM structure.  Hint:
                ;   Do not use this flag for this function.

          ,LVFI_STRING:=0x2
                ;-- Searches based on the item text.  Unless additional flags
                ;   are specified, the item text of the matching item must
                ;   exactly match the string contained in the p_FindWhat
                ;   parameter.  However, the search is case-insensitive.

          ,LVFI_SUBSTRING:=0x4
                ;-- Windows Vista+.  Equivalent to LVFI_PARTIAL.

          ,LVFI_PARTIAL:=0x8
                ;-- Checks to see if the item text begins with the string
                ;   contained in the p_FindWhat parameter.  This flag implies
                ;   use of LVFI_STRING.

          ,LVFI_WRAP:=0x20
                ;-- Continues the search at the beginning if no match is found.

          ,LVFI_NEARESTXY:=0x40
                ;-- Finds the item nearest to a specified position.  Do not
                ;   use this flag for this function.  For a  function that uses
                ;   this flag, see <LVM_FindNearestItem>.

          ;-- Messages
          ,LVM_FINDITEMA:=0x100D                        ;-- LVM_FIRST + 13
          ,LVM_FINDITEMW:=0x1053                        ;-- LVM_FIRST + 83

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Define/Populate LVFINDINFO structure
    VarSetCapacity(LVFINDINFO,(A_PtrSize=8) ? 40:24,0)
    NumPut(p_Flags,    LVFINDINFO,0,"UInt")             ;-- flags
    NumPut(&p_FindWhat,LVFINDINFO,(A_PtrSize=8) ? 8:4,PtrType)
        ;-- psz

    ;-- Find it
    SendMessage
        ,% A_IsUnicode ? LVM_FINDITEMW:LVM_FINDITEMA
        ,p_StartItem
        ,&LVFINDINFO
        ,,ahk_id %hLV%

    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;------------------------------
;
; Function: LVM_FindNearestItem
;
; Description:
;
;   Finds a ListView item nearest to the position specified.  See the *Remarks*
;   section for restrictions.
;
; Parameters:
;
;   X, Y - The X/Y coordinates of the search position.
;
;   p_Direction - Virtual key code that specifies the direction to search.  See
;       the function's static variables for a list of valid key codes.
;
; Returns:
;
;   The index of the item if successful, or -1 otherwise.
;
; Remarks:
;
; * The LVFI_NEARESTXY flag is supported only by Icon and Small Icon viewing
;   modes.
;
; Observations:
;
; * Officially, only the Icon and Small Icon modes are supported.  However, some
;   valid values are returned while in the Tile view.  Be sure to test 
;   thoroughly before using.
;
;-------------------------------------------------------------------------------
LVM_FindNearestItem(hLV,X,Y,p_Direction)
    {
    Static Dummy0610

          ;-- FindItem flags
          ,LVFI_NEARESTXY:=0x40

          ;-- Virtual key direction codes
          ,VK_PRIOR:=0x21
          ,VK_NEXT :=0x22
          ,VK_END  :=0x23
          ,VK_HOME :=0x24
          ,VK_LEFT :=0x25
          ,VK_UP   :=0x26
          ,VK_RIGHT:=0x27
          ,VK_DOWN :=0x28

          ;-- Messages
          ,LVM_FINDITEMA:=0x100D                        ;-- LVM_FIRST + 13
          ,LVM_FINDITEMW:=0x1053                        ;-- LVM_FIRST + 83

    ;-- Define/Populate LVFINDINFO structure
    VarSetCapacity(LVFINDINFO,(A_PtrSize=8) ? 40:24,0)
    NumPut(LVFI_NEARESTXY,LVFINDINFO,0,"UInt")          ;-- flags
    NumPut(X,             LVFINDINFO,(A_PtrSize=8) ? 24:12,"Int")
        ;-- X of POINT

    NumPut(Y,             LVFINDINFO,(A_PtrSize=8) ? 28:16,"Int")
        ;-- Y of POINT

    NumPut(p_Direction,   LVFINDINFO,(A_PtrSize=8) ? 32:20,"UInt")
        ;-- vkDirection

    ;-- Find nearest
    SendMessage
        ,% A_IsUnicode ? LVM_FINDITEMW:LVM_FINDITEMA
        ,-1
        ,&LVFINDINFO
        ,,ahk_id %hLV%

    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-----------------------------
;
; Function: LVM_FindText
;
; Description:
;
;   Find text within a ListView control.
;
; Parameters:
;
;   p_FindWhat - Search text.
;
;   p_Min, p_Max - Search range within the ListView control.  p_Min determines
;       the minimum or start of the search range.  Set to 0 (the default) to
;       start from the beginning of the control.  p_Max determines the maximum
;       or end of the search range.  Set to -1 (the default) to search to the
;       end of the control.  In addition to the defaults, values for these
;       parameters can be set in three different formats: 1) Item index (the
;       default), 2) "Item,Column" - a string that contains the item index and
;       the column index delimited by a comma "," character (Ex: "23,5"), and 3)
;       ICPos, i.e. "Item and Column position" - used if the "ICPos" flag is
;       set.  See the p_Flags parameter for additional information.  Format
;       restrictions: The "Item and Column position" format (3) can only be used
;       if the "ICPos" flag is included in the p_Flags parameter.  Conversely,
;       the Item index format (1) (the default) can only be used if the "ICPos"
;       flag is NOT specified.  The "Item,Column" format (2) can be used at any
;       time.
;
;   p_Flags - Valid flags are as follows:

/*
        (Start code)
        Flag        Description
        ----        -----------
        MatchCase   Search is case sensitive.  This flag is ignored if the
                    "RegEx" flag is also included.

                    [Advanced feature]
        ICPos       Designates that the p_Min, p_Max, and return values contain
                    an "Item and Column position" rather than an item index (the
                    default).  The "Item and Column position" is calculated as
                    follows:

                        ICPos:=(Item*ColumnCount)+Column

                    This flag allows the search to begin/continue in a column
                    other than the first for an item and/or end in a column
                    other than the last for an item.  If continuing a "ICPos"
                    search, simply set the p_Min to the return value of the last
                    request plus 1.

                    [(Far into the) Future]
        ColumnVis   ##### Other possible flag names: ColVisible, ColumVis,
                    ColumnVisible.  If specified, only visible columns are
                    searched.  ##### I'm not entirely sure what this means.
                    Visible within the page view and/or have a column width that
                    is not zero? Still thinking...  May need another flag to
                    exclude width=0 column, i.e. "Hidden" columns.

        RegEx       Regular expression search.

                    [Future]
        VisibleOnly ##### Other possible flag name(s): ItemVis, and ItemVisible
                    If specified, only visible items are searched.  Note: #####
                    something about not superseding the restrictions of the
                    other parameter or flags.

        (end)
*/
;
;   p_ExcludeColumns - A comma delimited list of column indexes to exclude from
;       the search. [Optional] The default is blank (no columns excluded).  To
;       exclude all columns except for a select few, begin the list with -1 and
;       continue with columns to be included.  For example, "-1,0,9" will
;       exclude all columns except for 0 and 9.
;
;   r_Item - A variable that contains the found item index or -1 if not found.
;       [Optional]
;
;   r_Column - A variable that contains the found column index or -1 if not
;       found. [Optional]
;
;   r_RegExOutput - Variable that contains the part of the text that matched the
;       RegEx pattern. [Optional]
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
; * <LVM_GetItemCount>
;
; Returns:
;
;   Index of the item if successful, or -1 otherwise.  If the "ICPos" flag is
;   specified, the matching item and column index position is returned instead
;   of the item index.  This value is a calculated combination of the item and
;   column indexes.  To extract the item and column indexes from this value, use
;   the following example:
;
;       (start code)
;       FoundICPos:=LVM_FindText(hLV,"Bob",0,-1,"ICPos")
;           ;-- For this example, assume something was found
;
;       ColumnCount:=LVM_GetColumnCount(hLV)
;       FoundItem  :=Floor(FoundICPos/ColumnCount)
;       FoundColumn:=Mod(FoundICPos,ColumnCount)
;       (end)
;
;   The matching item and column indexes are also stored in the variables
;   attached to the r_Item and r_Column parameters.
;
; Search Range values:
;
;   In addition to the defaults, values for the p_Min and p_Max parameters can
;   be set in three different formats:
;
;   1)  Item index format (the default).
;   2) "Item,Column" format.  A string that contains the item index and
;       the column index delimited by a comma "," character (Ex: "23,5")
;   3)  ICPos (i.e. "Item and Column position") format.  This format is used if
;       the "ICPos" flag is specified.  See the p_Flags parameter for additional
;       information.
;
;   Format restrictions: The ICPos format (3) can only be used if the "ICPos"
;   flag is specified.  Conversely, the Item index format (1) (the default) can
;   only be used if the "ICPos" flag is NOT specified.  The "Item,Column" format
;   (2) can be used at any time.
;
; Remarks:
;
; * The LVM_FINDITEM message is significantly faster than this function.  It
;   should be used whenever possible.  See the <LVM_FindItem> documentation for
;   more information.  Hint: Most search tasks cannot be performed with the
;   LVM_FINDITEM message.
;
; * When searching through a large number of items and/or columns, performance
;   can be improved by setting *Critical* On (not recommended) or by setting
;   *SetBatchLines* to a high value before calling this function.  For example:
;
;       (start code)
;       SetBatchLines -1
;       FoundPos:=LVM_FindText(hMyListView,...)
;       SetBatchLines 10ms  ;-- This is the system default
;       (end)
;
; * To emulate the exact match and partial match feature of the LVM_FINDITEM
;   message, use the "RegEx" flag with the appropriate anchor characters in the
;   search pattern.  For example, to perform an exact match, use the "^abc$"
;   pattern to find an text field with the exact string of "abc".  To perform a
;   partial match search (from the beginning of the text), just use the anchor
;   that ties the pattern to the beginning of the string.  Ex: "^abc".  See
;   the Regular Expressions (RegEx) Reference Guide for more information.
;
;-------------------------------------------------------------------------------
LVM_FindText(hLV,p_FindWhat,p_Min=0,p_Max=-1,p_Flags="",p_ExcludeColumns="",ByRef r_Item="",ByRef r_Column="",ByRef r_RegExOut="")
    {
;;;;;    outputdebug p_FindWhat=%p_FindWhat%, p_Min=%p_Min%, p_Max=%p_Max%, p_Flags=%p_Flags%, p_ExcludeColumns=%p_ExcludeColumns%, r_Item=%r_Item%, r_Column=%r_Column%, r_RegExOut=%r_RegExOut%

    Static Dummy5821
          ,FirstCall:=True
          ,MaxTCHARs:=32768
          ,PtrType
          ,sizeofLVITEM

          ;-- LVITEM flags
          ,LVIF_TEXT:=0x1

          ;-- Messages
          ,LVM_GETITEMTEXTA:=0x102D                     ;-- LVM_FIRST + 45
          ,LVM_GETITEMTEXTW:=0x1073                     ;-- LVM_FIRST + 115

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Output variables
    l_FoundPos:=0
    r_Item    :=-1
    r_Column  :=-1
    r_RegExOut:=""

    ;-- Anything to search? (part 1)
    if (StrLen(p_FindWhat)=0)
        Return -1

    if not l_ItemCount:=LVM_GetItemCount(hLV)
        Return -1

    if not l_ColumnCount:=LVM_GetColumnCount(hLV)
        Return -1

    ;-- Define/Populate LVITEM structure
    VarSetCapacity(l_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_TEXT,LVITEM,0,"UInt")                   ;-- mask
    NumPut(&l_Text,  LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
        ;-- pszText
    NumPut(MaxTCHARs,LVITEM,(A_PtrSize=8) ? 32:24,"Int")
        ;-- cchTextMax.  Note: This contains the number of TCHARs in the buffer
        ;   pointed to by pszText.

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;-----------
    ;-- p_Flags
    ;-----------
    l_RegExSearch  :=InStr(p_Flags,"RegEx") ? True:False
    l_MatchCaseFlag:=InStr(p_Flags,"MatchCase") ? True:False
        ;-- Local variables used to speed things up a tiny bit

    ;--------------
    ;-- p_FindWhat
    ;--------------
    if l_RegExSearch
        p_FindWhat:=RegExReplace(p_FindWhat,"^P\)?","",1)   ;-- Remove P or P)

    ;---------
    ;-- p_Min
    ;---------
    if l_CPos:=Instr(p_Min,",")  ;-- "Item,Column" format
        {
        ;-- Extract item and column values
        l_MinItem  :=SubStr(p_Min,1,l_CPos-1)
        l_MinColumn:=SubStr(p_Min,l_CPos+1)

        ;-- Convert to ICPos format
        p_Min:=(l_MinItem*l_ColumnCount)+l_MinColumn
        }
     else
        {
        if (p_Min<0)
            p_Min:=0

        ;-- If needed, convert to ICPos format
;;;;;        if p_Flags not Contains ICPos
        if not InStr(p_Flags,"ICPos")
            p_Min:=p_Min*l_ColumnCount
        }

    ;---------
    ;-- p_Max
    ;---------
    if l_CPos:=Instr(p_Max,",")  ;-- "Item,Column" format
        {
        ;-- Extract item and column values
        l_MaxItem  :=SubStr(p_Max,1,l_CPos-1)
        l_MaxColumn:=SubStr(p_Max,l_CPos+1)

        ;-- Convert to ICPos format
        p_Max:=(l_MaxItem*l_ColumnCount)+l_MaxColumn
        }
     else
        {
        if InStr(p_Flags,"ICPos")  ;-- Already in ICPos format
            {
            if (p_Max<0 or p_Max>(((l_ItemCount-1)*l_ColumnCount)+l_ColumnCount-1))
                p_Max:=((l_ItemCount-1)*l_ColumnCount)+l_ColumnCount-1
            }
         else
            {
            if (p_Max<0 or p_Max>(l_ItemCount-1))
                p_Max:=l_ItemCount-1

            ;-- Convert to ICPos format
            p_Max:=(p_Max*l_ColumnCount)+l_ColumnCount-1
            }
        }

    ;-- Anything to search? (part 2)
    if (p_Min>p_Max)
        Return -1

    ;--------------------
    ;-- p_ExcludeColumns
    ;--------------------
    ;-- Clean it up
    p_ExcludeColumns:=LVM_CleanDL(p_ExcludeColumns)

    ;-- Evaluate and rebuild if needed
    if (SubStr(p_ExcludeColumns,1,2)="-1")
        {
        l_IncludeColumns:=SubStr(p_ExcludeColumns,3)
        p_ExcludeColumns:=""
        Loop %l_ColumnCount%
            {
            t_Column:=A_Index-1
            if t_Column in %l_IncludeColumns%
                Continue

            p_ExcludeColumns.=(StrLen(p_ExcludeColumns) ? ",":"") . t_Column
            }
        }

    ;[==========]
    ;[  Search  ]
    ;[==========]
    l_Item:=Floor(p_Min/l_ColumnCount)-1
    Loop  ;-- Item Loop
        {
        l_Item++

        ;-- Are we done yet?
        if (l_Item>l_ItemCount)
            Break

        ;-- Update LVITEM structure
        NumPut(l_Item,LVITEM,4,"Int")                   ;-- iItem

        ;-- Column loop
        Loop %l_ColumnCount%
            {
            l_Column:=A_Index-1
            l_ICPos:=(l_Item*l_ColumnCount)+l_Column

            ;-- Are we done?
            if (l_ICPos>p_Max)
                Break

            ;-- Skip this column?
            if l_Column in %p_ExcludeColumns%
                Continue

            ;-- Still less than p_Min?
            if (l_ICPos<p_Min)
                Continue

            ;-- Collect text
            NumPut(l_Column,LVITEM,8,"Int")             ;-- iSubItem
            SendMessage
                ,% A_IsUnicode ? LVM_GETITEMTEXTW:LVM_GETITEMTEXTA
                ,l_Item
                ,&LVITEM
                ,,ahk_id %hLV%

            ;-- Ensure that the internally-stored length is set correctly
            VarSetCapacity(l_Text,-1)

            ;-- Look for it
            if l_RegExSearch
                {
                l_FoundPos:=RegExMatch(l_Text,p_FindWhat,r_RegExOut)
                if ErrorLevel
                    {
                    outputdebug,
                       (ltrim join`s
                        Function: %A_ThisFunc% - RegExMatch error.
                        ErrorLevel=%ErrorLevel%
                       )

                    Return -1
                    }
                }
             else
                l_FoundPos:=InStr(l_Text,p_FindWhat,l_MatchCaseFlag)

            ;-- Found anything?
            if l_FoundPos
                Break  ;-- Column loop
            }

        ;-- Found anything?
        if l_FoundPos
            Break  ;-- Item loop
         }

    ;-- Return to sender
    if l_FoundPos
        {
        r_Item  :=l_Item
        r_Column:=l_Column
;;;;;        if p_Flags Contains ICPos
        if InStr(p_Flags,"ICPos")
            Return (l_Item*l_ColumnCount)+l_Column
         else
            Return l_Item
        }

    Return -1
    }


;------------------------------
;
; Function: LVM_GetAllColumns
;
; Description:
;
;   Gets the column indexes of all columns.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the column indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A list of all columns or blank/null if there are no columns.
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
;
; Remarks:
;
; * Use <LVM_GetColumnOrder> to get the current left-to-right order of columns
;   in a ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetAllColumns(hLV,p_Delimiter=",")
    {
    Loop % LVM_GetColumnCount(hLV)
        l_ColumnList.=((A_Index>1) ? p_Delimiter:"") . A_Index-1

    Return l_ColumnList
    }


;------------------------------
;
; Function: LVM_GetAllItems
;
; Description:
;
;   Gets the item indexes of all items.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the item indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A list of all items or blank/null if there are no items.
;
; Calls To Other Functions:
;
; * <LVM_GetItemCount>
;
;-------------------------------------------------------------------------------
LVM_GetAllItems(hLV,p_Delimiter=",")
    {
    Loop % LVM_GetItemCount(hLV)
        l_ItemList.=((A_Index>1) ? p_Delimiter:"") . A_Index-1

    Return l_ItemList
    }


;-----------------------------
;
; Function: LVM_GetBkColor
;
; Description:
;
;   Gets the background color of a ListView control.
;
; Parameters:
;
;   p_ConvertRGB - If TRUE (the default), the color is converted from BGR format
;       to RGB format.
;
; Returns:
;
;   Returns the background color of the ListView control or 0xFF000000
;   (CLR_DEFAULT).
;
;-------------------------------------------------------------------------------
LVM_GetBkColor(hLV,p_Convert2RGB=True)
    {
    Static CLR_DEFAULT   :=0xFF000000
          ,LVM_GETBKCOLOR:=0x1000                       ;-- LVM_FIRST + 0

    SendMessage LVM_GETBKCOLOR,0,0,,ahk_id %hLV%
    if not p_Convert2RGB or (ErrorLevel>0xFFFFFF)
        Return ErrorLevel
     else
        ;-- Convert to RGB
        Return ((ErrorLevel&0xFF)<<16)
             +  (ErrorLevel&0xFF00)
             + ((ErrorLevel>>16)&0xFF)
    }


;-----------------------------
;
; Function: LVM_GetBkImage
;
; Description:
;
;   Gets the background image in a ListView control.
;
; Parameters:
;
;   r_Image - Variable to store the ListView image. [Optional]  If
;       ulFlags=LVBKIF_SOURCE_NONE (i.e. no background image), the variable is
;       set to null, otherwise the variable contains the handle to a bitmap, a
;       file (full path), or a URL.  The value of this variable depends on the
;       the return value (ulFlags).
;
; Returns:
;
;   -1 if there was an error (very rare), otherwise the value of ulFlags which
;   contains the background image flags for the ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetBkImage(hLV,ByRef r_Image="")
    {
    Static Dummy7532

          ;-- Background image flags
          ,LVBKIF_SOURCE_NONE    :=0x0
          ,LVBKIF_SOURCE_HBITMAP :=0x1
          ,LVBKIF_SOURCE_URL     :=0x2
          ,LVBKIF_SOURCE_MASK    :=0x3
          ,LVBKIF_STYLE_NORMAL   :=0x0
          ,LVBKIF_STYLE_TILE     :=0x10
          ,LVBKIF_FLAG_TILEOFFSET:=0x100
          ,LVBKIF_TYPE_WATERMARK :=0x10000000
          ,LVBKIF_FLAG_ALPHABLEND:=0x20000000

          ;-- Messages
          ,LVM_GETBKIMAGEA:=0x1045                      ;-- LVM_FIRST + 69
          ,LVM_GETBKIMAGEW:=0x108B                      ;-- LVM_FIRST + 139

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Define/Populate LVBKIMAGE structure
    VarSetCapacity(LVBKIMAGE,(A_PtrSize=8) ? 40:24,0)
    VarSetCapacity(r_Image,4096,0)  ;-- 4K
    NumPut(&r_Image,LVBKIMAGE,(A_PtrSize=8) ? 16:8,PtrType)
        ;-- pszImage
        ;   Note: If the background image is a file or URL, this variable will
        ;   used as populated by the LVM_GETBKIMAGE message.

    NumPut(4096,LVBKIMAGE,(A_PtrSize=8) ? 24:12,"UInt")
        ;-- cchImageMax

    ;-- Get background image
    SendMessage
        ,% A_IsUnicode ? LVM_GETBKIMAGEW:LVM_GETBKIMAGEA
        ,0
        ,&LVBKIMAGE
        ,,ahk_id %hLV%

    ;-- Bounce if error
    if not ErrorLevel
        Return -1

    ;-- Collect flags
    ulFlags:=NumGet(LVBKIMAGE,0,"UInt")

    ;-- File or URL
    if ulFlags & LVBKIF_SOURCE_URL
        VarSetCapacity(r_Image,-1)
            ;-- Ensure that the internally-stored length is set correctly

    ;-- Bitmap
    if (ulFlags & LVBKIF_SOURCE_HBITMAP or ulFlags & LVBKIF_TYPE_WATERMARK)
        r_Image:=NumGet(LVBKIMAGE,(A_PtrSize=8) ? 8:4,PtrType)  ;-- hbm

    Return ulFlags
    }


;------------------------------
;
; Function: LVM_GetCallbackMask
;
; Description:
;
;   Gets the callback mask for a ListView control.
;
; Returns:
;
;   The callback mask for the ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetCallbackMask(hLV)
    {
    Static LVM_GETCALLBACKMASK:=0x100A                  ;-- LVM_FIRST + 10
    SendMessage LVM_GETCALLBACKMASK,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_GetCheckedCount
;
; Description:
;
;   Returns the total number of checked items.
;
;-------------------------------------------------------------------------------
LVM_GetCheckedCount(hLV)
    {
    Static Dummy2995

          ;-- Next flags
           LVIS_CHECKED     :=0x2000

          ;-- Extended styles
          ,LVS_EX_CHECKBOXES:=0x4

          ;-- Message
          ,LVM_GETITEMSTATE :=0x102C                    ;-- LVM_FIRST + 44

    ;-- Count 'em
    l_CheckedCount:=0
    if LVM_IsExStyle(hLV,LVS_EX_CHECKBOXES)
        Loop % LVM_GetItemCount(hLV)
            {
            SendMessage LVM_GETITEMSTATE,A_Index-1,LVIS_CHECKED,,ahk_id %hLV%
            if ErrorLevel
                l_CheckedCount++
            }

    Return l_CheckedCount
    }


;------------------------------
;
; Function: LVM_GetCheckedItems
;
; Description:
;
;   Gets the item indexes of all checked items.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the item indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A list of all items that are checked or blank/null if there are no checked
;   items.
;
; Calls To Other Functions:
;
; * <LVM_GetItemCount>
; * <LVM_IsExStyle>
;
;-------------------------------------------------------------------------------
LVM_GetCheckedItems(hLV,p_Delimiter=",")
    {
    Static Dummy4883

          ;-- State flags
          ,LVIS_CHECKED     :=0x2000

          ;-- Extended styles
          ,LVS_EX_CHECKBOXES:=0x4

          ;-- Message
          ,LVM_GETITEMSTATE :=0x102C                    ;-- LVM_FIRST + 44

    ;-- Create a list of checked items
    if LVM_IsExStyle(hLV,LVS_EX_CHECKBOXES)
        Loop % LVM_GetItemCount(hLV)
            {
            SendMessage LVM_GETITEMSTATE,A_Index-1,LVIS_CHECKED,,ahk_id %hLV%
            if ErrorLevel
                l_CheckedItems.=(StrLen(l_CheckedItems) ? p_Delimiter:"") . A_Index-1
            }

    Return l_CheckedItems
    }


;-----------------------------
;
; Function: LVM_GetCheckState
;
; Description:
;
;   Determines if an item in a ListView control is checked.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
; Returns:
;
;   TRUE if item is checked, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_GetItemState>
;
; Remarks:
;
;   Important: If used on a ListView control without the LVS_EX_CHECKBOXES
;   style, the return value is not reliable.
;
;-------------------------------------------------------------------------------
LVM_GetCheckState(hLV,p_Item)
    {
    Static LVIS_CHECKED:=0x2000
    Return (LVM_GetItemState(hLV,p_Item,LVIS_CHECKED)) ? True:False
    }


;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- Returns TRUE if successful, or FALSE otherwise.
LVM_GetColumn(hLV,p_Column)
    {
    Static Dummy8930
          ,FirstCall:=True
          ,PtrType
          ,MaxTCHARs:=2048
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_GETCOLUMNA        :=0x1019               ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW        :=0x105F               ;-- LVM_FIRST + 95

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;-- Create/Populate LVCOLUMN structure
    VarSetCapacity(l_ColumnHeader,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_TEXT,      LVCOLUMN,0,"UInt")           ;-- mask
    NumPut(&l_ColumnHeader,LVCOLUMN,(A_PtrSize=8) ? 16:12,"UInt")
        ;-- pszText
    NumPut(MaxTCHARs,      LVCOLUMN,(A_PtrSize=8) ? 24:16,"Int")
        ;-- cchTextMax.  Note: This contains the number of TCHARs in the buffer
        ;   pointed to by pszText.

    ;-- Get column
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    Return l_ColumnHeader
    }


;-----------------------------
;
; Function: LVM_GetColumnAlignment
;
; Description:
;
;   Returns the flag that defines how the text in the specified column is
;   aligned.  Possible value include LVCFMT_LEFT, LVCFMT_RIGHT, and
;   LVCFMT_CENTER.
;
;-------------------------------------------------------------------------------
LVM_GetColumnAlignment(hLV,p_Column)
    {
    Static Dummy3090
          ,FirstCall:=True
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_GETCOLUMNA        :=0x1019       ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW        :=0x105F       ;-- LVM_FIRST + 95

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;-- Define/Populate LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_FMT,LVCOLUMN,0,"UInt")                  ;-- mask

    ;-- Get column
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    Return NumGet(LVCOLUMN,4,"Int") & LVCFMT_JUSTIFYMASK
    }

;-----------------------------
;
; Function: LVM_GetColumnCount
;
; Description:
;
;   Identifies the number of columns in the ListView control.
;
; Returns:
;
;   The number of columns in the ListView control or -1 if there is an error.
;
; Calls To Other Functions:
;
; * <LVM_GetHeader>
;
;-------------------------------------------------------------------------------
LVM_GetColumnCount(hLV)
    {
    Static HDM_GETITEMCOUNT:=0x1200                     ;-- HDM_FIRST (0x1200) + 0
    SendMessage HDM_GETITEMCOUNT,0,0,,% "ahk_id " . LVM_GetHeader(hLV)
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-----------------------------
;
; Function: LVM_GetColumnIcon
;
; Description:
;
;   Gets the current icon for the specified column of a ListView control.
;
; Parameters:
;
;   p_Column - Zero-based column index.
;
; Returns:
;
;   Returns the zero-based index of the column's icon in the control's image
;   list if successful.  Returns -1 if the column does not have an icon or if
;   there was an error.
;
; Remarks:
;
;   The column icon is displayed in the column header and is only visible in the
;   Report view.  To get the icon(s) that are displayed with the ListView data,
;   use <LVM_GetItemIcon>.
;
;-------------------------------------------------------------------------------
LVM_GetColumnIcon(hLV,p_Column)
    {
    Static Dummy3423
          ,FirstCall:=True
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_GETCOLUMNA        :=0x1019       ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW        :=0x105F       ;-- LVM_FIRST + 95

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;-- Define/Populate LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_FMT|LVCF_IMAGE,LVCOLUMN,0,"UInt")       ;-- mask

    ;-- LVM_GETCOLUMN message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    if ErrorLevel
        if NumGet(LVCOLUMN,4,"Int") & LVCFMT_IMAGE  ;-- Column has an icon
            Return NumGet(LVCOLUMN,(A_PtrSize=8) ? 32:24,"Int")
                ;-- iImage

    ;-- All other conditions
    Return -1
    }


;-----------------------------
;
; Function: LVM_GetColumnOrder
;
; Description:
;
;   Gets the current left-to-right order of columns in a ListView control.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the column indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A delimited list of column indexes in the current left-to-right order.
;
;-------------------------------------------------------------------------------
LVM_GetColumnOrder(hLV,p_Delimiter=",")
    {
    Static LVM_GETCOLUMNORDERARRAY:=0x103B              ;-- LVM_FIRST + 59

    ;-- Get the number of columns
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Define and populate the column order array
    VarSetCapacity(iArray,l_ColumnCount*4,0)
    SendMessage LVM_GETCOLUMNORDERARRAY,l_ColumnCount,&iArray,,ahk_id %hLV%

    ;-- Convert array to a delimited list
    Loop %l_ColumnCount%
        l_ColumnOrderList.=(StrLen(l_ColumnOrderList) ? p_Delimiter:"")
            . NumGet(iArray,(A_Index-1)*4,"Int")

    Return l_ColumnOrderList
    }


;-- Description: Gets the current left-to-right order of columns in a ListView
;   control.
;-- Returns a pointer to an array of integers that contains the index values
;   of the columns in the ListView control.
;-- Remarks:  The array is only large enough to hold the column index values for
;   the specified ListView control.
;-- ##### Not sure about this function.  Value is very limited.  Might want to
;   save this one for AutoHotkey v1.1+ and use an AutoHotkey array.
;   If we were to keep this one... 1) Might want get rid of the word "array".  
;   With AutoHotkey v1.1+, the word "array" has become even more ambiguous.  2)
;   It would be nice to have the number of columns included somewhere in the
;   return value. Without it, we have to go and get it again.  OTOH, including
;   it in the value would mean that we would have to extract it from somewhere.
;   
LVM_GetColumnOrderArray(hLV)
    {
    Static Dummy8158
          ,iCOArray

          ;-- Message
          ,LVM_GETCOLUMNORDERARRAY:=0x103B              ;-- LVM_FIRST + 59

    ;-- Get the number of columns
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Define and populate column array.  Return pointer to array.
    VarSetCapacity(iCOArray,l_ColumnCount*4,0)
    SendMessage LVM_GETCOLUMNORDERARRAY,l_ColumnCount,&iCOArray,,ahk_id %hLV%
    Return &iCOArray
    }


;-----------------------------
;
; Function: LVM_GetColumnTitle
;
; Description:
;
;   Returns the column header text for the specified column.
;
;-------------------------------------------------------------------------------
LVM_GetColumnTitle(hLV,p_Column,p_MaxTCHARs=2048)
    {
    Static Dummy3342
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVCOLUMN

          ;-- LVCOLUMN flags
          ,LVCF_TEXT:=0x4

          ;-- Messages
          ,LVM_GETCOLUMNA:=0x1019                       ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW:=0x105F                       ;-- LVM_FIRST + 95

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;-- Create and populate LVCOLUMN structure
    VarSetCapacity(l_Text,A_IsUnicode ? p_MaxTCHARs*2:p_MaxTCHARs,0)
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_TEXT,  LVCOLUMN,0,"UInt")               ;-- mask
    NumPut(&l_Text,    LVCOLUMN,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- pszText
    NumPut(p_MaxTCHARs,LVCOLUMN,(A_PtrSize=8) ? 24:16,"Int")
        ;-- cchTextMax.  Note: This contains the number of TCHARs in the buffer
        ;   pointed to by pszText.

    ;-- Get column header text
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    ;-- Ensure that the internally-stored length is set correctly
    VarSetCapacity(l_Text,-1)
    Return l_Text
    }


;-----------------------------
;
; Function: LVM_GetColumnWidth
;
; Description:
;
;   Gets the width of a ListView column in Report or List view.
;
; Parameters:
;
;   p_Column - Zero-based index of the column.  Set to -1 to get the combined
;       width of all columns.  Note: The -1 option is only available if the
;       ListView control is using the LVS_REPORT style.
;
; Returns:
;
;   If p_Column contains an integer, the column width if the of column is
;   returned if successful, or zero otherwise.  If p_Column contains "All" and
;   the ListView control is using the LVS_REPORT style, the combined width of
;   all columns is returned, otherwise zero.
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
;
; Remarks (msdn):
;
; * (msdn) If the LVM_GETCOLUMNWIDTH message is sent to a ListView control with
;   the LVS_REPORT style and the specified column does not exist, the return
;   value is undefined. 
;
; * If the ListView control is using the LVS_LIST style, the p_Column value is
;   ignored and the width of the only column is returned.
;
; Observations:
;
; * For the LVM_GETCOLUMNWIDTH message when sent with the AutoHotkey
;   *<SendMessage at http://www.autohotkey.com/docs/commands/PostMessage.htm>*
;   command, zero (0) is returned if an invalid column is specified.  Zero (0)
;   is also returned if a column with a width of 0 is returned.  Because of this
;   conflict, the return value from this message should not be used to determine
;   if an invalid column has been specified.
;
;-------------------------------------------------------------------------------
LVM_GetColumnWidth(hLV,p_Column)
    {
    Static Dummy8636

          ;-- ListView views
          ,LV_VIEW_ICON     :=0x0
          ,LV_VIEW_DETAILS  :=0x1
          ,LV_VIEW_SMALLICON:=0x2
          ,LV_VIEW_LIST     :=0x3
          ,LV_VIEW_TILE     :=0x4

          ;-- Message
          ,LVM_GETCOLUMNWIDTH:=0x101D                   ;-- LVM_FIRST + 29

    if (p_Column>-1)
        {
        SendMessage LVM_GETCOLUMNWIDTH,p_Column,0,,ahk_id %hLV%
        Return ErrorLevel
        }
     else  ;-- Assume -1 for now
        {
        ;-- Bounce if not in the Report view
        if (LVM_GetView(hLV)<>LV_VIEW_DETAILS)
            Return 0

        ;-- Add them up
        l_ColumnWidth:=0
        Loop % LVM_GetColumnCount(hLV)
            {
            SendMessage LVM_GETCOLUMNWIDTH,A_Index-1,0,,ahk_id %hLV%
            l_ColumnWidth+=ErrorLevel
            }

        Return l_ColumnWidth
        }
    }


;------------------------------
;
; Function: LVM_GetCountPerPage
;
; Description:
;
;   Calculates the number of items that can fit vertically in the visible area
;   of a ListView control when in List or Report view.  Only fully visible items
;   are counted.
;
; Returns:
;
;   Returns the number of fully visible items if successful.  If the current
;   view is Icon, Small Icon, or Tile view, the return value is the total number
;   of items in the ListView control.
;
; Observations:
;
;   If in the Report view _and_ the column header is showing, the
;   LVM_GETCOUNTPERPAGE message returns -1 if the ListView control is not
;   visible in the window.
;
;-------------------------------------------------------------------------------
LVM_GetCountPerPage(hLV)
    {
    Static LVM_GETCOUNTPERPAGE:=0x1028                  ;-- LVM_FIRST + 40
    SendMessage LVM_GETCOUNTPERPAGE,0,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-----------------------------
;
; Function: LVM_GetCount
;
; Description:
;
;   Counts the number of items, the number of checked, cut, drop highlighted, or
;   selected items, or the the number of columns in a ListView control.
;
; Parameters:
;
;   p_Option - Valid values are blank/null (the default), "Checked", "Columns",
;       "Cut", "DropHilited", and "Selected".
;
; Returns:
;
;   The return value depends on the value of the p_Option parameter.  The
;   following values are returned:
;
;       (start code)
;       p_Option        Returns
;       --------        -------
;       {blank/null}    The total number of items.
;       Checked         The number of items that have been checked.
;       Columns         The total number of columns.
;       Cut             The number of items marked for a cut-and-paste operation.
;       DropHilited     The number of items highlighted as drag-and-drop targets.
;       Selected        The number of selected items.
;       (end)
;
; Calls To Other Functions:
;
; * <LVM_GetCheckedCount>
; * <LVM_GetColumnCount>
; * <LVM_GetCutCount>
; * <LVM_GetDropHilitedCount>
; * <LVM_GetItemCount>
; * <LVM_GetSelectedCount>
;
;-------------------------------------------------------------------------------
LVM_GetCount(hLV,p_Option="")
    {
    StringUpper p_Option,p_Option,T         ;-- Just in case StringCaseSense is On
    if (SubStr(p_Option,1,3)="Che")         ;-- Checked
        Return LVM_GetCheckedCount(hLV)
     else if (SubStr(p_Option,1,3)="Col")   ;-- Columns
        Return LVM_GetColumnCount(hLV)
     else if (p_Option="Cut")               ;-- Marked for a cut-and-paste operation
        Return LVM_GetCutCount(hLV)
     else if (SubStr(p_Option,1,3)="Dro")   ;-- Highlighted as drag-and-drop targets
        Return LVM_GetDropHilitedCount(hLV)
     else if (SubStr(p_Option,1,1)="S")     ;-- Selected
        Return LVM_GetSelectedCount(hLV)
     else                                   ;-- Everything else...
        Return LVM_GetItemCount(hLV)
    }


;-----------------------------
;
; Function: LVM_GetCutCount
;
; Description:
;
;   Returns the total number of items marked for a cut-and-paste operation.
;
;-------------------------------------------------------------------------------
LVM_GetCutCount(hLV)
    {
    Static Dummy2995

          ;-- Next item flags
          ,LVNI_CUT       :=0x4

          ;-- Message
          ,LVM_GETNEXTITEM:=0x100C                      ;-- LVM_FIRST + 12

    ;-- Count 'em
    l_Count:=0
    l_Item :=-1
    Loop
        {
        SendMessage LVM_GETNEXTITEM,l_Item,LVNI_CUT,,ahk_id %hLV%
        if ((l_Item:=ErrorLevel<<32>>32)=-1)
            Break

        l_Count++
        }

    Return l_Count
    }


;-- ##### Function does not work (infinite loop) when running on AHK x64.
;       Bug report submitted.  May have to write a workaround (likely) if bug is
;       not fixed.
;------------------------------
;
; Function: LVM_GetCutItems
;
; Description:
;
;   Gets the item indexes of all items marked for a cut-and-paste operation.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the item indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A list of all items that are marked for a cut-and-paste operation or
;   blank/null if there are no items marked for a cut-and-paste operation.
;
;-------------------------------------------------------------------------------
LVM_GetCutItems(hLV,p_Delimiter=",")
    {
    Static Dummy7952

          ;-- Next item flags
          ,LVNI_CUT       :=0x4

          ;-- Message
          ,LVM_GETNEXTITEM:=0x100C                      ;-- LVM_FIRST + 12

    ;-- Create a list of cut items
    l_Item:=-1
    Loop
        {
        SendMessage LVM_GETNEXTITEM,l_Item,LVNI_CUT,,ahk_id %hLV%
        if ((l_Item:=ErrorLevel<<32>>32)=-1)
            Break


        l_ItemList.=((A_Index>1) ? p_Delimiter:"") . l_Item
        }

    Return l_ItemList
    }


;-----------------------------
;
; Function: LVM_GetDropHilitedCount
;
; Description:
;
;   Returns the total number of items highlighted as drag-and-drop targets.
;
;-------------------------------------------------------------------------------
LVM_GetDropHilitedCount(hLV)
    {
    Static Dummy3228

          ;-- Next item flags
          ,LVNI_DROPHILITED:=0x8

          ;-- Message
          ,LVM_GETNEXTITEM :=0x100C                     ;-- LVM_FIRST + 12

    ;-- Count 'em
    l_Count:=0
    l_Item :=-1
    Loop
        {
        SendMessage LVM_GETNEXTITEM,l_Item,LVNI_DROPHILITED,,ahk_id %hLV%
        if ((l_Item:=ErrorLevel<<32>>32)=-1)
            Break

        l_Count++
        }

    Return l_Count
    }


;------------------------------
;
; Function: LVM_GetDropHilitedItems
;
; Description:
;
;   Gets the item indexes of all items highlighted as drag-and-drop targets.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the item indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A list of all items that are highlighted as drag-and-drop targets or
;   blank/null if there are no items highlighted as drag-and-drop targets.
;
;-------------------------------------------------------------------------------
LVM_GetDropHilitedItems(hLV,p_Delimiter=",")
    {
    Static Dummy8225

          ;-- Next item flags
          ,LVNI_DROPHILITED:=0x8

          ;-- Message
          ,LVM_GETNEXTITEM :=0x100C                     ;-- LVM_FIRST + 12

    ;-- Create a list of DropHilited items
    l_Item:=-1
    Loop
        {
        SendMessage LVM_GETNEXTITEM,l_Item,LVNI_DROPHILITED,,ahk_id %hLV%
        if ((l_Item:=ErrorLevel<<32>>32)=-1)
            Break

        l_ItemList.=((A_Index>1) ? p_Delimiter:"") . l_Item
        }

    Return l_ItemList
    }


;-----------------------------
;
; Function: LVM_GetEditControl
;
; Description:
;
;   Gets the handle to the edit control being used to edit a ListView item's
;   text.
;
; Returns:
;
;   The handle to the edit control if successful, otherwise FALSE.
;
;-------------------------------------------------------------------------------
LVM_GetEditControl(hLV)
    {
    Static LVM_GETEDITCONTROL:=0x1018                   ;-- LVM_FIRST + 24
    SendMessage LVM_GETEDITCONTROL,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets the text meant for display when the ListView control
;   appears empty.
;-- Requirement: Windows Vista+ (COMTL32 v6.10+)
;-- ###### Needs a test written for this message.  WAIT: First need to figure
;   out how this text is set.
LVM_GetEmptyText(hLV)
    {
    Static LVM_GETEMPTYTEXT:=0x10CC                     ;-- LVM_FIRST + 204
    }


;-----------------------------
;
; Function: LVM_GetExtendedStyle
;
; Description:
;
;   Gets the extended styles that are currently in use for a ListView control.
;
; Returns:
;
;   An integer that represents the extended styles currently in use for the
;   ListView control.  This value can be a combination of Extended ListView
;   Styles.  For a complete list of extended styles:
;
;       <http://msdn.microsoft.com/en-us/library/bb774732(v=VS.85).aspx>
;
;-------------------------------------------------------------------------------
LVM_GetExtendedStyle(hLV)
    {
    Static LVM_GETEXTENDEDLISTVIEWSTYLE:=0x1037         ;-- LVM_FIRST + 55
    SendMessage LVM_GETEXTENDEDLISTVIEWSTYLE,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_GetFirstVisibleItem
;
; Description:
;
;   Shell call to <LVM_GetTopIndex>.  Function created as the inverse 
;   to <LVM_GetLastVisibleItem>.
;
;-------------------------------------------------------------------------------
LVM_GetFirstVisibleItem(hLV)
    {
    Return LVM_GetTopIndex(hLV)
    }


;------------------------------
;
; Function: LVM_GetFont
;
; Description:
;
;   Gets the font with which the ListView control is currently drawing its text.
;
; Parameters:
;
;   hLV - Handle to the ListView control.
;
; Returns:
;
;   The handle to the font (HFONT) used by the ListView control or 0 if the
;   using the system font.
;
; Remarks:
;
; * This function can be used to get the font of any control.  Just specify
;   the handle to the desired control as the first parameter.
;   Ex: LVM_GetFont(hEdit) where "hEdit" is the handle to an Edit control.
;
;-------------------------------------------------------------------------------
LVM_GetFont(hLV)
    {
    Static WM_GETFONT:=0x31
    SendMessage WM_GETFONT,0,0,,ahk_ID %hLV%
    Return ErrorLevel
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets information on a footer item for a specified ListView
;   control.
;-- Requirement: Windows Vista+
LVM_GetFooterInfo()
    {
    Static LVM_GETFOOTERINFO:=0x10CE                    ;-- LVM_FIRST + 206
    }

;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets information on a footer item for a specified ListView
;   control.
;-- Requirement: Windows Vista+
LVM_GetFooterItem()
    {
    Static LVM_GETFOOTERITEM:=0x10D0                    ;-- LVM_FIRST + 208
    }

;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets the coordinates of a footer for a specified item in a
;   ListView control.
;-- Requirement: Windows Vista+
LVM_GetFooterItemRECT()
    {
    Static LVM_GETFOOTERITEMRECT:=0x10CF                ;-- LVM_FIRST + 207
    }

;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets the coordinates of the footer for a specified ListView
;   control.
;-- Requirement: Windows Vista+
LVM_GetFooterRECT()
    {
    Static LVM_GETFOOTERRECT:=0x10CD                    ;-- LVM_FIRST + 205
    }


;-----------------------------
;
; Function: LVM_GetHeader
;
; Description:
;
;   Returns the handle to the header control used by the ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetHeader(hLV)
    {
    Static LVM_GETHEADER:=0x101F                        ;-- LVM_FIRST + 31
    SendMessage LVM_GETHEADER,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_GetHotCursor
;
; Description:
;
;   Gets the HCURSOR (handle to the cursor) used when the pointer is over an
;   item while hot tracking is enabled.
;
; Returns:
;
;   An HCURSOR value that is the handle to the cursor that the ListView control
;   uses when hot tracking is enabled.
;
; Remarks:
;
;   The hot cursor is only shown when hot tracking is enabled.  Hot tracking is
;   enabled when the ListView control is using the LVS_EX_TRACKSELECT,
;   LVS_EX_ONECLICKACTIVATE, or LVS_EX_TWOCLICKACTIVATE extended ListView style.
;
; Observations:
;
;   If a hot cursor has not been set via the LVM_SETHOTCURSOR message, this
;   message returns the default HCURSOR value, which appears to be the handle to
;   the system IDC_HAND cursor.
;
;-------------------------------------------------------------------------------
LVM_GetHotCursor(hLV)
    {
    Static LVM_GETHOTCURSOR:=0x103F                     ;-- LVM_FIRST + 63
    SendMessage LVM_GETHOTCURSOR,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_GetHotItem
;
; Description:
;
;   Gets the index of the hot item.
;
; Returns:
;
;   The zero-base index of the item that is hot, or -1 otherwise.
;
; Observations:
;
; * Returns -1 (no hot item) if the mouse is over an item's checkbox.
;
; * Returns -1 if the cursor is the gap between the item's first column text (if
;   a gap exists) and the item's second column.
;
; * The item must be visible but the the Listview control or the parent window
;   do not have to be in focus for this message to return the correct value.
;
;-------------------------------------------------------------------------------
LVM_GetHotItem(hLV)
    {
    Static LVM_GETHOTITEM:=0x103D                       ;-- LVM_FIRST + 61
    SendMessage LVM_GETHOTITEM,0,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-----------------------------
;
; Function: LVM_GetHoverTime
;
; Description:
;
;   Gets the amount of time that the mouse cursor must hover over an item before
;   it is selected.
;
; Returns:
;
;   The amount of time, in milliseconds, that the mouse cursor must hover over
;   an item before it is selected.  If the return value is -1, then the hover
;   time is the default hover time.
;
; Remarks:
;
; * The hover time only affects ListView controls that have the
;   LVS_EX_TRACKSELECT, LVS_EX_ONECLICKACTIVATE, or LVS_EX_TWOCLICKACTIVATE
;   extended ListView style.
;
; * The default hover time is determined by the following registry key:
;
;       (start code)
;       HKEY_CURRENT_USER\Control Panel\Mouse\MouseHoverTime
;       (end)
;
;   The default hover time can be modfied by updating the registry directly,
;   using a utility (Ex: TweakUI), or by calling the "SystemParametersInfo" API
;   function. 
;
;-------------------------------------------------------------------------------
LVM_GetHoverTime(hLV)
    {
    Static LVM_GETHOVERTIME:=0x1048                     ;-- LVM_FIRST + 72
    SendMessage LVM_GETHOVERTIME,0,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }



;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;------------------------------
;
; Function: LVM_GetScrollBarInfo
;
; Description:
;
;   Retrieves information about the specified scroll bar.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   idObject - Specifies the scroll bar object.  See the function's static
;       variables for a list of possible values.
;
; Returns:
;
;   Pointer to a SCROLLBARINFO structure that contains the information for the
;   specified scroll bar.
;
;-------------------------------------------------------------------------------
LVM_GetScrollBarInfo(hLV,idObject)
    {
    Static Dummy4820
          ,SCROLLBARINFO

          ;-- Object identifiers
          ,OBJID_HSCROLL:=0xFFFFFFFA
          ,OBJID_VSCROLL:=0xFFFFFFFB
          ,OBJID_CLIENT :=0xFFFFFFFC

          ;-- rgstate flags
          ,STATE_SYSTEM_UNAVAILABLE:=0x1
          ,STATE_SYSTEM_PRESSED    :=0x8
          ,STATE_SYSTEM_INVISIBLE  :=0x8000
          ,STATE_SYSTEM_OFFSCREEN  :=0x10000

    ;-- Define/Initialize SCROLLBARINFO structure
    cbSize:=VarSetCapacity(SCROLLBARINFO,60,0)
    NumPut(cbSize,SCROLLBARINFO,0,"UInt")               ;-- cbSize

    ;-- Collect scrollbar info (returns TRUE if successful, otherwise FALSE)
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    RC:=DllCall("GetScrollBarInfo"
        ,PtrType,hLV                                    ;-- hwnd
        ,"Int",idObject                                 ;-- idObject
        ,PtrType,&SCROLLBARINFO)                        ;-- psbi

;;;;;    ;-- Define/Initialize SCROLLBARINFO structure
;;;;;    cbSize:=VarSetCapacity(SCROLLBARINFO,60,0)
;;;;;    NumPut(cbSize,SCROLLBARINFO,0,"UInt")               ;-- cbSize
;;;;;
;;;;;    ;-- Collect scrollbar info (Function returns TRUE if successful, otherwise FALSE)
;;;;;    RC:=DllCall("GetScrollBarInfo","UInt",hLV,"Int",OBJID_VSCROLL,"UInt",&SCROLLBARINFO)
;;;;;
;;;;;    IsVisible:=NumGet(SCROLLBARINFO,36,"UInt") & STATE_SYSTEM_INVISIBLE ? False:True
;;;;;
;;;;;    left  :=NumGet(SCROLLBARINFO,4,"Int")
;;;;;    top   :=NumGet(SCROLLBARINFO,8,"Int")
;;;;;    right :=NumGet(SCROLLBARINFO,12,"Int")
;;;;;    bottom:=NumGet(SCROLLBARINFO,16,"Int")
;;;;;    width :=right-left
;;;;;    height:=bottom-top
;;;;;
;;;;;
;;;;;    dxyLineButton:=NumGet(SCROLLBARINFO,20,"Int")
;;;;;    xyThumbTop   :=NumGet(SCROLLBARINFO,24,"Int")
;;;;;    xyThumbBottom:=NumGet(SCROLLBARINFO,28,"Int")
;;;;;
;;;;;
;;;;;    SysGet SM_CXHSCROLL,21
;;;;;    SysGet SM_CYHSCROLL,3
;;;;;    SysGet SM_CXHTHUMB,10
;;;;;
;;;;;    SysGet SM_CXVSCROLL,2
;;;;;    SysGet SM_CYVSCROLL,20
;;;;;    SysGet SM_CYVTHUMB,9
;;;;;
;;;;;    MsgBox,
;;;;;       (ltrim
;;;;;        IsVisible=%IsVisible%
;;;;;        left=%left%, top=%top%, right=%right%, bottom=%bottom%
;;;;;        width=%width%, height=%height%
;;;;;        dxyLineButton=%dxyLineButton%
;;;;;        xyThumbTop=%xyThumbTop%
;;;;;        xyThumbBottom=%xyThumbBottom%
;;;;;        SM_CXVSCROLL=%SM_CXVSCROLL%
;;;;;        SM_CYVSCROLL=%SM_CYVSCROLL%
;;;;;        SM_CYVTHUMB=%SM_CYVTHUMB%
;;;;;       )
;;;;;

    ;-- Return address of SCROLLBARINFO structure
    Return &SCROLLBARINFO
    }

;-----------------------------
;
; Function: LVM_GetImageList
;
; Description:
;
;   Gets the handle to an image list used for drawing ListView items.
;
; Returns:
;
;   The handle to the specified image list if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_GetImageList(hLV,ILType=1)
    {
    Static Dummy8225

          ;-- Image list types
          ,LVSIL_NORMAL     :=0     ;-- Image list with large icons
          ,LVSIL_SMALL      :=1     ;-- Image list with small icons
          ,LVSIL_STATE      :=2     ;-- Image list with state images
          ,LVSIL_GROUPHEADER:=3     ;-- Image list for group header

          ;-- Message
          ,LVM_GETIMAGELIST :=0x1002                    ;-- LVM_FIRST + 2

    SendMessage LVM_GETIMAGELIST,ILType,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_GetInsertMark
;
; Description:
;
;   Gets the position of the insertion point.
;
; Parameters:
;
;   r_dwFlags - Output variable. [Optional]  Flag that specifies where the
;       insertion point appears.
;
; Returns:
;
;   The item next to which the insertion point appears or -1 if there is no
;   insertion point.  In addition, the output variable (r_dwFlags) contains a
;   flag that specifies where the insertion point should appear.  See the
;   *Remarks* section for more information.
;
; Requirement:
;
;   Windows XP+
;
; Remarks:
;
; * An insertion point can appear only if the ListView control is in the Icon,
;   Small Icon, or Tile view, and is not in Group view mode.
;
; * The r_dwFlags output variable contains a flag that specifies where the
;   insertion point appears -- before or after the item.  If r_dwFlags includes
;   the LVIM_AFTER (0x1) flag, then the insertion point is after the item,
;   otherwise the insertion point is before the item.  It is possible that
;   r_dwFlags contains other flags, so be sure to perform a bitwise-and test
;   (Ex: if r_dwFlags & LVIM_AFTER) instead of a standard if test (Ex: if
;   (r_dwFlags=LVIM_AFTER) to determine if the LVIM_AFTER flag has been set.
;
;-------------------------------------------------------------------------------
LVM_GetInsertMark(hLV,ByRef r_dwFlags="")
    {
    Static Dummy9987

          ;-- Insert mark flags
          ,LVIM_AFTER       :=0x1

          ;-- Message
          ,LVM_GETINSERTMARK:=0x10A7                    ;-- LVM_FIRST + 167

    ;-- Define/Populate LVINSERTMARK structure
    VarSetCapacity(LVINSERTMARK,16,0)
    NumPut(16,LVINSERTMARK,0,"UInt")                    ;-- cbSize

    ;-- Get Insert Mark
    SendMessage LVM_GETINSERTMARK,0,&LVINSERTMARK,,ahk_id %hLV%

    ;-- Extract and return values
    r_dwFlags:=NumGet(LVINSERTMARK,4,"UInt")            ;-- dwFlags
    Return NumGet(LVINSERTMARK,8,"Int")                 ;-- iItem
    }


;------------------------------
;
; Function: LVM_GetInsertMarkColor
;
; Description:
;
;   Gets the color of the insertion point.
;
; Parameters:
;
;   p_Convert2RGB - If TRUE (the default), the color is converted from BGR
;        format to RGB format before it is returned.
;
; Returns:
;
;   The color of the insertion point.
;
; Requirement:
;
;   Windows XP+
;
;-------------------------------------------------------------------------------
LVM_GetInsertMarkColor(hLV,p_Convert2RGB=True)
    {
    Static CLR_DEFAULT           :=0xFF000000
          ,LVM_GETINSERTMARKCOLOR:=0x10AB               ;-- LVM_FIRST + 171

    SendMessage LVM_GETINSERTMARKCOLOR,0,0,,ahk_id %hLV%
    if not p_Convert2RGB or (ErrorLevel>0xFFFFFF)
        Return ErrorLevel
     else
        ;-- Convert to RGB
        Return ((ErrorLevel&0xFF)<<16)
             +  (ErrorLevel&0xFF00)
             + ((ErrorLevel>>16)&0xFF)
    }


;------------------------------
;
; Function: LVM_GetInsertMarkRECT
;
; Description:
;
;   Gets the rectangle that bounds the insertion point.
;
; Parameters:
;
;   r_Left..r_Bottom - Output variables. [Optional]
;
; Returns:
;
;   The address of a RECT structure that contains the bounding rectangle of the
;   insertion point if successful (insertion point found), otherwise FALSE (no
;   insertion point found).
;
;   If defined, the output variables (r_Left..r_Bottom) are updated to contain
;   the insertion point rectangle values.  If the request is not successful,
;   all output variables are set to 0xFFFFFFFF.
;
; Requirement:
;
;   Windows XP+
;
; Remarks:
;
;   The contents of the function's RECT structure are only valid until the
;   function is called again.  If needed, copy the RECT structure to a permanent
;   variable.  For example:
;
;       (start code)
;       pRECT:=LVM_GetInsertMarkRECT(...
;           ;-- Function returns address to a temporary RECT structure
;
;       ;-- Create new permanent RECT structure
;       VarSetCapacity(NewRECT,16)
;
;       ;-- Copy to new variable
;       PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"   ;-- Workaround for AHK Basic
;       DllCall("CopyRect",PtrType,&NewRECT,PtrType,pRECT)
;       (end)
;
;-------------------------------------------------------------------------------
LVM_GetInsertMarkRECT(hLV,ByRef r_Left="", ByRef r_Top="", ByRef r_Right="", ByRef r_Bottom="")
    {
    Static Dummy4668
          ,RECT

          ;-- Message
          ,LVM_GETINSERTMARKRECT:=0x10A9                ;-- LVM_FIRST + 169

    ;-- Define/Populate RECT structure
    VarSetCapacity(RECT,16,0)
    NumPut(p_Flag,RECT,0,"Int")                         ;-- left

    ;-- LVM_GETINSERTMARKRECT message (returns TRUE if insert point is found)
    SendMessage LVM_GETINSERTMARKRECT,0,&RECT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        r_Left  :=NumGet(RECT,0,"Int")
        r_Top   :=NumGet(RECT,4,"Int")
        r_Right :=NumGet(RECT,8,"Int")
        r_Bottom:=NumGet(RECT,12,"Int")
        Return &RECT
        }
    else
        {
        r_Left:=r_Top:=r_Right:=r_Bottom:=0xFFFFFFFF
        Return False
        }
    }


;-----------------------------
;
; Function: LVM_GetISearchString
;
; Description:
;
;   Gets the incremental search string of a ListView control.
;
; Returns:
;
;   The incremental search string or null if the control is not (or is no
;   longer) in incremental search mode.
;
; Remarks:
;
;   If needed, ErrorLevel contains the number of characters returned.
;
;-------------------------------------------------------------------------------
LVM_GetISearchString(hLV)
    {
    Static LVM_GETISEARCHSTRINGA:=0x1034                ;-- LVM_FIRST + 52
          ,LVM_GETISEARCHSTRINGW:=0x1075                ;-- LVM_FIRST + 117

    ;-- Get the length of ISearchString
    SendMessage
        ,% A_IsUnicode ? LVM_GETISEARCHSTRINGW:LVM_GETISEARCHSTRINGA
        ,0
        ,0
        ,,ahk_id %hLV%

    if (ErrorLevel=0)  ;-- Not in ISearch mode
        Return ""

    ;-- Collect ISearchString
    VarSetCapacity(ISearchString,ErrorLevel*(A_IsUnicode ? 2:1)+1,0)
    SendMessage
        ,% A_IsUnicode ? LVM_GETISEARCHSTRINGW:LVM_GETISEARCHSTRINGA
        ,0
        ,&ISearchString
        ,,ahk_id %hLV%

    Return ISearchString
    }


;-- ##### Experimental/Testing only.  Do not use.
;-- ##### Experimental/Testing only.  Do not use.
;-- ##### Experimental/Testing only.  Do not use.
;-- ##### Experimental/Testing only.  Do not use.
;-- ##### Experimental/Testing only.  Do not use.
;-- Returns TRUE if successful, or FALSE otherwise.
;-- p_Column - Subitem, Set to 0 to get the item information.
LVM_GetItem(hLV,p_Item,p_Column=0)
    {
    Static Dummy4869
          ,FirstCall:=True
          ,MaxTCHARs:=32768
          ,LVITEM
                ;-- Note: Defined as static so that it can be referenced
                ;   outside of this function if needed.
          ,PtrType
          ,s_Text
                ;-- Note: Defined as static so that it can be referenced
                ;   outside of this function if needed.
          ,sizeofLVITEM

          ;-- LVITEM flags
          ,LVIF_TEXT          :=0x1
          ,LVIF_IMAGE         :=0x2
          ,LVIF_PARAM         :=0x4
          ,LVIF_STATE         :=0x8
          ,LVIF_INDENT        :=0x10
          ,LVIF_GROUPID       :=0x100
          ,LVIF_COLUMNS       :=0x200
          ,LVIF_NORECOMPUTE   :=0x800
          ,LVIF_DI_SETITEM    :=0x1000
          ,LVIF_COLFMT        :=0x10000

          ;-- State flags
          ,LVIS_FOCUSED       :=0x1
          ,LVIS_SELECTED      :=0x2
          ,LVIS_CUT           :=0x4
          ,LVIS_DROPHILITED   :=0x8
          ,LVIS_OVERLAYMASK   :=0xF00
          ,LVIS_UNCHECKED     :=0x1000
          ,LVIS_CHECKED       :=0x2000
          ,LVIS_STATEIMAGEMASK:=0xF000

          ;-- TBD
          ,I_GROUPIDCALLBACK  :=-1
          ,I_GROUPIDNONE      :=-2

          ;-- Messages
          ,LVM_GETITEMA       :=0x1005                  ;-- LVM_FIRST + 5
          ,LVM_GETITEMW       :=0x104B                  ;-- LVM_FIRST + 75

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

;;;;;    l_Mask:=LVIF_TEXT|LVIF_IMAGE|LVIF_PARAM|LVIF_STATE|LVIF_INDENT
    l_Mask:=LVIF_TEXT|LVIF_IMAGE|LVIF_PARAM|LVIF_STATE|LVIF_INDENT|LVIF_GROUPID
;;;;;         l_Mask:=LVIF_TEXT|LVIF_IMAGE|LVIF_PARAM|LVIF_STATE|LVIF_INDENT|LVIF_GROUPID|LVIF_COLUMNS

    ;-- Define/Populate LVITEM Structure
    VarSetCapacity(LVITEM,sizeOfLVITEM,0)
    VarSetCapacity(s_Text,A_IsUnicode ? MaxTCHARs*2:MaxTCHARs,0)
    NumPut(l_Mask,   LVITEM,0,"UInt")                   ;-- mask
    NumPut(p_Item,   LVITEM,4,"Int")                    ;-- iItem
    NumPut(p_Column, LVITEM,8,"Int")                    ;-- iSubItem
    NumPut(-1,       LVITEM,16,"UInt")                  ;-- stateMask (-1=Get all states)
    NumPut(&s_Text,  LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
        ;-- pszText
    NumPut(MaxTCHARs,LVITEM,(A_PtrSize=8) ? 32:24,"Int")
        ;-- cchTextMax.  Note: This contains the number of TCHARs in the buffer
        ;   pointed to by pszText.

    ;-- Stuff for columns
    /*
    ######
    This cannot be what I think it is.  The member is for a UINT.  If it were
    a pointer to an array of columns, the type would be pointer.

    Commented out for now.
    ######
    */

;;;;;    ;-- Initialize
;;;;;    l_ColumnCount:=LVM_GetColumnCount(hLV)
;;;;;
;;;;;    Static uColumns
;;;;;    VarSetCapacity(uColumns,l_ColumnCount*4,0)          ;-- Column array
;;;;;    NumPut(&uColumns,LVITEM,(A_PtrSize=8) ? 60:48,"UInt")
;;;;;        ;-- puColumns

    ;-- Get item
    SendMessage
        ,% A_IsUnicode ? LVM_GETITEMW:LVM_GETITEMA
        ,0
        ,&LVITEM
        ,,ahk_id %hLV%

    outputdebug Function: %A_ThisFunc% - Return From LVM_GETITEM: %ErrorLevel%

;;;;;    MsgBox % "&s_Text=" . &s_Text

;;;;;

;;;;;    VarSetCapacity(s_Text,-1)
;;;;;    MsgBox s_Text=%s_Text%

;;;;;
;;;;;    pszText:=NumGet(LVITEM,20,PtrType)
;;;;;    MsgBox % "&s_Text=" . &s_Text . ", pszText=" . pszText


;;;;;    t_Text   :=StrGet(pszText)  ;-- ,"UTF-16")
;;;;;    MsgBox t_Text=%t_Text%



;;;;;    nSize:=DllCall("lstrlenA","UInt",pszText)
;;;;;        ;-- Length of string in bytes.  Size does NOT includes terminating
;;;;;        ;   null character.
;;;;;
;;;;;    MsgBox nSize=%nSize%
;;;;;
;;;;;    ;-- Get/Return ANSI string
;;;;;    VarSetCapacity(t_Text,nSize+1,0)
;;;;;    DllCall("lstrcpynA","Str",t_Text,"UInt",pszText,"UInt",nSize+1)
;;;;;    MsgBox t_Text=%t_Text%

;;;;;    iImage:=NumGet(LVITEM,20+PtrSize+4,"Int")           ;-- iImage
;;;;;    Return iImage

;;;;;    iGroupId:=NumGet(LVITEM,20+PtrSize+8+PtrSize+4,"Int")
;;;;;        ;-- iGroupId
;;;;;
;;;;;    MsgBox iGroupId=%iGroupId%

    Return &LVITEM
    }


;-----------------------------
;
; Function: LVM_GetItemCount
;
; Description:
;
;   Returns the number of items in the ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetItemCount(hLV)
    {
    Static LVM_GETITEMCOUNT:=0x1004                     ;-- LVM_FIRST + 4
    SendMessage LVM_GETITEMCOUNT,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_GetItemIcon
;
; Description:
;
;   Gets the zero-based icon index for a ListView item or subitem.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Column - Zero-based column index. [Optional]  Set to 0 (the default) to
;       get the item icon.  Set to a valid zero-based column index (other than
;       0) to get the associated subitem icon.
;
; Returns:
;
;   Zero-based icon index (iImage) or -2 if there was an error.
;
; Remarks:
;
; * The return value applies to both the large and small image list.
;
; * The default item icon (p_Column=0) is 0 which will use the first icon in the
;   image list.
;
; * The default subitem icon (p_Column>0) is -1 (icon not set).
;
; * Important: The value returned for a subitem icon (p_Column>0) is only
;   reliable if the LVS_EX_SUBITEMIMAGES extended style is set.
;
;-------------------------------------------------------------------------------
LVM_GetItemIcon(hLV,p_Item,p_Column=0)
    {
    Static Dummy1221
          ,FirstCall:=True
          ,sizeofLVITEM

          ;-- LVITEM flags
          ,LVIF_IMAGE  :=0x2

          ;-- Messages
          ,LVM_GETITEMA:=0x1005                         ;-- LVM_FIRST + 5
          ,LVM_GETITEMW:=0x104B                         ;-- LVM_FIRST + 75

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM Structure
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_IMAGE,LVITEM,0,"UInt")                  ;-- mask
    NumPut(p_Item,    LVITEM,4,"Int")                   ;-- iItem
    NumPut(p_Column,  LVITEM,8,"Int")                   ;-- iSubItem

    ;-- LVM_GETITEM message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_GETITEMW:LVM_GETITEMA
        ,0
        ,&LVITEM
        ,,ahk_id %hLV%

    Return ErrorLevel ? NumGet(LVITEM,(A_PtrSize=8) ? 36:28,"Int"):-2
    }


;-----------------------------
;
; Function: LVM_GetItemIndent
;
; Description:
;
;   Returns the indent level (iIndent) for the specified item if successful,
;   otherwise -1.
;
;-------------------------------------------------------------------------------
LVM_GetItemIndent(hLV,p_Item)
    {
    Static Dummy3585
          ,FirstCall:=True
          ,sizeofLVITEM

          ;-- LVITEM flags
          ,LVIF_INDENT :=0x10

          ;-- Messages
          ,LVM_GETITEMA:=0x1005                         ;-- LVM_FIRST + 5
          ,LVM_GETITEMW:=0x104B                         ;-- LVM_FIRST + 75)

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM Structure
    VarSetCapacity(LVITEM,sizeOfLVITEM,0)
    NumPut(LVIF_INDENT,LVITEM,0,"UInt")                 ;-- mask
    NumPut(p_Item,     LVITEM,4,"Int")                  ;-- iItem

    ;-- LVM_GETITEM message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_GETITEMW:LVM_GETITEMA
        ,0
        ,&LVITEM
        ,,ahk_id %hLV%

    Return ErrorLevel ? NumGet(LVITEM,(A_PtrSize=8) ? 48:36,"Int"):-1
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets the bounding rectangle for all or part of a subitem in the
;   current view of a specified ListView control.
;-- Requirement: Windows Vista+
;-- ##### Not sure of value.  Might be useful if the item is in a group.
LVM_GetItemIndexRECT()
    {
    Static LVM_GETITEMINDEXRECT:=0x10D1                 ;-- LVM_FIRST + 209
    }


;------------------------------
;
; Function: LVM_GetItemPosition
;
; Description:
;
;   Gets the position of a ListView item.
;
; Parameters:
;
;   p_Item - Zero-based index of the item.
;
;   X, Y - Output variables that contain the item's X/Y coordinates. [Optional]
;
; Returns:
;
;   The address of a POINT structure with the coordinates of the item's
;   upper-left corner (in view coordinates) if successful, otherwise FALSE.
;
;   If defined, the X and Y output variables are updated to contain the item's
;   coordinates.  If the request is unsuccessful, the X, and Y variables are set
;   to 0xFFFFFFFF.
;
; Remarks:
;
;   The contents of the function's POINT structure are only valid until the
;   function is called again.  If needed, copy the POINT structure to a
;   permanent variable.  For example:
;
;       (start code)
;       pPOINT:=LVM_GetItemPosition(...
;           ;-- Function returns address to a temporary POINT structure
;
;       ;-- Create new permanent POINT structure
;       VarSetCapacity(NewPOINT,8)
;           
;       ;-- Copy the contents of the temporary POINT structure
;       ;   to the new POINT structure
;       NumPut(NumGet(pPOINT+0,0,"Int"),NewPOINT,0,"Int")   ;-- x
;       NumPut(NumGet(pPOINT+0,4,"Int"),NewPOINT,4,"Int")   ;-- y
;       (end)
;
; Observations:
;
; * If the p_Item parameter contains a possible but invalid item index (i.e. 
;   p_Item > MaximumItemIndex):
;
;     * For the Icon, Small Icon, and Tile view, the LVM_GETITEMPOSITION message
;       will return FALSE.
;
;     * For the Report and List view, the LVM_GETITEMPOSITION message will
;       return the item's projected coordinates.
;
;-------------------------------------------------------------------------------
LVM_GetItemPosition(hLV,p_Item,ByRef X="", ByRef Y="")
    {
    Static Dummy1549
          ,POINT

          ;-- Message
          ,LVM_GETITEMPOSITION:=0x1010                  ;-- LVM_FIRST + 16

    ;-- Get item position
    VarSetCapacity(POINT,8,0)
    SendMessage LVM_GETITEMPOSITION,p_Item,&POINT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        X:=NumGet(POINT,0,"Int")
        Y:=NumGet(POINT,4,"Int")
        Return &POINT
        }
     else
        {
        X:=Y:=0xFFFFFFFF
        Return False
        }
    }


/*
    ##### It's been a while: Does setting all return values to 0xFFFFFFFF on
    failure provide any value?  Need to double check.
*/
;-----------------------------
;
; Function: LVM_GetItemRECT
;
; Description:
;
;   Gets the bounding rectangle for all or part of an item in the current view.
;
; Parameters:
;
;   p_Item - Zero-based index of the item.
;
;   p_Flag - Flag value.  Indicates the portion of the item from which to
;       retrieve the bounding rectangle.  It must be one of the following
;       values:
;
;       (start code)
;       Name                Value   Meaning
;       ----                -----   -------
;       LVIR_BOUNDS         0x0     Returns the bounding rectangle of the entire
;                                   item, including the icon and label.  This
;                                   flag is the default.
;
;       LVIR_ICON           0x1     Returns the bounding rectangle of the icon
;                                   or small icon.
;
;       LVIR_LABEL          0x2     Returns the bounding rectangle of the item
;                                   text.
;
;       LVIR_SELECTBOUNDS   0x3     Returns the union of the LVIR_ICON and
;                                   LVIR_LABEL rectangles, but excludes columns
;                                   in the Report view.
;       (end)
;
;   r_Left..r_Bottom - Output variables. [Optional]
;
; Returns:
;
;   The address of a RECT structure that contains the requested bounding
;   rectangle of the item if successful, otherwise FALSE.
;
;   If defined, the output variables (r_Left..r_Bottom) are updated to contain
;   the requested bounding rectangle values.  If the request is not successful,
;   all output variables are set to 0xFFFFFFFF.
;
; Remarks:
;
;   The contents of the function's RECT structure are only valid until the
;   function is called again.  If needed, copy the RECT structure to a permanent
;   variable. For example:
;
;       (start code)
;       pRECT:=LVM_GetItemRECT(...
;           ;-- Function returns address to a temporary RECT structure
;
;       ;-- Create new permanent RECT structure
;       VarSetCapacity(NewRECT,16)
;
;       ;-- Copy to new variable
;       PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"   ;-- Workaround for AHK Basic
;       DllCall("CopyRect",PtrType,&NewRECT,PtrType,pRECT)
;       (end)
;
;-------------------------------------------------------------------------------
LVM_GetItemRECT(hLV,p_Item,p_Flag=0x0,ByRef r_Left="", ByRef r_Top="", ByRef r_Right="", ByRef r_Bottom="")
    {
    Static Dummy3643
          ,RECT

          ;-- Item RECT flags 
          ,LVIR_BOUNDS      :=0x0
          ,LVIR_ICON        :=0x1
          ,LVIR_LABEL       :=0x2
          ,LVIR_SELECTBOUNDS:=0x3

          ;-- Message
          ,LVM_GETITEMRECT  :=0x100E                    ;-- LVM_FIRST + 14

    ;-- Define/Populate RECT structure
    VarSetCapacity(RECT,16,0)
    NumPut(p_Flag,RECT,0,"Int")                         ;-- left

    ;-- LVM_GETITEMRECT message (returns TRUE if successful)
    SendMessage LVM_GETITEMRECT,p_Item,&RECT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        r_Left  :=NumGet(RECT,0,"Int")
        r_Top   :=NumGet(RECT,4,"Int")
        r_Right :=NumGet(RECT,8,"Int")
        r_Bottom:=NumGet(RECT,12,"Int")
        Return &RECT
        }
     else
        {
        r_Left:=r_Top:=r_Right:=r_Bottom:=0xFFFFFFFF
        Return False
        }
    }


;--- ##### Under construction
;--- ##### Under construction
;--- ##### Under construction
;--- ##### Under construction
;--- ##### Under construction
LVM_GetItemHeight(hLV,p_Item)
    {
    Static Dummy7967

          ;-- Item RECT flags
          ,LVIR_BOUNDS      :=0x0
          ,LVIR_ICON        :=0x1
          ,LVIR_LABEL       :=0x2
          ,LVIR_SELECTBOUNDS:=0x3

    if LVM_GetItemRECT(hLV,p_Item,LVIR_BOUNDS,l_Left,l_Top,l_Right,l_Bottom)
        Return l_Bottom-l_Top

    Return False
    }


;------------------------------
;
; Function: LVM_GetItemSpacing
;
; Description:
;
;   Determines the spacing between items in the Icon or Small Icon view.
;
; Parameters:
;
;   p_SmallIconView - View for which to retrieve the item spacing. [Optional]
;       Set to TRUE for the Small Icon view, or FALSE (the default) for the Icon
;       view.
;
;   r_XSpacing, r_YSpacing - Output variables. [Optional]
;
; Returns:
;
;   A unsigned integer that contains the the amount of spacing between items.
;   The horizontal spacing is contained in the LOWORD and the vertical spacing
;   is contained in the HIWORD.  To extract these values from the return value,
;   use the following logic:
;
;       (start code)
;       RC:=LVM_GetItemSpacing(hLV,...)
;       XSpacing:=RC & 0xFFFF   ;-- LOWORD
;       YSpacing:=RC >> 16      ;-- HIWORD
;       (end)
;
;   If the output variables are defined (r_XSpacing and r_YSpacing), the
;   horizontal and vertical spacing values are returned in these variables.
;
;-------------------------------------------------------------------------------
LVM_GetItemSpacing(hLV,p_SmallIconView=False,ByRef r_XSpacing="",ByRef r_YSpacing="")
    {
    Static LVM_GETITEMSPACING:=0x1033                   ;-- LVM_FIRST + 51

    ;-- Get item spacing
    SendMessage LVM_GETITEMSPACING,p_SmallIconView,0,,ahk_id %hLV%

    ;-- Extract values (UShort) and assign to output variables
    r_XSpacing:=ErrorLevel&0xFFFF ;-- LOWORD
    r_YSpacing:=ErrorLevel>>16    ;-- HIWORD
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_GetItemState
;
; Description:
;
;   Gets the state of a ListView item.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_State - State information to retrieve.  For a list of possible state
;       values, see the list of static variables within the function.  For
;       additional information, see the LVM_GETITEMSTATE message documentation
;       on msdn.
;
; Returns:
;
;   The current state for the specified item.  The only valid bits in the return
;   value are those that correspond to the bits set in the p_State parameter.
;
;-------------------------------------------------------------------------------
LVM_GetItemState(hLV,p_Item,p_State)
    {
    Static Dummy4832

          ;-- Item state values
          ,LVIS_FOCUSED       :=0x1
          ,LVIS_SELECTED      :=0x2
          ,LVIS_CUT           :=0x4
          ,LVIS_DROPHILITED   :=0x8
          ,LVIS_OVERLAYMASK   :=0xF00
          ,LVIS_UNCHECKED     :=0x1000
          ,LVIS_CHECKED       :=0x2000
          ,LVIS_STATEIMAGEMASK:=0xF000

          ;-- Message
          ,LVM_GETITEMSTATE   :=0x102C                  ;-- LVM_FIRST + 44

    SendMessage LVM_GETITEMSTATE,p_Item,p_State,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_GetItemText
;
; Description:
;
;   Gets the text of a ListView item or subitem.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Column - Zero-based column index.
;
; Returns:
;
;   Text from the specified item/column.
;
; Remarks:
;
;   ErrorLevel is set to the number of characters returned.
;
;-------------------------------------------------------------------------------
LVM_GetItemText(hLV,p_Item,p_Column=0,p_MaxTCHARs=32768)
    {
    Static Dummy5384
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVITEM

          ;-- LVITEM flags
          ,LVIF_TEXT       :=0x1

          ;-- Messages
          ,LVM_GETITEMTEXTA:=0x102D                     ;-- LVM_FIRST + 45
          ,LVM_GETITEMTEXTW:=0x1073                     ;-- LVM_FIRST + 115

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM Structure
    VarSetCapacity(l_Text,A_IsUnicode ? p_MaxTCHARs*2:p_MaxTCHARs,0)
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_TEXT,  LVITEM,0,"UInt")                 ;-- mask
    NumPut(p_Item,     LVITEM,4,"Int")                  ;-- iItem
    NumPut(p_Column,   LVITEM,8,"Int")                  ;-- iSubItem
    NumPut(&l_Text,    LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
        ;-- pszText
    NumPut(p_MaxTCHARs,LVITEM,(A_PtrSize=8) ? 32:24,"Int")
        ;-- cchTextMax.  Note: This contains the number of TCHARs in the buffer
        ;   pointed to by pszText.

    ;-- Collect text
    SendMessage
        ,% A_IsUnicode ? LVM_GETITEMTEXTW:LVM_GETITEMTEXTA
        ,p_Item
        ,&LVITEM
        ,,ahk_id %hLV%

    VarSetCapacity(l_Text,-1)
    Return l_Text
    }


;-----------------------------
;
; Function: LVM_GetLast
;
; Description:
;
;   Gets the last checked, cut, drop highlighted, or selected item.
;
; Parameters:
;
;   p_Option - [Optional]  Set to blank/null (the default), "Checked", "Cut",
;       "DropHilited", or "Selected".
;
; Returns:
;
;   The return value depends on the value of the p_Option parameter.  The
;   following values are returned:
;
;       (start code)
;       p_Option        Returns
;       --------        -------
;       {blank/null}    The last selected item
;       Checked         The last checked item
;       Cut             The last item marked for a cut-and-paste operation
;       DropHilited     The last drop highlighted item
;       Selected        The last selected item
;       (end)
;
; Calls To Other Functions:
;
; * <LVM_GetItemCount>
; * <LVM_GetNextItem>
; * <LVM_GetSelectedCount>
;
; Remarks:
;
; * "Focus" is not included as an option because only one item can have focus.
;   Use <LVM_GetNext> to find the item that has focus.
;
; * "Visible" is not included as an option because there are additional
;   parameters that are needed that are not appropriate for this function.  Use
;   <LVM_GetLastVisibleItem> instead.
;
; * The "Checked" option should only be used on ListView controls that have the
;   LVS_EX_CHECKBOXES style.
;
;-------------------------------------------------------------------------------
LVM_GetLast(hLV,p_Option="")
    {
    Static Dummy3789

          ;-- State flags
          ,LVIS_CHECKED    :=0x2000

          ;-- Next flags
          ,LVNI_SELECTED   :=0x2
          ,LVNI_CUT        :=0x4
          ,LVNI_DROPHILITED:=0x8

          ;-- Messages
          ,LVM_GETITEMSTATE:=0x102C                     ;-- LVM_FIRST + 44

    ;-- Intialize
    l_ItemCount:=LVM_GetItemCount(hLV)
    StringUpper p_Option,p_Option,T  ;-- Just in case StringCaseSense is On

    ;-- Identify Cut, DropHilited, or Selected
    l_LVNIFlag:=""
    if (StrLen(p_Option)=0 or SubStr(p_Option,1,1)="S")
        l_LVNIFlag:=LVNI_SELECTED
     else
        if (SubStr(p_Option,1,3)="Cut")
            l_LVNIFlag:=LVNI_CUT
         else
            if (SubStr(p_Option,1,3)="Dro")
                l_LVNIFlag:=LVNI_DROPHILITED

    ;-- Process Cut, DropHilited, or Selected
    if l_LVNIFlag
        {
        ;-- Find first.  Bounce if nothing found
        l_FirstFlaggedItem:=LVM_GetNextItem(hLV,-1,l_LVNIFlag)
        if (l_FirstFlaggedItem=-1)
            Return -1

        ;-- Initialize for search
        l_MinItem:=l_FirstFlaggedItem
        l_MaxItem:=l_ItemCount-1

        ;-- Find last Cut, DropHilited, or Selected item
        Loop
            {
            if (l_MinItem=l_MaxItem)
                Return l_MaxItem

            ;-- Calculate next search position
            l_NextStartItem:=l_MinItem+Round((l_MaxItem-l_MinItem)/2)-1

            ;-- Find next
            l_NextFlaggedItem:=LVM_GetNextItem(hLV,l_NextStartItem,l_LVNIFlag)
            if (l_NextFlaggedItem>-1)
                {
                if (l_NextFlaggedItem=l_MaxItem)
                    Return l_NextFlaggedItem

                l_MinItem:=l_NextFlaggedItem
                }
             else
                l_MaxItem:=l_NextStartItem
            }
        }

    ;-- "C", "Check", "Checked", etc.
    if (SubStr(p_Option,1,1)="C")
        {
        l_Item:=l_ItemCount
        Loop %l_ItemCount%
            {
            l_Item--
            SendMessage LVM_GETITEMSTATE,l_Item,LVIS_CHECKED,,ahk_id %hLV%
            if ErrorLevel
                Return l_Item
            }

        ;-- Nothing checked
        Return -1
        }

    ;-- Anything else...
    Return -1
    }


;-- ##### Any need for rightmost non-hidden column?
;-----------------------------
;
; Function: LVM_GetLastColumn
;
; Description:
;
;   Gets the last ordered, hidden, or visible column.
;
; Parameters:
;
;   p_Option - [Optional] Set to one of the following values:
;
;       (start code)
;       Value       Description/Comments
;       -----       --------------------
;       blank/null  The rightmost column in the ListView control.  The column
;                   may or may not be hidden.
;
;       Hidden      The rightmost column that is hidden (width=0).
;
;       Visible     The rightmost visible column in the ListView control.
;                   "Visible" in this case means that the column is not hidden
;                   (width>0) _and_ the column is visible in the ListView
;                   control (at least 1 pixel).
;       (end)
;
; Returns:
;
;   The return value depends on the value of the p_Option parameter.  The
;   following values are returned:
;
;       (start code)
;       p_Option        Returns
;       --------        -------
;       {blank/null}    The rightmost column or -1 if there are no columns.
;
;       Hidden          The rightmost hidden column or -1 if there are no
;                       hidden columns.
;
;       Visible         The rightmost visible column or -1 if there are no
;                       items or no visible columns.
;       (end)
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
; * <LVM_GetColumnOrder>
; * <LVM_GetColumnWidth>
; * <LVM_IsVScrollBarVisible>
; * <LVM_SubItemHitTest>
;
; Remarks:
;
;   This function was designed for use on a ListView control in the "Report"
;   view.  Some of the returned values may be unpredictable if using other 
;   view styles.
;
;-------------------------------------------------------------------------------
LVM_GetLastColumn(hLV,p_Option="")
    {
    ;-- Bounce if there are no columns
    if not LVM_GetColumnCount(hLV)
        Return -1
        
    ;[=============]
    ;[  Intialize  ]
    ;[=============]
    StringUpper p_Option,p_Option,T  ;-- Just in case StringCaseSense is On

    ;-- Get all columns in the order they are displayed
    l_ColumnOrder:=LVM_GetColumnOrder(hLV)

    ;-- Reverse the order of the columns
    l_RColumnOrder:=""
    Loop Parse,l_ColumnOrder,`,
        l_RColumnOrder:=A_LoopField . (StrLen(l_RColumnOrder) ? ",":"") . l_RColumnOrder

    ;[===========]
    ;[  Process  ]
    ;[===========]
    ;-- Rightmost column
    if p_Option is Space
        {
        Loop Parse,l_RColumnOrder,`,
            Return A_LoopField

        Return -1  ;-- Fail-safe
        }

    ;-- Rightmost hidden column
    if (p_Option="Hidden")
        {
        ;-- Return rightmost hidden column
        Loop Parse,l_RColumnOrder,`,
            if not LVM_GetColumnWidth(hLV,A_LoopField)
                Return A_LoopField

        ;-- No hidden columns
        Return -1
        }

    ;-- Rightmost visible column
    if (p_Option="Visible")
        {
        ;-- Get the width of the ListView control
        ControlGetPos,,,l_LVWidth,,,ahk_id %hLV%
    
        ;-- Adjust the width to compensate for the control borders (2 pixels)
        ;   and a column border (2 pixels).
        l_LVWidth-=4
    
        ;-- If needed, adjust the width to compensate for the vertical scroll
        ;   bar.
        if LVM_IsVScrollBarVisible(hLV)
            {
            SysGet CXVSCROLL,2
                ;-- Width of a vertical scroll bar, in pixels
    
            l_LVWidth-=CXVSCROLL
            }
    
        ;-- If found, return the column that is at the right edge of the control
        LVM_SubItemHitTest(hLV,l_LVWidth-1,0,l_HitFlags,Dummy,l_LastColumn)
        if (l_LastColumn>-1)
            Return l_LastColumn
    
        ;-- Return the rightmost non-hidden column
        Loop Parse,l_RColumnOrder,`,
            if LVM_GetColumnWidth(hLV,A_LoopField)
                Return A_LoopField
    
        ;-- All columns hidden
        Return -1
        }

    ;-- Anything else...
    Return -1
    }


;-----------------------------
;
; Function: LVM_GetLastVisibleItem
;
; Description:
;
;   Gets the last visible item on a ListView control.
;
; Parameters:
;
;   p_PartialOK - Set to FALSE (the default) to return the last fully visible
;       item.  Set to TRUE to return the last visible item, even if it is only
;       partially visible.  See the *Remarks* and the *Observations* sections
;       for more information.
;
; Returns one of the following values:
;
;   1) The last visible item index.
;   2) The first visible item index if less than one item is showing.
;   3) Zero (0) if there are no items (the same as <LVM_GetTopIndex>).
;
; Requirements:
;
;   Windows XP+ (LVM_ISITEMVISIBLE message)
;
; Calls To Other Functions:
;
; * <LVM_GetCountPerPage>
; * <LVM_GetItemCount>
; * <LVM_GetTopIndex>
;
; Remarks:
;
; * Important: Results are only reliable while in the Report view.
;
; * To ensure that that the function works under most circumstances, the
;   p_PartialOK parameter is only considered if the ListView control is showing
;   more than 1 item.
;
; * Hint: If using this function to collect a range of items to redraw, set
;   the p_PartialOK parameter to TRUE.
;
;-------------------------------------------------------------------------------
;-- ##### Under construction.  NTS: Don't optimize until all expected values
;   are returned.

/*
#####
 *  Function does not provide much value for the Icon, Small Icon, or Tile view
    -- always returns the last item.

 *  "List" view: if p_PartialOK=False, return value is accurate.  However,
    if p_PartialOK=True and partial items are shown then the return
    value is usually wrong.
#####
*/
LVM_GetLastVisibleItem(hLV,p_PartialOK=False)
    {
    Static LVM_ISITEMVISIBLE:=0x10B6                    ;-- LVM_FIRST + 182

    ;-- Initialize
    l_FirstVisibleItem:=LVM_GetTopIndex(hLV)
    l_ItemCount       :=LVM_GetItemCount(hLV)
    l_CountPerPage    :=LVM_GetCountPerPage(hLV)

    ;-- No items or the ListView control is showing less than one item
    if (l_ItemCount=0 or l_CountPerPage<1)
        Return l_FirstVisibleItem

    ;-- Last item in the ListView control is fully visible
    l_LastItem       :=l_ItemCount-1
    l_LastVisibleItem:=l_FirstVisibleItem+l_CountPerPage-1
    if (l_LastVisibleItem>l_LastItem)
        Return l_LastItem

    if p_PartialOK
        {
        ;-- Check to see if there is a partially visible item at the bottom
        SendMessage LVM_ISITEMVISIBLE,l_LastVisibleItem+1,0,,ahk_id %hLV%
        Return ErrorLevel ? l_LastVisibleItem+1:l_LastVisibleItem
        }
     else
        Return l_LastVisibleItem
    }


;------------------------------
;
; Function: LVM_GetNext
;
; Description:
;
;   Searches for a ListView item that has the specified properties and bears the
;   specified relationship to a specified item.
;
; Parameters:
;
;   p_Item - Index of the item to begin the search with, or -1 to find the first
;       item that matches the specified flags.  The specified item itself is
;       excluded from the search.
;
;   p_Option - Valid values include the following:
;
;       (start code)
;       Value           Target
;       -----           -----------
;       Checked         Items that are checked (contain a check mark in the
;                       checkbox).
;
;       Cut             Items marked for a cut-and-paste operation.
;
;       DropHilited     Items highlighted as drag-and-drop targets.
;
;       Focused         The item that has focus.
;
;       Selected        Seleted items.
;
;       Visible         Fully visible items.
;       (end)
;
; Returns:
;
;   The index of the next item if successful, or -1 otherwise.
;
; Calls To Other Functions:
;
; * <LVM_GetItemCount>
; * <LVM_GetNextItem>
; * <LVM_GetNextVisibleItem>
;
; Remarks:
;
; * The "Checked" option (p_Option parameter) should only be used on a ListView
;   control with the LVS_EX_CHECKBOXES extended style.
;
; * For the "Visible" option (p_Parameter), this function uses the default
;   parameters of the <LVM_GetNextVisibleItem>.  For additional flexibility,
;   call <LVM_GetNextVisibleItem> directly.
;
;-------------------------------------------------------------------------------
/*
 ##### NTS: The visible option has built-in support in Vista+ -
 LVNI_VISIBLEONLY.  Question: Does LVNI_VISIBLEONLY include partially visible
 items?
*/
LVM_GetNext(hLV,p_Item=-1,p_Option="")
    {
    Static Dummy5764

          ;-- State flags
          ,LVIS_CHECKED      :=0x2000

          ;-- Next item flags
          ,LVNI_ALL          :=0x0
          ,LVNI_FOCUSED      :=0x1
          ,LVNI_SELECTED     :=0x2
          ,LVNI_BELOW        :=0x200
          ,LVNI_CUT          :=0x4
          ,LVNI_DROPHILITED  :=0x8
          ,LVNI_STATEMASK    :=0xF      ;-- Windows Vista+
          ,LVNI_VISIBLEORDER :=0x10     ;-- Windows Vista+
          ,LVNI_PREVIOUS     :=0x20     ;-- Windows Vista+
          ,LVNI_VISIBLEONLY  :=0x40     ;-- Windows Vista+
          ,LVNI_SAMEGROUPONLY:=0x80     ;-- Windows Vista+
          ,LVNI_ABOVE        :=0x100
          ,LVNI_TOLEFT       :=0x400
          ,LVNI_TORIGHT      :=0x800
          ,LVNI_DIRECTIONMASK:=0xF00    ;-- Windows Vista+
            ;-- A directional flag mask with value as follows:
            ;       LVNI_ABOVE | LVNI_BELOW | LVNI_TOLEFT | LVNI_TORIGHT

          ;-- Message
          ,LVM_GETITEMSTATE  :=0x102C   ;-- LVM_FIRST + 44

    ;-- Initialize
    StringUpper p_Option,p_Option,T  ;-- Just in case StringCaseSense is On

    ;-- Null (the default), "S", "Select", "Selected", etc.
    if (StrLen(p_Option)=0 or SubStr(p_Option,1,1)="S")
        Return LVM_GetNextItem(hLV,p_Item,LVNI_SELECTED)

    ;-- "Cut"
    if (p_Option="Cut")
        Return LVM_GetNextItem(hLV,p_Item,LVNI_CUT)

    ;-- "C", "Check", "Checked", etc.
    if (SubStr(p_Option,1,1)="C")
        {
        l_Item   :=p_Item+1
        l_MaxItem:=LVM_GetItemCount(hLV)-1
        While (l_Item<=l_MaxItem)
            {
            SendMessage LVM_GETITEMSTATE,l_Item,LVIS_CHECKED,,ahk_id %hLV%
            if ErrorLevel
                Return l_Item

            l_Item++
            }

        Return -1
        }

    ;-- "D", "Drop", "DropH", "Drophilited", etc.
    if (SubStr(p_Option,1,1)="D")
        Return LVM_GetNextItem(hLV,p_Item,LVNI_DROPHILITED)

    ;-- "F", "Focus", "Focused", etc.
    if (SubStr(p_Option,1,1)="F")
        Return LVM_GetNextItem(hLV,p_Item,LVNI_FOCUSED)

    ;-- "V", "Vis", "Visible", etc.
    if (SubStr(p_Option,1,1)="V")
        Return LVM_GetNextVisibleItem(hLV,p_Item)

    ;-- Anything else...
    Return -1
    }


;------------------------------
;
; Function: LVM_GetNextColumn
;
; Description:
;
;   Using the current left-to-right order of columns in a ListView control, gets
;       the column index that follows the specified column index.
;
; Parameters:
;
;   p_Column - Index of the column to start with or -1 to get the first
;       (leftmost) column index.
;
; Returns:
;
;   If a valid column index is specified, the column index that follows the
;   specified index is returned.
;
;   if -1 is specified, the first column in the current left-to-right order of
;   columns in the ListView control is returned.
;
;   If there was an error or if no columns follow the specified index, -1 is
;   returned.
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
;
;-------------------------------------------------------------------------------
LVM_GetNextColumn(hLV,p_Column=-1)
    {
    Static LVM_GETCOLUMNORDERARRAY:=0x103B              ;-- LVM_FIRST + 59

    ;-- Get the number of columns
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Define and populate column array
    VarSetCapacity(iArray,l_ColumnCount*4,0)
    SendMessage LVM_GETCOLUMNORDERARRAY,l_ColumnCount,&iArray,,ahk_id %hLV%

    ;-- Looking for the first (leftmost) column?
    if (p_Column=-1)
        Return NumGet(iArray,0,"Int")

    ;-- Find the next column
    l_Next:=False
    Loop %l_ColumnCount%
        {
        l_Column:=NumGet(iArray,(A_Index-1)*4,"Int")
        if l_Next
            Return l_Column
         else
            if (l_Column=p_Column)
                l_Next:=True
        }

    Return -1
    }


;------------------------------
;
; Function: LVM_GetNextItem
;
; Description:
;
;   Searches for a ListView item that has the specified properties and bears the
;   specified relationship to a specified item.
;
; Parameters:
;
;   p_Item - Index of the item to begin the search with, or -1 to find the first
;       item that matches the specified flags.  The specified item itself is
;       excluded from the search.
;
;   p_Flags - Direction and state flags.  The default is 0 (LVNI_ALL).
;
; Returns:
;
;   The index of the next item if successful, or -1 otherwise.
;
; Remarks:
;
;   This function is significantly more powerful than <LVM_GetNext> but all
;   flags must be specified, i.e. no hand holding.  This function is useful when
;   searching for flags that are not supported by the LVM_GetNext function
;   (there are a lot) or when searching for a combination of flags. (Ex:
;   selected and focused).
;
;-------------------------------------------------------------------------------
LVM_GetNextItem(hLV,p_Item=-1,p_Flags=0)
    {
    Static Dummy4962

          ;-- Next item flags
          ,LVNI_ALL          :=0x0
          ,LVNI_FOCUSED      :=0x1
          ,LVNI_SELECTED     :=0x2
          ,LVNI_BELOW        :=0x200
          ,LVNI_CUT          :=0x4
          ,LVNI_DROPHILITED  :=0x8
          ,LVNI_STATEMASK    :=0xF      ;-- Windows Vista+
          ,LVNI_VISIBLEORDER :=0x10     ;-- Windows Vista+
          ,LVNI_PREVIOUS     :=0x20     ;-- Windows Vista+
          ,LVNI_VISIBLEONLY  :=0x40     ;-- Windows Vista+
          ,LVNI_SAMEGROUPONLY:=0x80     ;-- Windows Vista+
          ,LVNI_ABOVE        :=0x100
          ,LVNI_TOLEFT       :=0x400
          ,LVNI_TORIGHT      :=0x800
          ,LVNI_DIRECTIONMASK:=0xF00     ;-- Windows Vista+
            ;-- A directional flag mask with value as follows:
            ;       LVNI_ABOVE | LVNI_BELOW | LVNI_TOLEFT | LVNI_TORIGHT

          ;-- Messages
          ,LVM_GETNEXTITEM   :=0x100C                   ;-- LVM_FIRST + 12

    SendMessage LVM_GETNEXTITEM,p_Item,p_Flags,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-- Description: Gets the index of the item in a particular ListView control
;   that has the specified properties and relationship to another specific item.
;-- Requirement: Windows Vista+
LVM_GETNEXTITEMINDEX()
    {}


;------------------------------
;
; Function: LVM_GetNextVisibleItem
;
; Description:
;
;   If visible, gets the item index that follows the specified item.
;
; Parameters:
;
;   p_Item - Index of the item to begin the search with, or -1 to find the first
;       visible item.  The specified item itself is excluded from the search.
;
;   p_PartialOK - Set to FALSE (the default) to only search for fully visible
;       items.  Set to TRUE to search for all visible items, even if only
;       partially visible.
;
; Returns:
;
;   The index of the next visible item if successful, or -1 otherwise.
;
; Calls To Other Functions:
;
; * <LVM_GetCountPerPage>
; * <LVM_GetItemCount>
; * <LVM_GetLastVisibleItem>
; * <LVM_GetTopIndex>
;
;-------------------------------------------------------------------------------
LVM_GetNextVisibleItem(hLV,p_Item=-1,p_PartialOK=False)
    {
    ;-- Any items?
    if not LVM_GetItemCount(hLV)
        Return -1

    ;-- p_PartialOK=False and the count-per-page is less than 1.  Return -1.
    if not p_PartialOK and (LVM_GetCountPerPage(hLV)<1)
        Return -1

    ;-- Before the first visible item.  Return the first visible item.
    l_FirstVisibleItem:=LVM_GetTopIndex(hLV)
    if (p_Item<l_FirstVisibleItem)
        Return l_FirstVisibleItem

    ;-- At the last visible item or beyond.  Return -1.
    l_LastVisibleItem:=LVM_GetLastVisibleItem(hLV,p_PartialOK)
    if (p_Item>=l_LastVisibleItem)
        Return -1

    ;-- Within the visible list of items.  Return the next item.
    Return p_Item+1
    }


;------------------------------
;
; Function: LVM_GetOrigin
;
; Description:
;
;   Gets the current view origin for a ListView control.
;
; Parameters:
;
;   X, Y - Output variables that contain the view origin. [Optional]
;
; Returns:
;
;   The address of a POINT structure if successful, otherwise FALSE.  If
;   defined, the output variables (X and Y) are updated with the view origin
;   coordinates. 
;
; Remarks:
;
; * What is the view origin? (extracted from msdn):  In the Icon or Small Icon
;   view, the current scroll position is defined by the view origin.  The view
;   origin is the set of coordinates, relative to the visible area of the
;   ListView control, that correspond to the view coordinates (0,0).
;
; * The LVM_GETORIGIN message should only used in the Icon or Small Iconview; it
;   returns an error (FALSE) in the List or Report view.
;
; Observations:
;
;   This message appears to also work in the Tile view.
;
;-------------------------------------------------------------------------------
LVM_GetOrigin(hLV,ByRef X="",ByRef Y="")
    {
    Static Dummy8588
          ,POINT

          ;-- Message
          ,LVM_GETORIGIN:=0x1029                        ;-- LVM_FIRST + 41

    ;-- Get origin
    VarSetCapacity(POINT,8,0)
    SendMessage LVM_GETORIGIN,0,&POINT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        X:=NumGet(POINT,0,"Int")
        Y:=NumGet(POINT,4,"Int")
        Return &POINT
        }
     else
        {
        X:=Y:=0xFFFFFFFF
        Return False
        }
    }


;-----------------------------
;
; Function: LVM_GetOutlineColor
;
; Description:
;
;   Gets the color of the icon border.
;
; Parameters:
;
;   p_Convert2RGB - If TRUE (the default), the color is converted from BGR
;        format to RGB format before it is returned.
;
; Returns:
;
;   The current border color.  Possible values include 0xFF000000 (CLR_DEFAULT)
;   and 0xFFFFFFFF (CLR_NONE) (rare).
;
; Requirement:
;
;   Windows XP+
;
; Remarks:
;
; * The icon border feature is only enabled if the LVS_EX_BORDERSELECT extended
;   window style is set.
;
; * The icon border is only visible if the ListView control is in the Icon view.
;
;-------------------------------------------------------------------------------
LVM_GetOutlineColor(hLV,p_Convert2RGB=True)
    {
    Static Dummy0790

          ;-- Color constants
          ,CLR_DEFAULT:=0xFF000000
          ,CLR_NONE   :=0xFFFFFFFF

          ;-- Message
          ,LVM_GETOUTLINECOLOR:=0x10B0                  ;-- LVM_FIRST + 176

    SendMessage LVM_GETOUTLINECOLOR,0,0,,ahk_id %hLV%
    if not p_Convert2RGB or (ErrorLevel>0xFFFFFF)
        Return ErrorLevel
     else
        ;-- Convert to RGB
        Return ((ErrorLevel&0xFF)<<16)
             +  (ErrorLevel&0xFF00)
             + ((ErrorLevel>>16)&0xFF)
    }


;------------------------------
;
; Function: LVM_GetParent
;
; Description:
;
;   Returns the handle to the ListView control's parent window.
;
;-------------------------------------------------------------------------------
LVM_GetParent(hLV)
    {
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    Return DllCall("GetParent"
        ,PtrType,hLV                                    ;-- hWnd
        ,PtrType)                                       ;-- Return type
    }


;------------------------------
;
; Function: LVM_GetPOINTValues
;
; Description:
;
;   Get the individual values of a POINT structure.
;
; Parameters:
;
;   pRECT - Address to a POINT structure.
;
;   X, Y - Output variables. [Optional]
;
; Returns:
;
;   A comma (",") delimited list of POINT values in "X,Y" format.
;
;   If defined, the X, and Y output variables are updated with the POINT values.
;
;-------------------------------------------------------------------------------
LVM_GetPOINTValues(pPOINT,ByRef X="",ByRef Y="")
    {
    X:=NumGet(pPOINT+0,0,"Int")
    Y:=NumGet(pPOINT+0,4,"Int")
    Return X . "," . Y
    }


;------------------------------
;
; Function: LVM_GetPos
;
; Description:
;
;   Gets the position and size of the ListView control.  See the *Remarks*
;   section for more information.
;
; Parameters:
;
;   X, Y, W, H - Output variables. [Optional]  If defined, these variables
;       contain the coordinates of the ListView control relative to the
;       client-area of the parent window (X and Y), and the width and height of
;       the ListView control (W and H).
;
; Calls To Other Functions:
;
; * <LVM_GetParent>
;
; Remarks:
;
; * This function returns the same values as the *GUIControlGet,OutputVar,Pos*
;   command and can be used when the
;   *<GUIControlGet at http://www.autohotkey.com/docs/commands/GuiControlGet.htm>*
;   command is not available (non-AutoHotkey GUI, GUI number unknown, multiple
;   ListView controls, etc.).
;
; * If only interested in the W (Width) and/or H (Height) values, the
;   AutoHotkey
;   *<ControlGetPos at http://www.autohotkey.com/docs/commands/ControlGetPos.htm>*
;   or
;   *<WinGetPos at http://www.autohotkey.com/docs/commands/WinGetPos.htm>*
;   commands can be used instead.
;
; * Hint: The built-in AutoHotkey
;   *<GUIControlGet at http://www.autohotkey.com/docs/commands/GuiControlGet.htm>*,
;   *<ControlGetPos at http://www.autohotkey.com/docs/commands/ControlGetPos.htm>*,
;   and
;   *<WinGetPos at http://www.autohotkey.com/docs/commands/WinGetPos.htm>*
;   commands are more efficient than this function and should be used whenever
;   possible.
;
;-------------------------------------------------------------------------------
LVM_GetPos(hLV,ByRef X="",ByRef Y="",ByRef Width="",ByRef Height="")
    {
    ;-- Initialize
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    VarSetCapacity(RECT,16,0)

    ;-- Get the dimensions of the bounding rectangle of the ListView control.
    ;   Note: The values returned are in screen coordinates.
    DllCall("GetWindowRect",PtrType,hLV,PtrType,&RECT)
    Width :=NumGet(RECT,8,"Int")-NumGet(RECT,0,"Int")   ;-- Width=right-left
    Height:=NumGet(RECT,12,"Int")-NumGet(RECT,4,"Int")  ;-- Height=bottom-top

    ;-- Convert the screen coordinates to client-area coordinates.  Note: The
    ;   API reads/updates the first 8-bytes of the RECT structure.
    DllCall("ScreenToClient",PtrType,LVM_GetParent(hLV),PtrType,&RECT)
    X:=NumGet(RECT,0,"Int")                             ;-- left
    Y:=NumGet(RECT,4,"Int")                             ;-- top
    }


;------------------------------
;
; Function: LVM_GetPrecedingColumn
;
; Description:
;
;   Using the current left-to-right order of columns in a ListView control, gets
;       the column index that precedes the specified column index.
;
; Parameters:
;
;   p_Column - Index of the column to start with or -1 to get the last
;       (rightmost) column index.
;
; Returns:
;
;   If a valid column index is specified, the column index that precedes the
;   specified index is returned.
;
;   if -1 is specified, the last column in the current left-to-right order of
;   columns in the ListView control is returned.
;
;   If there was an error or if no columns precede the specified index, -1 is
;   returned.
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
;
;-------------------------------------------------------------------------------
LVM_GetPrecedingColumn(hLV,p_Column=-1)
    {
    Static LVM_GETCOLUMNORDERARRAY:=0x103B              ;-- LVM_FIRST + 59

    ;-- Get the number of columns
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Define and populate the column order array
    VarSetCapacity(iArray,l_ColumnCount*4,0)
    SendMessage LVM_GETCOLUMNORDERARRAY,l_ColumnCount,&iArray,,ahk_id %hLV%

    ;-- If requested, return the last column
    if (p_Column=-1)
        Return NumGet(iArray,(l_ColumnCount-1)*4,"Int")

    ;-- Find and return the preceding column
    l_PrecedingColumn:=-1
    Loop %l_ColumnCount%
        {
        l_Column:=NumGet(iArray,(A_Index-1)*4,"Int")
        if (l_Column=p_Column)
            Return l_PrecedingColumn
         else
            l_PrecedingColumn:=l_Column
        }

     Return -1
    }


;------------------------------
;
; Function: LVM_GetPrecedingVisibleItem
;
; Description:
;
;   If visible, gets the item index that precedes the specified item index.
;
; Parameters:
;
;   p_Item - Index of the item to start with or -1 to get the last visible item
;       index.  The specified item itself is excluded from the search.
;
;   p_PartialOK - Set to FALSE (the default) to only search for fully visible
;       items.  Set to TRUE to search for all visible items, even if only
;       partially visible.
;
; Returns:
;
;   The index of the preceding visible item if successful, or -1 otherwise.
;
; Calls To Other Functions:
;
; * <LVM_GetCountPerPage>
; * <LVM_GetItemCount>
; * <LVM_GetLastVisibleItem>
; * <LVM_GetTopIndex>
;
;-------------------------------------------------------------------------------
LVM_GetPrecedingVisibleItem(hLV,p_Item=-1,p_PartialOK=False)
    {
    ;-- Any items?
    if not LVM_GetItemCount(hLV)
        Return -1

    ;-- p_PartialOK=False and the count-per-page is less than 1.  Return -1.
    if not p_PartialOK and (LVM_GetCountPerPage(hLV)<1)
        Return -1

    ;-- After the last visible item.  Return the last visible item.
    l_LastVisibleItem:=LVM_GetLastVisibleItem(hLV,p_PartialOK)
    if (p_Item<0 or p_Item>l_LastVisibleItem)
        Return l_LastVisibleItem

    ;-- At the first visible item or before.  Return -1.
    if (p_Item<=LVM_GetTopIndex(hLV))
        Return -1

    ;-- Within the visible list of items.  Return the preceding item.
    Return p_Item-1
    }


;------------------------------
;
; Function: LVM_GetRECTValues
;
; Description:
;
;   Get the individual values of a RECT structure.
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
LVM_GetRECTValues(pRECT,ByRef r_Left="",ByRef r_Top="",ByRef r_Right="",ByRef r_Bottom="")
    {
    r_Left  :=NumGet(pRECT+0,0,"Int")
    r_Top   :=NumGet(pRECT+0,4,"Int")
    r_Right :=NumGet(pRECT+0,8,"Int")
    r_Bottom:=NumGet(pRECT+0,12,"Int")
    Return r_Left . "," . r_Top . "," . r_Right . "," . r_Bottom
    }


;-----------------------------
;
; Function: LVM_GetSelectedColumn
;
; Description:
;
;   Gets an integer that specifies the selected column.
;
; Returns:
;
;   The selected column index.
;
; Requirement:
;
;   Windows XP+
;
; Observations:
;
; * Returns -1 if a column has not been selected.
;
; * The LVM_SETSELECTEDCOLUMN message can be set on any column, valid or not.
;   This message will return whatever value was set by the LVM_SETSELECTEDCOLUMN
;   message.
;
;-------------------------------------------------------------------------------
LVM_GetSelectedColumn(hLV)
    {
    Static LVM_GETSELECTEDCOLUMN:=0x10AE                ;-- LVM_FIRST + 174
    SendMessage LVM_GETSELECTEDCOLUMN,0,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-----------------------------
;
; Function: LVM_GetSelectedCount
;
; Description:
;
;   Returns the number of selected items.
;
;-------------------------------------------------------------------------------
LVM_GetSelectedCount(hLV)
    {
    Static LVM_GETSELECTEDCOUNT:=0x1032                 ;-- LVM_FIRST + 50
    SendMessage LVM_GETSELECTEDCOUNT,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- ##### Function does not work (infinite loop) when running on AHK x64.
;       Bug report submitted.  May have to write a workaround (likely) if bug is
;       not fixed.
;------------------------------
;
; Function: LVM_GetSelectedItems
;
; Description:
;
;   Gets the item indexes of all selected items.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   p_Delimiter - Character(s) that will delimit the item indexes. [Optional]
;       The default is a comma (",") character.
;
; Returns:
;
;   A list of all items that are selected or blank/null if there are no selected
;   items.
;
;-------------------------------------------------------------------------------
LVM_GetSelectedItems(hLV,p_Delimiter=",")
    {
    Static Dummy0023
        
          ;-- Next item flags
          ,LVNI_SELECTED  :=0x2

          ;-- Message
          ,LVM_GETNEXTITEM:=0x100C                      ;-- LVM_FIRST + 12

    ;-- Create a list of selected items
    l_Item:=-1
    Loop
        {
        SendMessage LVM_GETNEXTITEM,l_Item,LVNI_SELECTED,,ahk_id %hLV%
        if ((l_Item:=ErrorLevel<<32>>32)=-1)
            Break

        l_ItemList.=((A_Index>1) ? p_Delimiter:"") . l_Item
        }

    Return l_ItemList
    }


;-- Description: Gets the selection mark from a ListView control.
;-- Returns the zero-based selection mark, or -1 if there is no selection mark.
;-- MSDN: The selection mark is the item index from which a multiple selection
;   starts. This [message] does not affect the selection state of the item.
;-- Observations: Using this message to identify which item was selected first
;   is only accurate if multiple selections are made in sequence.  ##### "In
;   sequence" is not accurate.  Something about items next to each other. #####
;   Otherwise, the top item selected is returned.
;
LVM_GetSelectionMark(hLV)
    {
    Static LVM_GETSELECTIONMARK:=0x1042                 ;-- LVM_FIRST + 66
    SendMessage LVM_GETSELECTIONMARK,0,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }




;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
LVM_GetSizeOfLVCOLUMN()
    {
    sizeofLVCOLUMN:=(A_PtrSize=8 ? 40:32)
    if (((GV:=DllCall("GetVersion"))&0xFF . "." . GV>>8&0xFF)>=6.0)  ;-- Vista+
        sizeofLVCOLUMN:=(A_PtrSize=8 ? 56:44)

    Return sizeofLVCOLUMN
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
LVM_GetSizeOfLVGROUP()
    {
    sizeofLVGROUP:=(A_PtrSize=8) ? 56:40
    if (((GV:=DllCall("GetVersion"))&0xFF . "." . GV>>8&0xFF)>=6.0)  ;-- Vista+
        sizeofLVGROUP:=(A_PtrSize=8) ? 152:96

    Return sizeofLVGROUP
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
LVM_GetSizeOfLVITEM()
    {
    sizeofLVITEM:=(A_PtrSize=8) ? 64:52
    if (((GV:=DllCall("GetVersion"))&0xFF . "." . GV>>8&0xFF)>=6.0)  ;-- Vista+
        sizeofLVITEM:=(A_PtrSize=8) ? 72:60

    Return sizeofLVITEM
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
LVM_GetSizeOfLVTILEINFO()
    {
    sizeofLVTILEINFO:=(A_PtrSize=8) ? 24:16
    if (((GV:=DllCall("GetVersion"))&0xFF . "." . GV>>8&0xFF)>=6.0)  ;-- Vista+
        sizeofLVTILEINFO:=(A_PtrSize=8) ? 32:20

    Return sizeofLVTILEINFO
    }


;------------------------------
;
; Function: LVM_GetStringWidth
;
; Description:
;
;   Determines the width of a specified string using the specified ListView
;   control's current font.
;
; Parameters:
;
;   p_String - Any string.  The message will use the value of this parameter to
;       determine the width.
;
; Returns:
;
;   The string width (in pixels) if successful, or zero otherwise.
;
; Remarks:
;
; * The LVM_GETSTRINGWIDTH message returns the exact width, in pixels, of the
;   specified string.  If the return width is used as the column width in the
;   LVM_SETCOLUMNWIDTH message, the string will be truncated.  To retrieve the
;   column width that can contain the string without truncating it, you must add
;   padding to the returned string width.
;
; * The average width of characters in a font is generally defined as the width
;   of the lowercase "x" character.  If the text contains a standard mix of
;   sentence-based characters (some uppercase, mostly lowercase), this value is
;   fairly accurate.  This "average character width" value can be use to
;   estimate the width of a string/column/etc.  For example:
;
;       (start code)
;       ColumnWidth:=LVM_GetStringWidth("x")*33
;           ;-- Enough space for 30 average characters plus a little padding. 
;
;       LVM_SetColumnWidth(hLV,2,ColumnWidth)
;       (end)
;
;-------------------------------------------------------------------------------
LVM_GetStringWidth(hLV,p_String)
    {
    Static LVM_GETSTRINGWIDTHA:=0x1011                  ;-- LVM_FIRST + 17)
          ,LVM_GETSTRINGWIDTHW:=0x1057                  ;-- LVM_FIRST + 87)

    SendMessage
        ,% A_IsUnicode ? LVM_GETSTRINGWIDTHW:LVM_GETSTRINGWIDTHA
        ,0
        ,&p_String
        ,,ahk_id %hLV%

    Return ErrorLevel
    }



/*
Styles:

Constant
--------

    Description
    -----------

LVS_ALIGNLEFT

    Items are left-aligned in icon and small icon view.

LVS_ALIGNMASK

    The control's current alignment.

LVS_ALIGNTOP

    Items are aligned with the top of the list-view control in icon and small
    icon view.

LVS_AUTOARRANGE

    Icons are automatically kept arranged in icon and small icon view.

LVS_EDITLABELS

    Item text can be edited in place.  The parent window must process the
    LVN_ENDLABELEDIT notification code.

LVS_ICON

    This style specifies icon view.

LVS_LIST

    This style specifies list view.

LVS_NOCOLUMNHEADER

    Column headers are not displayed in report view.  By default, columns have
    headers in report view.

LVS_NOLABELWRAP

    Item text is displayed on a single line in icon view.  By default, item text
    may wrap in icon view.

LVS_NOSCROLL

    Scrolling is disabled.  All items must be within the client area.  This
    style is not compatible with the LVS_LIST or LVS_REPORT styles. See
    Knowledge Base Article Q137520 for further discussion.

LVS_NOSORTHEADER

    Column headers do not work like buttons.  This style can be used if clicking
    a column header in report view does not carry out an action, such as
    sorting.

LVS_OWNERDATA

    Version 4.70.  This style specifies a virtual list-view control.  For more
    information about this list control style, see About List-View Controls.

LVS_OWNERDRAWFIXED

    The owner window can paint items in report view.  The list-view control
    sends a WM_DRAWITEM message to paint each item; it does not send separate
    messages for each subitem.  The iItemData member of the DRAWITEMSTRUCT
    structure contains the item data for the specified list-view item.

LVS_REPORT

    This style specifies report view.  When using the LVS_REPORT style with a
    list-view control, the first column is always left-aligned.  You cannot use
    LVCFMT_RIGHT to change this alignment.  See LVCOLUMN for further information
    on column alignment.

LVS_SHAREIMAGELISTS

    The image list will not be deleted when the control is destroyed.  This
    style enables the use of the same image lists with multiple list-view
    controls.

LVS_SHOWSELALWAYS

    The selection, if any, is always shown, even if the control does not have
    the focus.

LVS_SINGLESEL

    Only one item at a time can be selected.  By default, multiple items may be
    selected.

LVS_SMALLICON

    This style specifies small icon view.

LVS_SORTASCENDING

    Item indexes are sorted based on item text in ascending order.

LVS_SORTDESCENDING

    Item indexes are sorted based on item text in descending order.

LVS_TYPEMASK

    Determines the control's current window style.

LVS_TYPESTYLEMASK

    Determines the window styles that control item alignment and header
    appearance and behavior.
*/
;------------------------------
;
; Function: LVM_GetStyle
;
; Description:
;
;   Returns an integer that represents the standard styles currently set for
;   the ListView control.
;
; Remarks:
;
; * For a complete list of standard ListView syles:
;
;       <http://msdn.microsoft.com/en-us/library/bb774739(v=vs.85).aspx>
;
; * Use <LVM_GetExtendedStyle> to get the extended styles set for the
;   ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetStyle(hLV)
    {
;;;;;    Static GWL_STYLE:=-16
;;;;;    Return DllCall("GetWindowLong","UInt",hLV,"Int",GWL_STYLE)
    ControlGet l_Style,Style,,,ahk_id %hLV%
    Return l_Style
    }



;-- ##### Bug??? When using the LVIR_BOUNDS flag, does not return the correct
;   values if column 0 (subitem 0) is specified.  Appears to return the width
;   of all columns (Left=0, Right=Width of all columns).
;-----------------------------
;
; Function: LVM_GetSubItemRECT
;
; Description:
;
;   Gets the coordinates of the upper-left and lower-right corners of the
;   bounding rectangle of a subitem.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Column - Zero-based column index.
;
;   p_Flag - Flag value.  Indicates the part of the subitem for which the
;       bounding rectangle is to be retrieved.  It must be one of the following
;       values:
;
;       (start code)
;       Name            Value   Meaning
;       ----            -----   -------
;       LVIR_BOUNDS     0x0     Returns the bounding rectangle of the entire
;                               subitem, including the icon and label.
;
;       LVIR_ICON       0x1     Returns the bounding rectangle of the icon or
;                               small icon of thes subitem.
;
;       LVIR_LABEL      0x2     Returns the bounding rectangle of the subitem 
;                               text.
;       (end)
;
;   r_Left..r_Bottom - Output variables. [Optional]
;
; Returns:
;
;   The address of a RECT structure that contains the coordinates of the
;   upper-left and lower-right corners of the bounding rectangle of a subitem if
;   successful, otherwise FALSE.
;
;   If defined, the output variables (r_Left..r_Bottom) are updated to contain
;   the bounding rectangle values.  If the request is not successful, all
;   output variables are set to 0xFFFFFFFF.
;
; Remarks:
;
;   The contents of the function's RECT structure are only valid until the
;   function is called again.  If needed, copy the RECT structure to a permanent
;   variable. For example:
;
;       (start code)
;       pRECT:=LVM_GetSubItemRECT(...
;           ;-- Function returns address to a temporary RECT structure
;
;       ;-- Create new permanent RECT structure
;       VarSetCapacity(NewRECT,16)
;
;       ;-- Copy to new variable
;       PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"   ;-- Workaround for AHK Basic
;       DllCall("CopyRect",PtrType,&NewRECT,PtrType,pRECT)
;       (end)
;
;-------------------------------------------------------------------------------
LVM_GetSubItemRECT(hLV,p_Item,p_Column,p_Flag=0x0,ByRef r_Left="", ByRef r_Top="", ByRef r_Right="", ByRef r_Bottom="")
    {
    Static Dummy0937
          ,RECT

          ;-- RECT flags
          ,LVIR_BOUNDS:=0x0
          ,LVIR_ICON  :=0x1
          ,LVIR_LABEL :=0x2

          ;-- Message
          ,LVM_GETSUBITEMRECT:=0x1038                   ;-- LVM_FIRST + 56)

    ;-- Define/Populate RECT structure for the LVM_GETSUBITEMRECT message
    VarSetCapacity(RECT,16,0)
    NumPut(p_Flag,  RECT,0,"Int")                       ;-- left
    NumPut(p_Column,RECT,4,"Int")                       ;-- top

    ;-- LVM_GETSUBITEMRECT message.  Returns TRUE if successful.
    SendMessage LVM_GETSUBITEMRECT,p_Item,&RECT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        r_Left  :=NumGet(RECT,0,"Int")
        r_Top   :=NumGet(RECT,4,"Int")
        r_Right :=NumGet(RECT,8,"Int")
        r_Bottom:=NumGet(RECT,12,"Int")
        Return &RECT
        }
     else
        {
        r_Left:=r_Top:=r_Right:=r_Bottom:=0xFFFFFFFF
        Return False
        }
    }


;-----------------------------
;
; Function: LVM_GetTextBkColor
;
; Description:
;
;   Gets the text background color of a ListView control.
;
; Parameters:
;
;   p_ConvertRGB - If TRUE (the default), the color is converted from BGR format
;       to RGB format.
;
; Returns:
;
;   The background color of the text if set, otherwise CLR_DEFAULT (0xFF000000).
;
;-------------------------------------------------------------------------------
LVM_GetTextBkColor(hLV,p_Convert2RGB=True)
    {
    Static Dummy7200

          ;-- Color constants
          ,CLR_DEFAULT       :=0xFF000000

          ;-- Message
          ,LVM_GETTEXTBKCOLOR:=0x1025                   ;-- LVM_FIRST + 37

    SendMessage LVM_GETTEXTBKCOLOR,0,0,,ahk_id %hLV%
    if not p_Convert2RGB or (ErrorLevel>0xFFFFFF)
        Return ErrorLevel
     else
        ;-- Convert to RGB
        Return ((ErrorLevel&0xFF)<<16)
              + (ErrorLevel&0xFF00)
              +((ErrorLevel>>16)&0xFF)
    }


;-----------------------------
;
; Function: LVM_GetTextColor
;
; Description:
;
;   Gets the text color of a ListView control.
;
; Parameters:
;
;   p_ConvertRGB - If TRUE (the default), the color is converted from BGR format
;       to RGB format.
;
; Returns:
;
;   The text color if set, otherwise CLR_DEFAULT (0xFF000000).
;
;-------------------------------------------------------------------------------
LVM_GetTextColor(hLV,p_Convert2RGB=True)
    {
    Static Dummy6022

          ;-- Color constants
          ,CLR_DEFAULT     :=0xFF000000

          ;-- Message
          ,LVM_GETTEXTCOLOR:=0x1023                     ;-- LVM_FIRST + 35

    SendMessage LVM_GETTEXTCOLOR,0,0,,ahk_id %hLV%
    if not p_Convert2RGB or (ErrorLevel>0xFFFFFF)
        Return ErrorLevel
     else
        ;-- Convert to RGB
        Return ((ErrorLevel&0xFF)<<16)
             +  (ErrorLevel&0xFF00)
             + ((ErrorLevel>>16)&0xFF)
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
/*
 Function: LVM_GetTileInfo

 Description:

    Gets information about a tile in a ListView control.

 Parameters:

    p_Item - Zero-based item index.

    r_Column - Variable to store a comma-delimited list of column indexes.
        [Optional] The list specifies which columns (and the order or which)
         are displayed for this item.

 Returns:

    The number of data columns displayed for the specified item.

 Requirement:

    Windows XP+
*/
LVM_GetTileInfo(hLV,p_Item,ByRef r_Column="")
    {
    Static Dummy2096
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVTILEINFO

          ;-- Message
          ,LVM_GETTILEINFO:=0x10A5                      ;-- LVM_FIRST + 165

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVTILEINFO structure
        sizeofLVTILEINFO:=LVM_GetSizeOfLVTILEINFO()
        }

    ;-- Initialize
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Define/Populate the LVTILEINFO structure
    VarSetCapacity(LVTILEINFO,sizeofLVTILEINFO,0)
    VarSetCapacity(uColumns,l_ColumnCount*4,0)          ;-- Column array
    NumPut(sizeofLVTILEINFO,LVTILEINFO,0,"UInt")        ;-- cbSize
    NumPut(p_Item,          LVTILEINFO,4,"Int")         ;-- iItem
    NumPut(l_ColumnCount,   LVTILEINFO,8,"UInt")        ;-- cColumns
    NumPut(&uColumns,       LVTILEINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- puColumns

    ;-- Get Tile Info
    SendMessage LVM_GETTILEINFO,0,&LVTILEINFO,,ahk_id %hLV%

    ;-- Collect values
    cColumns:=NumGet(LVTILEINFO,8,"UInt")               ;-- cColumns

    ;-- Build list of column indexes
    r_Column:=""
    Loop %cColumns%
        r_Column.=(StrLen(r_Column) ? ",":"")
            . NumGet(uColumns,(A_Index-1)*4,"Int")

    Return cColumns
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Gets information about a ListView control in tile view.
;-- Requirement: Windows XP+
/*
 Function: LVM_GetTileViewInfo
 Description: Retrieves information about a ListView control in the Tile view.
 Parameters:

    r_Lines - Variable to store the maximum number of text lines in each item
        label, not counting the title/caption. [Optional]

    r_Width, r_Height - Variables to store the Width and Height (in pixels) of
        each tile. [Optional]

    r_Left, r_Top, r_Right, r_Bottom - Variables to store the coordinates of the
        label margin. [Optional]

 Returns:

    The dwMask value that was last used to set the Tile View info.  ErrorLevel
    is set to the dwFlags value.

 Requirement:

    Windows XP+

 Remarks and Observations:

 *  The LVM_GETTILEVIEWINFO message returns TRUE if successful.  The msdn
    documentation states that the return value is not used so this function does
    not use it.

 *  Interpreting the return values can be a little tricky because some of the
    settings can contain OS defaults and other can contain calculated values.
    Automatically calculated size setting (width and/or height) are sometimes
    not set until the ListView control has been set to the Tile view at least
    once.  Use dwMask (the function return value) to determine if the return
    values were set by a LVM_SETTILEVIEWINFO message or if they contain OS
    default or calculated values.  If needed, dwFlags (ErrorLevel) can be used
    to determined which size setting (width, height, or both) contain a fixed
    value.
*/
;;;;;LVM_GetTileViewInfo(hLV,ByRef r_Lines=-1,ByRef r_Width=-1,ByRef r_Height=-1,ByRef r_Left=-1,ByRef r_Top=-1,ByRef r_Right=-1,ByRef r_Bottom=-1)
LVM_GetTileViewInfo(hLV,ByRef r_Lines="",ByRef r_Width="",ByRef r_Height="",ByRef r_Left="",ByRef r_Top="",ByRef r_Right="",ByRef r_Bottom="")
    {
    Static Dummy8854

          ;-- dwMask values
          ,LVTVIM_TILESIZE    :=0x1
          ,LVTVIM_COLUMNS     :=0x2
          ,LVTVIM_LABELMARGIN :=0x4

          ;-- dwFlags values
          ,LVTVIF_AUTOSIZE    :=0x0
          ,LVTVIF_FIXEDWIDTH  :=0x1
          ,LVTVIF_FIXEDHEIGHT :=0x2
          ,LVTVIF_FIXEDSIZE   :=0x3

          ;-- Message
          ,LVM_GETTILEVIEWINFO:=0x10A3                  ;-- LVM_FIRST + 163

    ;-- Initialize
    dwMask:=LVTVIM_TILESIZE|LVTVIM_COLUMNS|LVTVIM_LABELMARGIN
         ;-- All mask values

    ;-- Define/Populate LVTILEVIEWINFO structure
    VarSetCapacity(LVTILEVIEWINFO,40,0)
    NumPut(40,    LVTILEVIEWINFO,0,"UInt")              ;-- cbSize
    NumPut(dwMask,LVTILEVIEWINFO,4,"UInt")              ;-- dwMask

    ;-- Get Tile View Info
    SendMessage LVM_GETTILEVIEWINFO,0,&LVTILEVIEWINFO,,ahk_id %hLV%
;;;;;    if not ErrorLevel
;;;;;        Return False

    ;-- Populate return and byRef variables
    dwFlags :=NumGet(LVTILEVIEWINFO,8,"UInt")           ;-- dwFlags
    r_Width :=NumGet(LVTILEVIEWINFO,12,"Int")           ;-- cx
    r_Height:=NumGet(LVTILEVIEWINFO,16,"Int")           ;-- cy
    r_Lines :=NumGet(LVTILEVIEWINFO,20,"Int")           ;-- cLines
    r_Left  :=NumGet(LVTILEVIEWINFO,24,"Int")           ;-- left
    r_Top   :=NumGet(LVTILEVIEWINFO,28,"Int")           ;-- top
    r_Right :=NumGet(LVTILEVIEWINFO,32,"Int")           ;-- right
    r_Bottom:=NumGet(LVTILEVIEWINFO,36,"Int")           ;-- bottom

    ;-- Rebuild dwMask
    dwMask:=0
    if dwFlags
        dWMask|=LVTVIM_TILESIZE

    if (r_Lines>1)
        dWMask|=LVTVIM_COLUMNS

    if (r_Left or r_Top or r_Right or r_Bottom)
        dWMask|=LVTVIM_LABELMARGIN

    ;-- Return to sender
    ErrorLevel:=dwFlags
    Return dwMask
    }


;------------------------------
;
; Function: LVM_GetToolTips
;
; Description:
;
;   Gets the tooltip control that the ListView control uses to display tooltips.
;
; Returns:
;
;   The handle of the tooltip control.
;
;-------------------------------------------------------------------------------
LVM_GetToolTips(hLV)
    {
    Static LVM_GETTOOLTIPS:=0x104E                      ;-- LVM_FIRST + 78
    SendMessage LVM_GETTOOLTIPS,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_GetTopIndex
;
; Description:
;
;   Gets the index of the topmost visible item when in the List or Report view.
;
; Returns:
;
;   Returns the index of the topmost item if successful.  Returns zero if the
;   control is in Icon or Small Icon view, or if the control is in Report view
;   view with groups enabled.
;
; Observations:
;
;   Returns 0 (a valid item index) if there are no items.
;
;-------------------------------------------------------------------------------
LVM_GetTopIndex(hLV)
    {
    Static LVM_GETTOPINDEX:=0x1027                      ;-- LVM_FIRST + 39
    SendMessage LVM_GETTOPINDEX,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_GetUnicodeFormat
;
; Description:
;
;   Gets the Unicode character format flag for the control.
;
; Returns:
;
;   TRUE if the ListView control is using Unicode characters, otherwise FALSE
;   (the control is using ANSI characters).
;
;-------------------------------------------------------------------------------
LVM_GetUnicodeFormat(hLV)
    {
    CCM_FIRST           :=0x2000
    CCM_GETUNICODEFORMAT:=CCM_FIRST+6
    LVM_GETUNICODEFORMAT:=CCM_GETUNICODEFORMAT
    SendMessage LVM_GETUNICODEFORMAT,0,0,,ahk_id %hLV%
    Return ErrorLevel ? True:False
    }


;-----------------------------
;
; Function: LVM_GetView
;
; Description:
;
;   Gets the current view of a ListView control.
;
; Returns:
;
;   A unsigned integer that specifies the current view.
;
;-------------------------------------------------------------------------------
LVM_GetView(hLV)
    {
    Static Dummy5171

          ;-- ListView views
          ,LV_VIEW_ICON     :=0x0
          ,LV_VIEW_DETAILS  :=0x1
          ,LV_VIEW_SMALLICON:=0x2
          ,LV_VIEW_LIST     :=0x3
          ,LV_VIEW_TILE     :=0x4

          ;-- Message
          ,LVM_GETVIEW      :=0x108F                    ;-- LVM_FIRST + 143

    SendMessage LVM_GETVIEW,0,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- ###### Under construction
;-- ###### Under construction
;-- ###### Under construction
;-- ###### Under construction
;-- ###### Under construction
;-- ###### Under construction
LVM_GetViewName(hLV)
    {
    l_ViewNames:="Icon,Report,IconSmall,List,Tile"
    l_View     :=LVM_GetView(hLV)
    Loop Parse,l_ViewNames,`,
        if (l_View=A_Index-1)
            Return A_LoopField

    return  ;-- ##### Not sure what to return (if anything) if View is not found.
    }


;-----------------------------
;
; Function: LVM_GetViewRECT
;
; Description:
;
;   Gets the bounding rectangle of all items in the ListView control.  The
;   control must be in Icon or Small Icon view.
;
; Returns:
;
;   The address of a RECT structure that contains the bounding rectangle of all
;   items in the ListView control if successful, otherwise FALSE.
;
;   If defined, the output variables (r_Left..r_Bottom) are updated to contain
;   the bounding rectangle values.  If the request is not successful, all output
;   variables are set to 0xFFFFFFFF.
;
; Remarks:
;
;   The contents of the function's RECT structure are only valid until the
;   function is called again.  If needed, copy the RECT structure to a permanent
;   variable.  For example:
;
;       (start code)
;       pRECT:=LVM_GetViewRECT(...
;           ;-- Function returns address to a temporary RECT structure
;
;       ;-- Create new permanent RECT structure
;       VarSetCapacity(NewRECT,16)
;
;       ;-- Copy to new variable
;       PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"   ;-- Workaround for AHK Basic
;       DllCall("CopyRect",PtrType,&NewRECT,PtrType,pRECT)
;       (end)
;
;-------------------------------------------------------------------------------
LVM_GetViewRECT(hLV,ByRef r_Left="", ByRef r_Top="", ByRef r_Right="", ByRef r_Bottom="")
    {
    Static Dummy3578
          ,RECT

          ;-- Message
          ,LVM_GETVIEWRECT:=0x1022                      ;-- LVM_FIRST + 34

    ;-- Define/Initialize RECT structure
    VarSetCapacity(RECT,16,0)

    ;-- LVM_GETVIEWRECT message (returns TRUE if successful)
    SendMessage LVM_GETVIEWRECT,0,&RECT,,ahk_id %hLV%

    ;-- Populate output variables and return
    if ErrorLevel
        {
        r_Left  :=NumGet(RECT,0,"Int")
        r_Top   :=NumGet(RECT,4,"Int")
        r_Right :=NumGet(RECT,8,"Int")
        r_Bottom:=NumGet(RECT,12,"Int")
        Return &RECT
        }
     else
        {
        r_Left:=r_Top:=r_Right:=r_Bottom:=0xFFFFFFFF
        Return False
        }
    }


;------------------------------
;
; Function: LVM_GetVisibleItems
;
; Description:
;
;   Gets the item indexes of all visible items.
;
; Parameters:
;
;   p_PartialOK - Set to FALSE (the default) to only include fully visible
;       items.  Set to TRUE to include all visible items, even if only partially
;       visible.  See the *Remarks* section for more information.
;
; Returns:
;
;   A list of all visible items or blank/null if there are no visible items.
;
; Calls To Other Functions:
;
; * <LVM_GetCountPerPage>
; * <LVM_GetItemCount>
; * <LVM_GetLastVisibleItem>
; * <LVM_GetTopIndex>
;
; Remarks:
;
; * Important: Results are only reliable while in the Report view.
;
; * Unlike <LVM_GetLastVisibleItem>, this function will not return zero (0) if
;   there are no items.
;
;-------------------------------------------------------------------------------
LVM_GetVisibleItems(hLV,p_Delimiter=",",p_PartialOK=False)
    {
    ;-- Initialize
    l_FirstVisibleItem:=LVM_GetTopIndex(hLV)
    l_LastVisibleItem :=LVM_GetLastVisibleItem(hLV,p_PartialOK)

    ;-- No items
    if not LVM_GetItemCount(hLV)
        Return ""

    ;-- Less than one item showing
    if (LVM_GetCountPerPage(hLV)<1)
        if p_PartialOK
            Return l_FirstVisibleItem
         else
            Return ""
    
    ;-- Build list of visible items
    l_Item:=l_FirstVisibleItem
    While (l_Item<=l_LastVisibleItem)
        {
        l_ItemList.=((A_Index>1) ? p_Delimiter:"") . l_Item
        l_Item++
        }

    Return l_ItemList
    }


;------------------------------
;
; Function: LVM_HasFocus
;
; Description:
;
;   Determines if the ListView control has functional input focus (aka "keyboard
;   focus").
;
; Returns:
;
;   TRUE if the ListView control has functional input focus, otherwise FALSE.
;
; Remarks:
;
; * Important:  ##### Diference between focus and functional input focus (aka
;   "keyboard focus.  blah blah blah fill this in blah blah blah #####
;
; Credit:
;
;   This function was adapted from an example in the AutoHotkey documentation.
;
;-------------------------------------------------------------------------------
LVM_HasFocus(hLV)
    {
    Static FirstCall:=True
          ,GUITHREADINFO
          ,PtrSize
          ,PtrType

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workarounds for AutoHotkey Basic and x64
        PtrSize:=A_PtrSize ? A_PtrSize:4
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    
        ;-- Create/Populate GUITHREADINFO structure
        cbSize:=VarSetCapacity(GUITHREADINFO,(A_PtrSize=8) ? 72:48)
        NumPut(cbSize,GUITHREADINFO,0,"UInt")
        }

    ;-- Collect GUI Thread Info
    if not DllCall("GetGUIThreadInfo","UInt",0,PtrType,&GUITHREADINFO)
        {
        outputdebug,
           (ltrim join`s
            Function: %A_ThisFunc% -
            DllCall to "GetGUIThreadInfo" API failed. A_LastError=%A_LastError%
           )

        Return False
        }

    Return (hLV=NumGet(GUITHREADINFO,8+PtrSize,PtrType))    ;-- hwndFocus
    }


;------------------------------
;
; Function: LVM_Hide
;
; Description:
;
;   Hides a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * For AutoHotkey GUIs, use the
;   *<GUIControl at http://www.autohotkey.com/docs/commands/GuiControl.htm>*
;   command for improved efficiency.  Ex: GUIControl 33:Hide,MyListView
;
; * This command only hides the control, it does not disable it.  To prevent use
;   of the control's shortcut keys, be sure to disable the control as well.
;
;-------------------------------------------------------------------------------
LVM_Hide(hLV)
    {
    Control Hide,,,ahk_id %hLV%
    Return ErrorLevel ? False:True
    }


;------------------------------
;
; Function: LVM_HideAllScrollBars
;
; Description:
;
;   Hides the horizontal and vertical scroll bars on a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_ShowScrollBar>
;
; Remarks:
;
;   See <LVM_ShowScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_HideAllScrollBars(hLV)
    {
    Static SB_BOTH:=3
    Return LVM_ShowScrollBar(hLV,SB_BOTH,False)
    }


;------------------------------
;
; Function: LVM_HideHScrollBar
;
; Description:
;
;   Hides the horizontal scroll bar on a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_ShowScrollBar>
;
; Remarks:
;
;   See <LVM_ShowScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_HideHScrollBar(hLV)
    {
    Static SB_HORZ:=0
    Return LVM_ShowScrollBar(hLV,SB_HORZ,False)
    }


;------------------------------
;
; Function: LVM_HideVScrollBar
;
; Description:
;
;   Hides the vertical scroll bar on a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_ShowScrollBar>
;
; Remarks:
;
;   See <LVM_ShowScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_HideVScrollBar(hLV)
    {
    Static SB_VERT:=1
    Return LVM_ShowScrollBar(hLV,SB_VERT,False)
    }


;------------------------------
;
; Function: LVM_HitTest
;
; Description:
;
;   Determines which ListView item, if any, is at a specified position.
;
; Parameters:
;
;   X, Y - The position to hit test, in client coordinates.
;
;   r_Flags - The variable that receives information about the results of a hit
;       test. [Optional] See the function's static variables for a list of
;       possible values. 
;
;   r_Item - Variable that contains the index to the matching item, if any.
;       [Optional]
;
; Returns:
;
;   The index of the item at the specified position, if any, or -1 otherwise.
;
;-------------------------------------------------------------------------------
LVM_HitTest(hLV,X,Y,ByRef r_Flags="",ByRef r_Item="")
    {
    Static Dummy5255

          ;-- ListView hit test flags
          ,LVHT_NOWHERE            :=0x1
          ,LVHT_ONITEMICON         :=0x2
          ,LVHT_ONITEMLABEL        :=0x4
          ,LVHT_ABOVE              :=0x8
          ,LVHT_BELOW              :=0x10
          ,LVHT_ONITEMSTATEICON    :=0x8
          ,LVHT_TORIGHT            :=0x20
          ,LVHT_TOLEFT             :=0x40

          ,LVHT_EX_GROUP_STATEICON :=0x1000000          ;-- Windows Vista+
          ,LVHT_EX_GROUP_SUBSETLINK:=0x2000000          ;-- Windows Vista+
          ,LVHT_EX_ONCONTENTS      :=0x4000000          ;-- Windows Vista+
          ,LVHT_EX_FOOTER          :=0x8000000          ;-- Windows Vista+
          ,LVHT_EX_GROUP_HEADER    :=0x10000000         ;-- Windows Vista+
          ,LVHT_EX_GROUP_FOOTER    :=0x20000000         ;-- Windows Vista+
          ,LVHT_EX_GROUP_COLLAPSE  :=0x40000000         ;-- Windows Vista+
          ,LVHT_EX_GROUP_BACKGROUND:=0x80000000         ;-- Windows Vista+

          ;-- Message
          ,LVM_HITTEST             :=0x1012             ;-- LVM_FIRST + 18

    ;-- Additional constants
    LVHT_ONITEM  :=LVHT_ONITEMICON|LVHT_ONITEMLABEL|LVHT_ONITEMSTATEICON
    LVHT_EX_GROUP:=LVHT_EX_GROUP_BACKGROUND|LVHT_EX_GROUP_COLLAPSE|LVHT_EX_GROUP_FOOTER|LVHT_EX_GROUP_HEADER|LVHT_EX_GROUP_STATEICON|LVHT_EX_GROUP_SUBSETLINK

    ;-- Define/Populate LVHITTESTINFO structure
    VarSetCapacity(LVHITTESTINFO,24,0)
    NumPut(X,LVHITTESTINFO,0,"Int")
    NumPut(Y,LVHITTESTINFO,4,"Int")

    ;-- LVM_HITTEST message
    SendMessage LVM_HITTEST,0,&LVHITTESTINFO,,ahk_id %hLV%

    ;-- Extract and return values
    r_Flags:=NumGet(LVHITTESTINFO,8,"UInt")
    r_Item :=NumGet(LVHITTESTINFO,12,"Int")
    Return r_Item
    }


;------------------------------
;
; Function: LVM_ILAddBitmap
;
; Description:
;
;   Add a bitmap to an image list.
;
; Parameters:
;
;   hIL - A handle to an image list.
;
;   hImage - A handle to the bitmap that contains the image.
;
;   hMask - A handle to the bitmap that contains the mask. [Optional]  Set to
;       zero (0) (the default) to not use a mask.
;
;   p_DeleteBitmaps - Set to TRUE (the default) to delete the bitmap object(s)
;       _after_ they have been copied to the image list.  Set to FALSE if the
;       bitmaps will be used elsewhere in the script.
;
; Returns:
;
;   The zero-based index of new image, or -1 otherwise.
;
; Remarks:
;
; * The *ImageList_Add* API function copies the bitmap(s) to an internal data
;   structure.  If p_DeleteBitmaps is set to FALSE, be sure to use the
;   *DeleteObject* API function to delete the bitmaps when they are no longer
;   needed.
;
; * This function was originally included to support the <LVM_CreateSolidBitmap>
;   function.
;
;-------------------------------------------------------------------------------
LVM_ILAddBitmap(hIL,hImage,hMask=0,p_DeleteBitmaps=True)
    {
    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Add the bitmap to the image list
    iIL:=DllCall("ImageList_Add"
        ,PtrType,hIL        ;-- himl 
        ,PtrType,hImage     ;-- hbmImage
        ,PtrType,hMask      ;-- hbmMask
        ,"Int")             ;-- Return Type

    ;-- Delete the original bitmaps?
    if p_DeleteBitmaps
        {
        DllCall("DeleteObject",PtrType,hImage)
        if hMask
            DllCall("DeleteObject",PtrType,hMask)
        }

    Return iIL
    }


;------------------------------
;
; Function: LVM_ILGetIconSize
;
; Description:
;
;   Retrieves the dimensions (width and height) of images in an image list.  All
;   images in an image list have the same dimensions.
;
; Parameters:
;
;   hIL - A handle to an image list.
;
;   r_Width, r_Height - Output variables. [Optional]
;
; Returns:
;
;   The address to a SIZE structure if successful, or FALSE otherwise.
;
;   If the output variables are defined (r_Width and r_Height), the width and
;   height of the images in the image list are returned in these variables.
;
; Remarks:
;
; The address and contents of the SIZE structure are only valid until the next
; time this function is called so if using this function for multiple image
; lists, be sure to extract the information from the SIZE structure immediately
; after each call to this function.
;
;-------------------------------------------------------------------------------
LVM_ILGetIconSize(hIL,ByRef r_Width="",ByRef r_Height="")
    {
    Static Dummy0869
          ,SIZE

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Initialize
    VarSetCapacity(SIZE,8,0)
    VarSetCapacity(l_Width,4,0)
    VarSetCapacity(l_Height,4,0)

    ;-- Collect icon size
    RC:=DllCall("ImageList_GetIconSize"
        ,PtrType,hIL        ;-- himl
        ,PtrType,&l_Width   ;-- cx
        ,PtrType,&l_Height) ;-- cy

    ;-- Bounce if error
    if not RC
        Return False

    ;-- Populate output variables and SIZE structure and return
    NumPut(r_Width:=NumGet(l_Width,0,"Int"),SIZE,0,"Int")
    NumPut(r_Height:=NumGet(l_Height,0,"Int"),SIZE,4,"Int")
    Return &SIZE
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
LVM_InsertColumn(hLV,p_Column,p_Options="",p_Title="")
    {
    Static Dummy4251
          ,FirstCall:=True
          ,PtrType
          ,s_TitleParamNotSet:="#@!^`%$}|*&"
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_INSERTCOLUMNA     :=0x101B       ;-- LVM_FIRST + 27
          ,LVM_INSERTCOLUMNW     :=0x1061       ;-- LVM_FIRST + 97

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    l_Icon     :=""         ;-- Null  = No "Icon" option
    l_IconRight:=False      ;-- False = No "IconRight" option or "-IconRight"
    l_Justify  :=""         ;-- Null  = No justification specified
    l_Width    :="Autohdr"  ;-- Case sensitive in case StringCaseSense is On

    ;-- Define/Initailize LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;-- p_Options
    p_Options=%p_Options%               ;-- AutoTrim
    StringUpper p_Options,p_Options,T   ;-- Just in case StringCaseSense is On
    Loop
        {
        ;-- Get rid of extraneous space characters
        StringReplace
            ,p_Options
            ,p_Options
            ,%A_Space%%A_Space%,%A_Space%
            ,UseErrorLevel

        if (ErrorLevel=0)
            Break
        }

    ;[===================]
    ;[  Process options  ]
    ;[===================]
    Loop Parse,p_Options,%A_Space%
        {
        ;-- Drop unattached "+" or "-" characters
        if A_LoopField in +,-
            Continue

        ;-- Initialize
        l_Option:=A_LoopField
        l_Adding:=True  ;-- Default for each option

        ;-- Adding or removing?
        if (SubStr(l_Option,1,1)="+")
            StringTrimLeft l_Option,l_Option,1
         else
            if (SubStr(l_Option,1,1)="-")
                {
                l_Adding:=False
                StringTrimLeft l_Option,l_Option,1
                }

        ;-- Justify
        ;-- Note: Left (the default) is not ignored here just in case there is
        ;   more than one justify option specified.
        if l_Option in Left,Right,Center
            {
            l_Justify:=l_Option
            Continue
            }

        ;-- Width (Integer, "Auto", or "AutoHdr")
        if l_Option is Integer
            {
            if (l_Option>=0)  ;-- Zero or positive integer
                l_Width:=l_Option

            Continue
            }

        if l_Option in Auto,AutoHdr
            {
            l_Width:=l_Option
            Continue
            }

        ;-- IconRight
        if (l_Option="IconRight")
            {
            l_IconRight:=l_Adding ? True:False
            Continue
            }

        ;-- Icon
        if (SubStr(l_Option,1,4)="Icon")
            {
            if not l_Adding
                l_Icon:=""  ;-- Reset to the function default
             else
                {
                l_Icon:=0  ;-- Default value
                t_Icon:=SubStr(l_Option,5)
                if t_Icon is Integer
                    if (t_Icon>=0)  ;-- Minimum value
                        l_Icon:=t_Icon
                }

            Continue
            }
        }

    ;[======================]
    ;[  Build mask and FMT  ]
    ;[======================]
    ;-- Initialize
    l_FMT :=0
    l_Mask:=0

    ;-- Option: Icon
    if l_Icon is Integer  ;-- Some icon value has been set
        {
        l_Mask|=LVCF_FMT
        l_Mask|=LVCF_IMAGE
        l_FMT |=LVCFMT_IMAGE
        }

    ;-- Option: IconRight
    if l_IconRight
        {
        l_Mask|=LVCF_FMT
        l_FMT |=LVCFMT_BITMAP_ON_RIGHT
        }

    ;-- Option: Justify
    ;-- Note: "Left" is the default text justification.  If "Left" is the final
    ;   justify option specified, it is ignored here.
    if l_Justify in Right,Center
        {
        l_Mask|=LVCF_FMT
        if (l_Justify="Right")
            l_FMT|=LVCFMT_RIGHT

        if (l_Justify="Center")
            l_FMT|=LVCFMT_CENTER
        }

    ;-- Option: Width
    if l_Width is Integer
        l_Mask|=LVCF_WIDTH

    ;-- Column title
    if StrLen(p_Title)
        l_Mask|=LVCF_TEXT

    ;[=================]
    ;[  Insert column  ]
    ;[=================]
    ;-- Populate LVCOLUMN structure
    NumPut(l_Mask,LVCOLUMN,0,"UInt")                ;-- mask

    if l_FMT
        NumPut(l_FMT,LVCOLUMN,4,"Int")              ;-- fmt

    if l_Width is Integer
        NumPut(l_Width,LVCOLUMN,8,"Int")            ;-- cx

    if StrLen(p_Title)
        NumPut(&p_Title,LVCOLUMN,(A_PtrSize=8) ? 16:12,PtrType)
            ;-- pszText

    if l_Icon is Integer
        NumPut(l_Icon,LVCOLUMN,(A_PtrSize=8) ? 16:12,"Int")
            ;-- iImage

    ;-- LVM_INSERTCOLUMN message.  Returns the index of the new column if
    ;   successful, or -1 otherwise.
    SendMessage
        ,% A_IsUnicode ? LVM_INSERTCOLUMNW:LVM_INSERTCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    l_Column:=ErrorLevel<<32>>32  ;-- Convert UInt to Int

    ;-- Width ("Auto" or "Autohdr")
    if (l_Column>-1)  ;-- New column created successfully
        if l_Width in Auto,Autohdr
            if not LVM_SetColumnWidth(hLV,l_Column,l_Width)
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    Error returned from LVM_SetColumnWidth function.
                   )

    Return l_Column
    }


LVM_InsertItem:  ;-- ##### Temporary label
return

;-- Description: Inserts a new item in a ListView control.
;-- Returns the index of the new item if successful, or -1 otherwise.
LVM_InsertItem(hLV
    ,p_Item
    ,p_Options=""
    ,p_Text1  ="#@!^`%$}|*&"
    ,p_Text2  ="#@!^`%$}|*&"
    ,p_Text3  ="#@!^`%$}|*&"
    ,p_Text4  ="#@!^`%$}|*&"
    ,p_Text5  ="#@!^`%$}|*&"
    ,p_Text6  ="#@!^`%$}|*&"
    ,p_Text7  ="#@!^`%$}|*&"
    ,p_Text8  ="#@!^`%$}|*&"
    ,p_Text9  ="#@!^`%$}|*&"
    ,p_Text10 ="#@!^`%$}|*&"
    ,p_Text11 ="#@!^`%$}|*&"
    ,p_Text12 ="#@!^`%$}|*&"
    ,p_Text13 ="#@!^`%$}|*&"
    ,p_Text14 ="#@!^`%$}|*&"
    ,p_Text15 ="#@!^`%$}|*&"
    ,p_Text16 ="#@!^`%$}|*&"
    ,p_Text17 ="#@!^`%$}|*&"
    ,p_Text18 ="#@!^`%$}|*&"
    ,p_Text19 ="#@!^`%$}|*&"
    ,p_Text20 ="#@!^`%$}|*&")
    {
;;;;;    outputdebug Function: %A_ThisFunc%
    Return
        ,LVM_AddInsModItem(hLV
            ,"Insert"      ;-- Mode
            ,p_Item
            ,p_Options
            ,p_Text1
            ,p_Text2
            ,p_Text3
            ,p_Text4
            ,p_Text5
            ,p_Text6
            ,p_Text7
            ,p_Text8
            ,p_Text9
            ,p_Text10
            ,p_Text11
            ,p_Text12
            ,p_Text13
            ,p_Text14
            ,p_Text15
            ,p_Text16
            ,p_Text17
            ,p_Text18
            ,p_Text19
            ,p_Text20)
    }


;------------------------------
;
; Function: LVM_InsertMarkHitTest
;
; Description:
;
;   Retrieves the insertion point closest to a specified point.
;
; Parameters:
;
;   X, Y - The hit test coordinates.
;
;   r_dwFlags - Output variable. [Optional]  The variable contains LVIM_AFTER
;       if the insertion point is after the item.
;
; Returns:
;
;   The item next to which the insertion point appears or -1 if there is no
;   insertion point.
;
;-------------------------------------------------------------------------------
LVM_InsertMarkHitTest(hLV,X,Y,ByRef r_dwFlags="")
    {
    Static Dummy4232

          ;-- Insert mark constant
          ,LVIM_AFTER:=0x1

          ;-- Message
          ,LVM_INSERTMARKHITTEST:=0x10A8                ;-- LVM_FIRST + 168

    ;-- Define/Populate POINT structure
    VarSetCapacity(POINT,8,0)
    NumPut(X,POINT,0,"Int")
    NumPut(Y,POINT,4,"Int")

    ;-- Define/Populate LVINSERTMARK structure
    cbSize:=VarSetCapacity(LVINSERTMARK,16,0)
    NumPut(cbSize,LVINSERTMARK,0,"UInt")                ;-- cbSize

    ;-- LVM_INSERTMARKHITTEST message
    SendMessage LVM_INSERTMARKHITTEST,&POINT,&LVINSERTMARK,,ahk_id %hLV%

    ;-- Extract and return values
    r_dwFlags:=NumGet(LVINSERTMARK,4,"UInt")            ;-- dwFlags
    Return NumGet(LVINSERTMARK,8,"Int")                 ;-- iItem
    }


;-----------------------------
;
; Function: LVM_Int32Sort
;
; Description:
;
;   Callback function used by various sort routines.
;
; Type:
;
;   Internal function.  Subject to change.
;
; Parameters:
;
;   lParam1,lParam2 - Integer values to be compared.
;
;   lParmSort - Contains TRUE for an ascending sort; otherwise FALSE for a
;       descending sort.
;
; Credit:
;
;   Adapted from the AutoHotkey source.
;
;-------------------------------------------------------------------------------
LVM_Int32Sort(lParam1,lParam2,lParamSort)
    {
    Return lParamSort ? (lParam1-lParam2):(lParam2-lParam1)
    }


;------------------------------
;
; Function: LVM_IsDisabled
;
; Description:
;
;   Determines if the ListView control is disabled.
;
; Returns:
;
;   TRUE if the ListView control is disabled, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_GetStyle>
;
;-------------------------------------------------------------------------------
LVM_IsDisabled(hLV)
    {
    Static WS_DISABLED:=0x8000000
    Return LVM_GetStyle(hLV) & WS_DISABLED ? True:False
    }


;-----------------------------
;
; Function: LVM_IsHScrollBarEnabled
;
; Description:
;
;   Determines if the horizontal scroll bar is enabled.
;
; Returns:
;
;   TRUE if the horizontal scroll bar is enabled, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_GetScrollBarInfo>
;
; Observation:
;
; * The return value from this function is not reliable (always returns TRUE) if
;   the scroll bar is hidden.  The scroll bar can still be enabled and/or
;   disabled while the scroll bar is hidden.  There is just no way to determine
;   the current enabled/disabled status while the scroll bar is hidden.
;
;-------------------------------------------------------------------------------
LVM_IsHScrollBarEnabled(hLV)
    {
    Static OBJID_HSCROLL:=0xFFFFFFFA
          ,STATE_SYSTEM_UNAVAILABLE:=0x1

    Return NumGet(LVM_GetScrollBarInfo(hLV,OBJID_HSCROLL),36,"UInt") & STATE_SYSTEM_UNAVAILABLE ? False:True
    }


;-----------------------------
;
; Function: LVM_IsHScrollBarVisible
;
; Description:
;
;   Determines if the horizontal scroll bar is visible.
;
; Returns:
;
;   TRUE if the horizontal scroll bar is visible, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_GetScrollBarInfo>
;
;-------------------------------------------------------------------------------
LVM_IsHScrollBarVisible(hLV)
    {
    Static OBJID_HSCROLL:=0xFFFFFFFA
          ,STATE_SYSTEM_INVISIBLE:=0x8000

    Return NumGet(LVM_GetScrollBarInfo(hLV,OBJID_HSCROLL),36,"UInt") & STATE_SYSTEM_INVISIBLE ? False:True
    }


;-----------------------------
;
; Function: LVM_IsItemChecked
;
; Description:
;
;   Returns TRUE if the specified item is checked, or FALSE otherwise.
;
; Remarks:
;
;   Same functionality/restrictions as <LVM_GetCheckState>.
;
;-------------------------------------------------------------------------------
LVM_IsItemChecked(hLV,p_Item)
    {
    Static LVIS_CHECKED:=0x2000
    Return LVM_GetItemState(hLV,p_Item,LVIS_CHECKED) ? True:False
    }


;-----------------------------
;
; Function: LVM_IsItemDropHilited
;
; Description:
;
;   Returns TRUE if the specified item is highlighted as a drag-and-drop target,
;   or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_IsItemDropHilited(hLV,p_Item)
    {
    Static LVIS_DROPHILITED:=0x8
    Return LVM_GetItemState(hLV,p_Item,LVIS_DROPHILITED) ? True:False
    }


;-----------------------------
;
; Function: LVM_IsItemFocused
;
; Description:
;
;   Returns TRUE if the specified item is focused, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_IsItemFocused(hLV,p_Item)
    {
    Static LVIS_FOCUSED:=0x1
    Return LVM_GetItemState(hLV,p_Item,LVIS_FOCUSED) ? True:False
    }


;-----------------------------
;
; Function: LVM_IsItemMarkedForCut
;
; Description:
;
;   Returns TRUE if the specified item is marked for a cut-and-paste operation,
;   or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_IsItemMarkedForCut(hLV,p_Item)
    {
    Static LVIS_CUT:=0x4
    Return LVM_GetItemState(hLV,p_Item,LVIS_CUT) ? True:False
    }


;-----------------------------
;
; Function: LVM_IsItemSelected
;
; Description:
;
;   Returns TRUE if the specified item is selected, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_IsItemSelected(hLV,p_Item)
    {
    Static LVIS_SELECTED:=0x2
    Return LVM_GetItemState(hLV,p_Item,LVIS_SELECTED) ? True:False
    }


;-----------------------------
;
; Function: LVM_IsItemVisible
;
; Description:
;
;   Determines whether an item in the ListView control is visible.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
; Returns:
;
;   TRUE if the item is visible, or FALSE otherwise.
;
; Requirement:
;
;   Windows XP+
;
; Calls To Other Functions:
;
; * <LVM_GetTopIndex>
;
; Remarks:
;
; * A partially visible item, even if only 1 pixel in height, is considered
;   visible by this message.
;
;*  A bug/anomaly has been identified.  If the column header is showing (Report
;   view only), the LVM_ISITEMVISIBLE message will return TRUE (item is visible)
;   for the 1 or 2 items (depends on the font size) immediately above what
;   appears to be the first visible item.  Apparently, the LVM_ISITEMVISIBLE
;   message considers the items hidden behind the column header (including
;   partial) as visible.  This is unexpected because 1) the LVM_GETTOPINDEX
;   message correctly identifies the first visible item, 2) the
;   LVM_GETCOUNTPERPAGE message correctly identifies the number of items that
;   can be visible at a time, and 3) the LVM_ENSUREVISIBLE message will
;   correctly scroll to make visible the items hidden behind the column header.
;   This function has been modified to work around this bug/anomaly.
;
;-------------------------------------------------------------------------------
LVM_IsItemVisible(hLV,p_Item)
    {
    Static Dummy5923

          ;-- ListView views
          ,LV_VIEW_ICON     :=0x0
          ,LV_VIEW_DETAILS  :=0x1
          ,LV_VIEW_SMALLICON:=0x2
          ,LV_VIEW_LIST     :=0x3
          ,LV_VIEW_TILE     :=0x4

          ;-- Message
          ,LVM_ISITEMVISIBLE:=0x10B6                    ;-- LVM_FIRST + 182

    ;-- Workaround for items < First visible
    if (LVM_GetView(hLV)=LV_VIEW_DETAILS and p_Item<LVM_GetTopIndex(hLV))
        Return False
     else
        {
        SendMessage LVM_ISITEMVISIBLE,p_Item,0,,ahk_id %hLV%
        Return ErrorLevel
        }
    }


;-----------------------------
;
; Function: LVM_IsExStyle
;
; Description:
;
;   Returns TRUE if the specified extended style has been set, otherwise FALSE.
;
;
; Parameters:
;
;   p_ExStyle - Extended style of a ListView control.
;
;   Some common extended styles...
;
;   (start code)
;   LVS_xxxxx       :=0x0         ;-- Can't actually check this style.  It's the lack of all other styles.
;   LVS_EX_CHECKBOXES:=0x4
;   LVS_xxxxx         :=0xnnnn
;   LVS_xxxxx         :=0xnnnn
;   LVS_xxxxx         :=0xnnnn
;   LVS_xxxxx         :=0xnnnn
;   LVS_xxxxx         :=0xnnnn
;   (end)
;
; Remarks:
;
; * For a complete list of extended ListView syles:
;
;       <http://msdn.microsoft.com/en-us/library/windows/desktop/bb774732(v=vs.85).aspx>
;
;-------------------------------------------------------------------------------
;-- ##### Documentation incomplete
LVM_IsExStyle(hLV,p_ExStyle)
    {
    Return LVM_GetExtendedStyle(hLV) & p_ExStyle ? True:False
    }


;-----------------------------
;
; Function: LVM_IsStyle
;
; Description:
;
;   Returns TRUE if the specified style has been set, otherwise FALSE.
;
; Parameters:
;
;   p_Style - A ListView control style.
;
; Remarks:
;
;   See <LVM_GetStyle> for more information.
;
;-------------------------------------------------------------------------------
LVM_IsStyle(hLV,p_Style)
    {
    Return LVM_GetStyle(hLV) & p_Style ? True:False
    }


;-----------------------------
;
; Function: LVM_IsVScrollBarEnabled
;
; Description:
;
;   Determines if the vertical scroll bar is enabled.
;
; Returns:
;
;   TRUE if the vertical scroll bar is enabled, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_GetScrollBarInfo>
;
; Observation:
;
; * The return value from this function is not reliable (always returns TRUE) if
;   the scroll bar is hidden.  The scroll bar can still be enabled and/or
;   disabled while the scroll bar is hidden.  There is just no way to determine
;   the current enabled/disabled status while the scroll bar is hidden.
;
;-------------------------------------------------------------------------------
LVM_IsVScrollBarEnabled(hLV)
    {
    Static OBJID_VSCROLL:=0xFFFFFFFB
          ,STATE_SYSTEM_UNAVAILABLE:=0x1

    Return NumGet(LVM_GetScrollBarInfo(hLV,OBJID_VSCROLL),36,"UInt") & STATE_SYSTEM_UNAVAILABLE ? False:True
    }


;-----------------------------
;
; Function: LVM_IsVScrollBarVisible
;
; Description:
;
;   Determines if the vertical scroll bar is visible.
;
; Returns:
;
;   TRUE if the vertical scroll bar is visible, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_GetScrollBarInfo>
;
;-------------------------------------------------------------------------------
LVM_IsVScrollBarVisible(hLV)
    {
    Static OBJID_VSCROLL:=0xFFFFFFFB
          ,STATE_SYSTEM_INVISIBLE:=0x8000

    Return NumGet(LVM_GetScrollBarInfo(hLV,OBJID_VSCROLL),36,"UInt") & STATE_SYSTEM_INVISIBLE ? False:True
    }


;-----------------------------
;
; Function: LVM_MapIDToIndex
;
; Description:
;
;   Maps the ID of an item to an item index.
;
; Parameters:
;
;   p_ItemID - The unique ID of an item or a comma-delimited list of unique IDs.
;
; Returns:
;
;   A comma-delimited list of item indexes.  If p_ItemID includes one or more
;   invalid item IDs, -1 is returned for each invalid ID.
;
; Requirements:
;
;   Windows XP+
;
;-------------------------------------------------------------------------------
LVM_MapIDToIndex(hLV,p_ItemID,p_Delimiter=",")
    {
    Static LVM_MAPIDTOINDEX:=0x10B5                     ;-- LVM_FIRST + 181

    ;-- Convert item ID(s) into item index(es)
    Loop Parse,p_ItemID,%p_Delimiter%
        {
        SendMessage LVM_MAPIDTOINDEX,A_LoopField,0,,ahk_id %hLV%
        l_Item.=(StrLen(l_Item) ? p_Delimiter:"")
             . ErrorLevel<<32>>32  ;-- Convert UInt to Int
        }

    Return l_Item
    }


;------------------------------
;
; Function: LVM_MapIndexToID
;
; Description:
;
;   Maps the index of an item to a unique ID.
;
; Parameters:
;
;   p_Item - Item index or comma-delimited list of item indexes.
;
; Returns:
;
;   A comma-delimited list of unique IDs.  If p_Item includes one or more
;   invalid item indexes, -1 is returned for each invalid item index.
;
; Requirements:
;
;   Windows XP+
;
; Remarks (msn):
/*

  ##### Under construction #####
  In a multithreaded environment, the index is only guaranteed on the thread
  that hosts the ListView control, not on background threads. ##### The "the
  thread that hosts the ListView control" reference is fairly clear but the
  "guaranteed" and "background threads" references create a unclear definition
  of when this message will work and when it may not. Need to create tests to
  observe these restrictions in action.

*/
;-------------------------------------------------------------------------------
LVM_MapIndexToID(hLV,p_Item,p_Delimiter=",")
    {
    Static LVM_MAPINDEXTOID:=0x10B4                     ;-- LVM_FIRST + 180

    ;-- Convert item index(es) into item ID(s).
    Loop Parse,p_Item,%p_Delimiter%
        {
        SendMessage LVM_MAPINDEXTOID,A_LoopField,0,,ahk_id %hLV%
        ;-- ##### Should check return code (could be -1) before continuing?
        l_ItemID.=(StrLen(l_ItemID) ? p_Delimiter:"")
             . ErrorLevel<<32>>32  ;-- Convert UInt to Int
        }

    Return l_ItemID
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
LVM_ModifyColumn(hLV,p_Column,p_Options="",p_Title="#@!^`%$}|*&")
    {
    Static Dummy9879
          ,FirstCall:=True
          ,PtrType
          ,s_TitleParamNotSet    :="#@!^`%$}|*&"
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_GETCOLUMNA        :=0x1019       ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW        :=0x105F       ;-- LVM_FIRST + 95
          ,LVM_SETCOLUMNA        :=0x101A       ;-- LVM_FIRST + 26
          ,LVM_SETCOLUMNW        :=0x1060       ;-- LVM_FIRST + 96

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    l_Icon     :=""     ;-- Null = No "Icon" option
    l_IconRight:=""     ;-- Null = No "IconRight" option
    l_Justify  :=""     ;-- Null = No justification change
    l_Mask     :=0
    l_RC       :=True
    l_Width    :=""     ;-- Null = No width option

    ;-- Define/Initialize LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;-- p_Options
    p_Options=%p_Options%               ;-- AutoTrim
    StringUpper p_Options,p_Options,T   ;-- Just in case StringCaseSense is On
    Loop
        {
        ;-- Get rid of extraneous space characters
        StringReplace
            ,p_Options
            ,p_Options
            ,%A_Space%%A_Space%,%A_Space%
            ,UseErrorLevel

        if (ErrorLevel=0)
            Break
        }

    ;[===================]
    ;[  Process options  ]
    ;[===================]
    Loop Parse,p_Options,%A_Space%
        {
        ;-- Drop unattached "+" or "-" characters
        if A_LoopField in +,-
            Continue

        ;-- Initialize
        l_Option:=A_LoopField
        l_Adding:=True  ;-- Default for each option

        ;-- Adding or removing?
        if (SubStr(l_Option,1,1)="+")
            StringTrimLeft l_Option,l_Option,1
         else
            if (SubStr(l_Option,1,1)="-")
                {
                l_Adding:=False
                StringTrimLeft l_Option,l_Option,1
                }

        ;-- Justify
        ;-- Note: If more that one justify option is specified, only the last
        ;   one is used.
        if l_Option in Left,Right,Center
            {
            l_Justify:=l_Option
            Continue
            }

        ;-- Width (Integer, "Auto", or "Autohdr")
        if l_Option is Integer
            {
            if (l_Option>=0)  ;-- Zero or positive integer
                l_Width:=l_Option

            Continue
            }

        if l_Option in Auto,AutoHdr
            {
            l_Width:=l_Option
            Continue
            }

        ;-- IconRight
        if (l_Option="IconRight")
            {
            l_IconRight:=l_Adding ? True:False
            Continue
            }

        ;-- Icon
        if (SubStr(l_Option,1,4)="Icon")
            {
            if not l_Adding
                l_Icon:=-1
             else
                {
                l_Icon:=0  ;-- Default value
                t_Icon:=SubStr(l_Option,5)
                if t_Icon is Integer
                    if (t_Icon>=0) ;-- Minimum value
                        l_Icon:=t_Icon
                }

            Continue
            }
        }

    ;[=================]
    ;[  Update column  ]
    ;[=================]
    ;----------------
    ;-- All columns?
    ;----------------
    ;-- Note: Only a width option (Integer, "Auto", or "Autohdr") can be applied
    ;   to all items.  All other options are ignored if p_Column=-1
    if (p_Column=-1)
        {
        if l_Width is not Space  ;-- A column width option set
            if not l_RC:=LVM_SetColumnWidth(hLV,p_Column,l_Width)
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    Error returned from LVM_SetColumnWidth function.
                   )

        ;-- We're done here.
        Return l_RC
        }

    ;[==================]
    ;[    Collect the   ]
    ;[  current format  ]
    ;[==================]
    ;-- Populate LVCOLUMN structure
    NumPut(LVCF_FMT,LVCOLUMN,0,"UInt")                  ;-- mask

    ;-- LVM_GETCOLUMN message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    ;-- Bounce if not successful
    if not ErrorLevel
        Return False

    l_FMT:=NumGet(LVCOLUMN,4,"Int")

    ;[=====================]
    ;[    Build new mask   ]
    ;[  and update format  ]
    ;[=====================]
    ;-- Option: Icon
    if l_Icon is not Space  ;-- Some icon value has been set
        {
        l_Mask|=LVCF_FMT
        if (l_Icon>-1)      ;-- Regular icon
            {
            l_Mask|=LVCF_IMAGE
            l_FMT |=LVCFMT_IMAGE
            }
         else
            ;-- Remove (don't show) column icon
            l_FMT&=~LVCFMT_IMAGE
        }

    ;-- Option: IconRight
    if l_IconRight is not Space
        {
        l_Mask|=LVCF_FMT
        if l_IconRight
            l_FMT|=LVCFMT_BITMAP_ON_RIGHT
         else
            l_FMT&=~LVCFMT_BITMAP_ON_RIGHT
        }

    ;-- Option: Justify.  Use the last one if more than one.
    if l_Justify
        {
        l_Mask|=LVCF_FMT
        if (l_Justify="Left")
            {
            l_FMT&=~LVCFMT_RIGHT
            l_FMT&=~LVCFMT_CENTER
            }

        if (l_Justify="Right")
            {
            l_FMT&=~LVCFMT_CENTER
            l_FMT|=LVCFMT_RIGHT
            }

        if (l_Justify="Center")
            {
            l_FMT&=~LVCFMT_RIGHT
            l_FMT|=LVCFMT_CENTER
            }
        }

    ;-- Option: Width
    if l_Width is Integer
        l_Mask|=LVCF_WIDTH

    ;-- Column title
    if (p_Title<>s_TitleParamNotSet)
        l_Mask|=LVCF_TEXT

    ;[=================]
    ;[  Update column  ]
    ;[=================]
    if l_Mask  ;-- At least one option
        {
        ;-- Populate LVCOLUMN structure
        NumPut(l_Mask,LVCOLUMN,0,"UInt")                ;-- mask

        if l_FMT
            NumPut(l_FMT,LVCOLUMN,4,"Int")              ;-- fmt

        if l_Width is Integer
            NumPut(l_Width,LVCOLUMN,8,"Int")            ;-- cx

        if (p_Title<>s_TitleParamNotSet)
            NumPut(&p_Title,LVCOLUMN,(A_PtrSize=8) ? 16:12,PtrType)
                ;-- pszText

        if l_Icon is not Space
            NumPut(l_Icon,LVCOLUMN,(A_PtrSize=8) ? 32:24,"Int")
                ;-- iImage

        ;-- LVM_SETCOLUMN message (returns TRUE if successful)
        SendMessage
            ,% A_IsUnicode ? LVM_SETCOLUMNW:LVM_SETCOLUMNA
            ,p_Column
            ,&LVCOLUMN
            ,,ahk_id %hLV%

        l_RC:=ErrorLevel
        }

    ;-- Width ("Auto" or "AutoHdr")
    if l_RC  ;-- Column successfully updated
        if l_Width in Auto,Autohdr
            if not l_RC:=LVM_SetColumnWidth(hLV,p_Column,l_Width)
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    Error returned from LVM_SetColumnWidth function.
                   )

    Return l_RC
    }


LVM_ModifyItem:  ;-- ##### Temporary label
return

;-- ##### Under construction
;-- Returns TRUE if successful, or FALSE otherwise.
LVM_ModifyItem(hLV
    ,p_Item
    ,p_Options
    ,p_Text1 ="#@!^`%$}|*&"
    ,p_Text2 ="#@!^`%$}|*&"
    ,p_Text3 ="#@!^`%$}|*&"
    ,p_Text4 ="#@!^`%$}|*&"
    ,p_Text5 ="#@!^`%$}|*&"
    ,p_Text6 ="#@!^`%$}|*&"
    ,p_Text7 ="#@!^`%$}|*&"
    ,p_Text8 ="#@!^`%$}|*&"
    ,p_Text9 ="#@!^`%$}|*&"
    ,p_Text10="#@!^`%$}|*&"
    ,p_Text11="#@!^`%$}|*&"
    ,p_Text12="#@!^`%$}|*&"
    ,p_Text13="#@!^`%$}|*&"
    ,p_Text14="#@!^`%$}|*&"
    ,p_Text15="#@!^`%$}|*&"
    ,p_Text16="#@!^`%$}|*&"
    ,p_Text17="#@!^`%$}|*&"
    ,p_Text18="#@!^`%$}|*&"
    ,p_Text19="#@!^`%$}|*&"
    ,p_Text20="#@!^`%$}|*&")
    {
    Return
        ,LVM_AddInsModItem(hLV
            ,"Modify"      ;-- Mode
            ,p_Item
            ,p_Options
            ,p_Text1
            ,p_Text2
            ,p_Text3
            ,p_Text4
            ,p_Text5
            ,p_Text6
            ,p_Text7
            ,p_Text8
            ,p_Text9
            ,p_Text10
            ,p_Text11
            ,p_Text12
            ,p_Text13
            ,p_Text14
            ,p_Text15
            ,p_Text16
            ,p_Text17
            ,p_Text18
            ,p_Text19
            ,p_Text20)
    }


;-----------------------------
;
; Function: LVM_Redraw
;
; Description:
;
;   Attempts to update the appearance/contents of the ListView control by
;   informing the OS that the object needs to be redrawn.
;
;-------------------------------------------------------------------------------
LVM_Redraw(hLV)
    {
    WinSet Redraw,,ahk_id %hLV%
    }


;-----------------------------
;
; Function: LVM_RedrawItems
;
; Description:
;
;   Forces a ListView control to redraw a range of items.
;
; Parameters:
;
;   p_FirstItem - The zero-based index of the first item to redraw.
;
;   p_LastItem - The zero-based index of the last item to redraw.
;
;   p_Repaint -  Set to TRUE to repaint immediately.
;
; Calls To Other Functions:
;
; * <LVM_GetItemCount>
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Remarks:
;
; * The specified items are not actually redrawn until the ListView window
;   receives a WM_PAINT message to repaint.  To repaint immediately, set the
;   p_Repaint parameter to TRUE.
;
;-------------------------------------------------------------------------------
;   #####
;   Changes appear to occur immediately without calling the "UpdateWindow"
;   function.  Need to create an example where the p_Repaint parameter
;   (i.e. call to "UpdateWindow") provides value.
;   #####
LVM_RedrawItems(hLV,p_FirstItem,p_LastItem,p_Repaint=False)
    {
    Static LVM_REDRAWITEMS:=0x1015                      ;-- LVM_FIRST + 21

    ;-- Redraw items
    SendMessage LVM_REDRAWITEMS,p_FirstItem,p_LastItem,,ahk_id %hLV%
    if RC:=ErrorLevel
        if p_Repaint
            if not DllCall("UpdateWindow",(A_PtrSize=8) ? "Ptr":"UInt",hLV)
                outputdebug,
                   (ltrim join`s
                    Function: %A_ThisFunc% -
                    DllCall to "UpdateWindow" failed. A_LastError=%A_LastError%
                   )

    Return RC  ;-- Return value from the LVM_REDRAWITEMS message
    }


;-----------------------------
;
; Function: LVM_Scroll
;
; Description:
;
;   Scrolls the contents of a ListView control.
;
; Parameters:
;
;   p_HScroll, p_VScroll - The number of pixels to scroll horizontally 
;       (p_HScroll) or vertically (p_VScroll).  Use a negative number to scroll
;       to the left (p_HScroll) or up (p_VScroll) and a positive number to
;       scroll to the right (p_HScroll) or down (p_VScroll).  Alternatively,
;       these parameters can contain one or more of the following values:
;
;       (start code)
;       Option  Description
;       ------  -----------
;       Left    Scroll to the left edge of the control.
;       Right   Scroll to the right edge of the control.
;       Top     Scroll to the top of the control.
;       Bottom  Scroll to the bottom of the control.
;
;       To specify more than one option, include a space between each.
;       Ex: "Top Left".  See the *Remarks* section for more information.
;       (end)
;
; Returns:
;
;   If both the p_HScroll or p_VScroll parameters contain integer values or if
;   either the p_HScroll or p_VScroll parameters contain non-zero integer
;   values, TRUE is returned if the request is successful, otherwise FALSE.  For
;   all other values, nothing is returned.
;       
; Remarks:
;
; * If in the List view, any non-zero p_HScroll value is rounded up to the
;   nearest number of pixels that form a whole column.
;
; * When in the Report view, the control can only be scrolled vertically in
;   whole line increments.  Therefore, the value of the p_VScroll parameter will
;   be rounded to the nearest number of pixels that form a whole line.  For
;   example, if the height of a line is 16 pixels and p_VScroll is set to 8, the
;   control will be scrolled by 16 pixels (1 line).  If p_VScroll is set to 7,
;   the control will be scrolled 0 pixels (0 lines).
;
; * The p_HScroll parameter is processed first and then p_VScroll.  If either of
;   these parameters contains multiple values (Ex: "Top Left"), the values are
;   processed individually from left to right.  If there are conflicting values
;   (Ex: "Top Bottom"), the last value specified will take precedence.
;
; * For the "Left" and "Right" options (p_HScroll and/or p_VScroll parameters),
;   this function uses the *WM_HSCROLL* message with the SB_LEFT or SB_RIGHT
;   scroll values to scroll to the left or right edge of the control.  When in
;   the Report view, the message uses a method that animates the scroll action,
;   i.e. the user sees that scrolling is occuring.  There are two methods (that
;   I can think of) for avoiding the animation.  The first method is to avoid
;   using the "Left" and "Right" options and use very large scroll values
;   instead.  For example, the following will scroll to the left edge of the
;   ListView control without animating the scroll event:
;
;       (start code)
;       LV_Scroll(hLV,-999999)          ;-- Scroll to the left edge
;       (end)
;
;   The second method is to turn off Redraw while scrolling.  For example,
;
;       (start code)
;       GUIControl -Redraw,MyListView   ;-- Redraw off
;       LV_Scroll(hLV,"Left","Top")     ;-- Scroll to the top left edge
;       GUIControl +Redraw,MyListView   ;-- Redraw on
;       (end)
;
;   Note: The scrolling animation only occurs when scrolling to the left or
;   right edge ("Left" and "Right" options).  It does not occur when scrolling
;   to the top or bottom ("Top" and "Bottom" options).
;
; * This function can be used with all ListView views.  However, some of the
;   options may not be appropriate for all views and/or may produce unexpected
;   results for some of the views.  Some of the idiosyncrasies have been
;   documented in th section but others have not.  Before implementing, be sure
;   to test the function with all possible views.
;
;-------------------------------------------------------------------------------
LVM_Scroll(hLV,p_HScroll=0,p_VScroll=0)
    {
    Static Dummy8563

          ;-- Horizontal scroll values
          ,SB_LEFT   :=6
          ,SB_RIGHT  :=7

          ;-- Vertical scroll values
          ,SB_TOP    :=6
          ,SB_BOTTOM :=7

          ;-- Messages
          ,LVM_SCROLL:=0x1014                           ;-- LVM_FIRST + 20
          ,WM_HSCROLL:=0x114
          ,WM_VSCROLL:=0x115

    ;-- Initialize
    l_ErrorLevel:=False

    ;-- Scroll
    if p_HScroll is Integer
        {
        if p_VScroll is Integer
            {
            ;-- Both p_HScroll and p_VScroll are integers
            SendMessage LVM_SCROLL,p_HScroll,p_VScroll,,ahk_id %hLV%
            Return ErrorLevel
            }

        if p_HScroll  ;-- Any value other than 0
            {
            SendMessage LVM_SCROLL,p_HScroll,0,,ahk_id %hLV%
            if not l_ErrorLevel:=ErrorLevel
                Return ErrorLevel
            }
        }
     else
        Loop Parse,p_HScroll,%A_Space%
            {
            if InStr(A_LoopField,"Left")
                SendMessage WM_HSCROLL,SB_LEFT,0,,ahk_id %hLV%
             else if InStr(A_LoopField,"Right")
                SendMessage WM_HSCROLL,SB_RIGHT,0,,ahk_id %hLV%
             else if InStr(A_LoopField,"Top")
                SendMessage WM_VSCROLL,SB_TOP,0,,ahk_id %hLV%
             else if InStr(A_LoopField,"Bottom")
                SendMessage WM_VSCROLL,SB_BOTTOM,0,,ahk_id %hLV%
            }

    if p_VScroll is Integer
        {
        if p_VScroll  ;-- Any value other than 0
            {
            SendMessage LVM_SCROLL,0,p_VScroll,,ahk_id %hLV%
            Return ErrorLevel
            }
        }
     else
        Loop Parse,p_VScroll,%A_Space%
            {
            if InStr(A_LoopField,"Left")
                SendMessage WM_HSCROLL,SB_LEFT,0,,ahk_id %hLV%
             else if InStr(A_LoopField,"Right")
                SendMessage WM_HSCROLL,SB_RIGHT,0,,ahk_id %hLV%
             else if InStr(A_LoopField,"Top")
                SendMessage WM_VSCROLL,SB_TOP,0,,ahk_id %hLV%
             else if InStr(A_LoopField,"Bottom")
                SendMessage WM_VSCROLL,SB_BOTTOM,0,,ahk_id %hLV%
            }

    if l_ErrorLevel
        Return l_ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetBkColor
;
; Description:
;
;   Sets the background color of a ListView control.
;
; Parameters:
;
;   p_Color - Background color. [Optional] If null (the default), the
;       background color, if any, is removed.  Note: ListView controls with
;       background colors redraw themselves significantly faster than those
;       without background colors.
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Observations:
;
;   The ListView control usually has some default background color (white on my
;   PC).  If needed, use <LVM_GetBkColor> to collect the current or default
;   background color before setting a new value so that the background color can
;   be reset back to the "before" color if needed.
;
;-------------------------------------------------------------------------------
LVM_SetBkColor(hLV,p_Color="",p_Convert2BGR=True)
    {
    Static Dummy1210

          ;-- Color constants
          ,CLR_DEFAULT:=0xFF000000
          ,CLR_NONE   :=0xFFFFFFFF

          ;-- Message
          ,LVM_SETBKCOLOR:=0x1001                       ;-- LVM_FIRST + 1

    l_Color:=p_Color  ;-- Default if all other conditions are not met
    if p_Color is Space
        l_Color:=CLR_NONE
     else
        if (p_Color>0xFFFFFF)
            l_Color:=p_Color
         else
            if p_Convert2BGR
                l_Color:=((p_Color&0xFF)<<16)
                       +  (p_Color&0xFF00)
                       + ((p_Color>>16)&0xFF)

    ;-- Set background color
    SendMessage LVM_SETBKCOLOR,0,l_Color,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- ##### Have not tested LVBKIF_TYPE_WATERMARK, or LVBKIF_FLAG_ALPHABLEND flags.
;-----------------------------
;
; Function: LVM_SetBKImage
;
; Description:
;
;   Sets the background image in a ListView control.
;
; Parameters:
;
;   p_Image - Contains the handle to a bitmap, file (full path), or URL.  Flags
;       specified in ulFlags determine how this is parameter is used.
;
;   ulFlags - Source, style, and type flags. [Optional] The default is
;       LVBKIF_SOURCE_URL plus LVBKIF_STYLE_TILE.
;
;   xOffsetPercent, yOffsetPercent - Percentage of the control's client area
;       that the image should be offset horizontally and vertically.  For
;       example, at 0 percent, the image will be displayed against the left and
;       top edge of the control's client area.  At 50 percent, the image will be
;       displayed horizontally and vertically centered in the control's client
;       area.  At 100 percent, the image will be displayed against the right and
;       bottom edge of the control's client area.  These members are only valid
;       only when LVBKIF_STYLE_NORMAL is specified in ulFlags.  If both
;       LVBKIF_FLAG_TILEOFFSET and LVBKIF_STYLE_TILE are specified in ulFlags,
;       then the value specifies the pixel, not percentage offset, of the first
;       tile.  Otherwise, the value is ignored.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.  See the *Remarks* section for more
;   information.
;
; Remarks:
;
; * Because the ListView control uses OLE COM to manipulate the background
;   images, the calling script must call *CoInitialize* or *OleInitialize*
;   before sending this message.  It is best to call one of these functions when
;   the script is initialized and call either *CoUninitialize* or
;   *OleUninitialize* when the script is terminating.  See the
;   "LVM_SetBkImage - Example.ahk" script for an example.
;
;   Note: At this writing, AutoHotkey v1.1+ automatically initializes OLE COM on
;   startup so initializing and uninitializing OLE COM for this message is not
;   necessary.
;
; * When a background image is displayed, the ListView control does not
;   automatically redraw the background after an item is unselected unless the
;   LVS_EX_DOUBLEBUFFER style is enabled.  For an AutoHotkey GUI, this style can
;   be enabled by adding the LV0x10000 option when creating the ListView object.
;   The LVS_EX_DOUBLEBUFFER style can also be added/removed via
;   <LVM_SetExtendedStyle>.  Note: The LVS_EX_DOUBLEBUFFER style
;   requires ComCtl32.dll v6.0 (Windows XP+).
;
; * The LVM_SETBKIMAGE message returns zero (tests as FALSE) if ulFlags is set
;   to LVBKIF_SOURCE_NONE.  Yes, this is the documented response.  To keep the
;   function return value consistent (TRUE if successful, otherwise FALSE), TRUE
;   is returned if the ulFlags parameter is set to LVBKIF_SOURCE_NONE.
;
; * The LVM_SETBKIMAGE message will try to collect and render the image
;   specified but it will not fail (return FALSE) if the specified image cannot
;   be found (Ex: File not found, invalid URL, COM not initialized, etc.).  This
;   behavior allows for temporary environment problems to occur (Ex: internet
;   connection is unavailable, remote image server is down, etc.) without
;   interfering with the operation of the ListView control.
;
;-------------------------------------------------------------------------------
LVM_SetBkImage(hLV,p_Image,ulFlags=0x12,xOffsetPercent=0,yOffsetPercent=0)
    {
    Static Dummy7532

          ;-- Background image lags
          ,LVBKIF_SOURCE_NONE    :=0x0
          ,LVBKIF_SOURCE_HBITMAP :=0x1
          ,LVBKIF_SOURCE_URL     :=0x2
          ,LVBKIF_SOURCE_MASK    :=0x3
          ,LVBKIF_STYLE_NORMAL   :=0x0
          ,LVBKIF_STYLE_TILE     :=0x10
          ,LVBKIF_FLAG_TILEOFFSET:=0x100
          ,LVBKIF_TYPE_WATERMARK :=0x10000000
          ,LVBKIF_FLAG_ALPHABLEND:=0x20000000

          ;-- Messages
          ,LVM_SETBKIMAGEA:=0x1044                      ;-- LVM_FIRST + 68
          ,LVM_SETBKIMAGEW:=0x108A                      ;-- LVM_FIRST + 138

;;;;;    ;-- Parameters
;;;;;    if ulFlags is Space
;;;;;        ulFlags:=LVBKIF_SOURCE_URL|LVBKIF_STYLE_TILE

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- Define/Populate LVBKIMAGE structure
    VarSetCapacity(LVBKIMAGE,(A_PtrSize=8) ? 40:24,0)
    NumPut(ulFlags,LVBKIMAGE,0,"UInt")                  ;-- ulFlags

    ;-- Bitmap
    if (ulFlags & LVBKIF_SOURCE_HBITMAP or ulFlags & LVBKIF_TYPE_WATERMARK)
        NumPut(p_Image,LVBKIMAGE,(A_PtrSize=8) ? 8:4,PtrType)
            ;-- hbm

    ;-- File or URL
    if ulFlags & LVBKIF_SOURCE_URL
        NumPut(&p_Image,LVBKIMAGE,(A_PtrSize=8) ? 16:8,PtrType)
            ;-- pszImage

    ;-- Offset
    NumPut(xOffsetPercent,LVBKIMAGE,(A_PtrSize=8) ? 28:16,"UInt")
        ;-- xOffsetPercent

    NumPut(yOffsetPercent,LVBKIMAGE,(A_PtrSize=8) ? 32:20,"UInt")
        ;-- yOffsetPercent

    ;-- Set background image
    SendMessage
        ,% A_IsUnicode ? LVM_SETBKIMAGEW:LVM_SETBKIMAGEA
        ,0
        ,&LVBKIMAGE
        ,,ahk_id %hLV%

    Return ErrorLevel ? True:(ulFlags=LVBKIF_SOURCE_NONE) ? True:False
    }


;------------------------------
;
; Function: LVM_SetCallbackMask
;
; Description:
;
;   Sets the callback mask for a ListView control.
;
; Parameters:
;
;   p_CallbackMask - Callback mask.  See the function's static variables for a
;       list of possible values.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
;   This message is a small piece of an advanced feature of the ListView
;   control.  See the Microsoft documentation for more information.
;
;-------------------------------------------------------------------------------
LVM_SetCallbackMask(hLV,p_CallbackMask)
    {
    Static Dummy7445

          ;-- State flags
          ,LVIS_FOCUSED       :=0x1
          ,LVIS_SELECTED      :=0x2
          ,LVIS_CUT           :=0x4
          ,LVIS_DROPHILITED   :=0x8
          ,LVIS_OVERLAYMASK   :=0xF00
          ,LVIS_STATEIMAGEMASK:=0xF000

          ;-- Message
          ,LVM_SETCALLBACKMASK:=0x100B                  ;-- LVM_FIRST + 11

    ;-- Set callback mask
    SendMessage LVM_SETCALLBACKMASK,p_CallbackMask,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetCheckState
;
; Description:
;
;   Check (add check mark to) or uncheck (remove the check mark from) an item in
;   the ListView control.
;
; Parameters:
;
;   p_Item - Zero-based index of the item.  Set to -1 to change all items.
;
;   p_Checked - Set to TRUE to check item; FALSE to uncheck.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_SetItemState>
;
; Remarks:
;
; * This function should only be used on a ListView control with the
;   LVS_EX_CHECKBOXES style.
;
; * This function emulates the ListView_SetCheckState macro.
;
;-------------------------------------------------------------------------------
LVM_SetCheckState(hLV,p_Item,p_Checked)
    {
    Static Dummy0648

          ;-- Item state flags
          ,LVIS_UNCHECKED     :=0x1000
          ,LVIS_CHECKED       :=0x2000

          ;-- Message
          ,LVIS_STATEIMAGEMASK:=0xF000

    Return LVM_SetItemState(hLV,p_Item,p_Checked ? LVIS_CHECKED:LVIS_UNCHECKED,LVIS_STATEIMAGEMASK)
    }


;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
;-- ##### Experimental only.  Do not use
LVM_SetColumn(hLV)
    {
    Static Dummy1928
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_SETCOLUMNA        :=0x101A               ;-- LVM_FIRST + 26
          ,LVM_SETCOLUMNW        :=0x1060               ;-- LVM_FIRST + 96

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;-- Define/Populate LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_TEXT,LVCOLUMN,0,"UInt")                 ;-- mask
    NumPut(&p_Text,  LVCOLUMN,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- pszText

    ;-- Set column
    SendMessage
        ,% A_IsUnicode ? LVM_SETCOLUMNW:LVM_SETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;------------------------------
;
; Function: LVM_SetColumnAlignment
;
; Description:
;
;   Specify the text alignment of a ListView column.
;
; Parameters:
;
;   p_Justify - Alignment flag.  This parameter can contains the appropriate
;       alignment flag (the value of LVCFMT_LEFT, LVCFMT_RIGHT, or
;       LVCFMT_CENTER) or can contain the strings "Left", "Right", or "Center".
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * If needed, use <LVM_Redraw> to force the ListView control to correctly show
;   the column alignment changes.
;
;-------------------------------------------------------------------------------
LVM_SetColumnAlignment(hLV,p_Column,p_Justify=0)
    {
    Static Dummy9879
          ,FirstCall:=True
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_GETCOLUMNA        :=0x1019       ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW        :=0x105F       ;-- LVM_FIRST + 95
          ,LVM_SETCOLUMNA        :=0x101A       ;-- LVM_FIRST + 26
          ,LVM_SETCOLUMNW        :=0x1060       ;-- LVM_FIRST + 96

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;-- p_Justify
    if p_Justify is not Integer
        {
        StringUpper p_Justify,p_Justify,T  ;-- Just in case StringCaseSense is On
        if (p_Justify="Left")
            p_Justify:=LVCFMT_LEFT
         else
            if (p_Justify="Right")
                p_Justify:=LVCFMT_RIGHT
             else
                if (p_Justify="Center")
                    p_Justify:=LVCFMT_CENTER
                 else
                    p_Justify:=LVCFMT_LEFT
        }

    ;[==================]
    ;[    Collect the   ]
    ;[  current format  ]
    ;[==================]
    ;-- Create/Populate LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_FMT,LVCOLUMN,0,"UInt")                  ;-- mask

    ;-- LVM_GETCOLUMN message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    ;-- Bounce if not successful
    if not ErrorLevel
        Return False

    ;-- Extract format
    l_FMT:=NumGet(LVCOLUMN,4,"Int")                     ;-- fmt

    ;[=================]
    ;[  Update format  ]
    ;[=================]
    if (p_Justify=LVCFMT_LEFT)
        {
        l_FMT&=~LVCFMT_RIGHT
        l_FMT&=~LVCFMT_CENTER
        }

    if (p_Justify=LVCFMT_RIGHT)
        {
        l_FMT&=~LVCFMT_CENTER
        l_FMT|=LVCFMT_RIGHT
        }

    if (p_Justify=LVCFMT_CENTER)
        {
        l_FMT&=~LVCFMT_RIGHT
        l_FMT|=LVCFMT_CENTER
        }

    ;[=================]
    ;[  Update column  ]
    ;[=================]
    ;-- Update LVCOLUMN structure
    NumPut(l_FMT,LVCOLUMN,4,"Int")                      ;-- fmt

    ;-- LVM_SETCOLUMN message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_SETCOLUMNW:LVM_SETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetColumnIcon
;
; Description:
;
;   Sets the icon for a ListView column header.
;
; Parameters:
;
;   p_Icon - Zero-based icon index.  Set to -1 to remove the column header icon.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Remarks:
;
;   The column icon is displayed in the column header and is only visible in the
;   Report view.  To set the icon(s) that are displayed with the ListView data,
;   use <LVM_SetItemIcon>.
;
;-------------------------------------------------------------------------------
LVM_SetColumnIcon(hLV,p_Column,p_Icon)
    {
    Static Dummy6759
          ,FirstCall:=True
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_FMT              :=0x1
          ,LVCF_WIDTH            :=0x2
          ,LVCF_TEXT             :=0x4
          ,LVCF_SUBITEM          :=0x8
          ,LVCF_IMAGE            :=0x10
          ,LVCF_ORDER            :=0x20
          ,LVCF_MINWIDTH         :=0x40         ;-- Version 6.00 and Windows Vista
          ,LVCF_DEFAULTWIDTH     :=0x80         ;-- Version 6.00 and Windows Vista
          ,LVCF_IDEALWIDTH       :=0x100        ;-- Version 6.00 and Windows Vista

          ;-- Format flags
          ,LVCFMT_LEFT           :=0x0
          ,LVCFMT_RIGHT          :=0x1
          ,LVCFMT_CENTER         :=0x2
          ,LVCFMT_JUSTIFYMASK    :=0x3
          ,LVCFMT_FIXED_WIDTH    :=0x100        ;-- Version 6.00 and Windows Vista
          ,LVCFMT_IMAGE          :=0x800
          ,LVCFMT_BITMAP_ON_RIGHT:=0x1000
          ,LVCFMT_COL_HAS_IMAGES :=0x8000
          ,LVCFMT_NO_DPI_SCALE   :=0x40000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_FIXED_RATIO    :=0x80000      ;-- Version 6.00 and Windows Vista
          ,LVCFMT_SPLITBUTTON    :=0x1000000    ;-- Version 6.00 and Windows Vista

          ;-- Messages
          ,LVM_GETCOLUMNA        :=0x1019               ;-- LVM_FIRST + 25
          ,LVM_GETCOLUMNW        :=0x105F               ;-- LVM_FIRST + 95
          ,LVM_SETCOLUMNA        :=0x101A               ;-- LVM_FIRST + 26
          ,LVM_SETCOLUMNW        :=0x1060               ;-- LVM_FIRST + 96

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;[==================]
    ;[    Collect the   ]
    ;[  current format  ]
    ;[==================]
    ;-- Create/Populate LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_FMT,LVCOLUMN,0,"UInt")                  ;-- mask

    ;-- LVM_GETCOLUMN message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_GETCOLUMNW:LVM_GETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    ;-- Bounce if not successful
    if not ErrorLevel
        Return False

    l_FMT:=NumGet(LVCOLUMN,4,"Int")

    ;[=================]
    ;[  Update column  ]
    ;[=================]
    ;-- Build new mask and format
    l_Mask:=LVCF_FMT
    if (p_Icon>-1)  ;-- Regular icon
        {
        l_Mask|=LVCF_IMAGE
        l_FMT |=LVCFMT_IMAGE
        }
     else
        ;-- Don't show column icon
        l_FMT&=~LVCFMT_IMAGE

    ;-- Populate LVCOLUMN structure
    NumPut(l_Mask,LVCOLUMN,0,"UInt")                    ;-- mask
    NumPut(l_FMT, LVCOLUMN,4,"Int")                     ;-- fmt
    NumPut(p_Icon,LVCOLUMN,(A_PtrSize=8) ? 32:24,"Int") ;-- iImage
        ;-- Note: This member is ignored if p_Item=-1

    ;-- LVM_SETCOLUMN message (returns TRUE if successful)
    SendMessage
        ,% A_IsUnicode ? LVM_SETCOLUMNW:LVM_SETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetColumnOrder
;
; Description:
;
;   Sets the left-to-right order of columns in a ListView control.
;
; Parameters:
;
;   p_ColumnOrderList - Delimited list of column indexes in the order to be
;       shown.
;
;   p_Delimiter - Character delimiter for p_ColumnOrderList. [Optional] The
;       default is a comma (",").
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Remarks:
;
;   If needed, use <LVM_Redraw> to force the ListView control to correctly show
;   the column order changes.
;
;-------------------------------------------------------------------------------
LVM_SetColumnOrder(hLV,p_ColumnOrderList,p_Delimiter=",")
    {
    Static LVM_SETCOLUMNORDERARRAY:=0x103A              ;-- LVM_FIRST + 58

    ;-- Get the total number of columns
    l_ColumnCount:=LVM_GetColumnCount(hLV)

    ;-- Create/Load iArray
    VarSetCapacity(iArray,l_ColumnCount*4,0)
    Loop Parse,p_ColumnOrderList,%p_Delimiter%
        NumPut(A_LoopField,iArray,(A_Index-1)*4,"Int")

    ;-- Set column order
    SendMessage LVM_SETCOLUMNORDERARRAY,l_ColumnCount,&iArray,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- Description: Sets the left-to-right order of columns in a ListView control.
LVM_SETCOLUMNORDERARRAY()
    {
    Static LVM_SETCOLUMNORDERARRAY:=0x103A              ;-- LVM_FIRST + 58
    }


;-----------------------------
;
; Function: LVM_SetColumnTitle
;
; Description:
;
;   Set the title of a ListView column.
;
; Parameters:
;
;   p_Column - Zero-based column index.
;
;   p_Title - Text for the column header.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_SetColumnTitle(hLV,p_Column,p_Title)
    {
    Static Dummy6358
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVCOLUMN

          ;-- Mask flags
          ,LVCF_TEXT:=0x4

          ;-- Messages
          ,LVM_SETCOLUMNA:=0x101A                       ;-- LVM_FIRST + 26
          ,LVM_SETCOLUMNW:=0x1060                       ;-- LVM_FIRST + 96

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVCOLUMN structure
        sizeofLVCOLUMN:=LVM_GetSizeOfLVCOLUMN()
        }

    ;-- Define/Populate LVCOLUMN structure
    VarSetCapacity(LVCOLUMN,sizeofLVCOLUMN,0)
    NumPut(LVCF_TEXT,LVCOLUMN,0,"UInt")                 ;-- mask
    NumPut(&p_Title, LVCOLUMN,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- pszText

    ;-- Set column
    SendMessage
        ,% A_IsUnicode ? LVM_SETCOLUMNW:LVM_SETCOLUMNA
        ,p_Column
        ,&LVCOLUMN
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetColumnWidth
;
; Description:
;
;   Changes the width of a column in Report view or the width of all columns in
;   List view.
;
; Parameters:
;
;   p_Column - Zero-based index of a valid column. [Optional] Set to -1 (the
;       default) to set all columns to the selected width.  If in "List" view,
;       this parameter must be set to zero.
;
;   p_Width - New width of the column, in pixels. [Optional]  Set to "Auto" (the
;       default) to automatically size the column.  Set to "AutoHdr" to
;       automatically size the column to fit the header text.  If "AutoHdr" is
;       used with the last column, the width is set to fill the remaining width
;       of the control.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Calls To Other Functions:
;
; * <LVM_GetColumnCount>
;
;-------------------------------------------------------------------------------
LVM_SetColumnWidth(hLV,p_Column=-1,p_Width="Auto")
    {
    Static Dummy7956

          ;-- Autosize options
          ,LVSCW_AUTOSIZE          :=-1
          ,LVSCW_AUTOSIZE_USEHEADER:=-2

          ;-- Messages
          ,LVM_SETCOLUMNWIDTH      :=0x101E             ;-- LVM_FIRST + 30

    ;-- Parameters
    if p_Width is not Integer
        {
        p_Width=%p_Width%               ;-- AutoTrim
        StringUpper p_Width,p_Width,T   ;-- Just in case StringCaseSense is On
        if (p_Width="Autohdr")
            p_Width:=LVSCW_AUTOSIZE_USEHEADER
         else  ;-- everything else
            p_Width:=LVSCW_AUTOSIZE
        }

    ;-- Set column width
    if (p_Column=-1)  ;-- All columns
        Loop % LVM_GetColumnCount(hLV)
            {
            SendMessage LVM_SETCOLUMNWIDTH,A_Index-1,p_Width,,ahk_id %hLV%
            if not ErrorLevel
                Break
            }
     else
        SendMessage LVM_SETCOLUMNWIDTH,p_Column,p_Width,,ahk_id %hLV%

    Return ErrorLevel
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Need to clean up the list of static variables
;------------------------------
;
; Function: LVM_SetExtendedStyle
;
; Description:
;
;   Sets extended styles in a ListView control.
;
; Parameters:
;
;   p_Style - A value that specifies which styles in p_StyleMask are to be
;       affected.  This parameter can be a combination of extended ListView
;       styles.  Only the extended styles included in the p_Style parameter will
;       be changed.  All other styles will be maintained as they are.  If this
;       parameter is zero, all of the styles in p_StyleMask will be affected.
;
;   p_StyleMask - A value that specifies which extended ListView styles to set.
;       This parameter can be a combination of extended ListView Styles.  Styles
;       that are not set, but that are specified in the p_Style parameter, are
;       removed.
;
; Returns:
;
;   Integer value that contains the previous extended Listview control styles.
;
; Remarks:
;
; * The message format allows modification to one or more extended styles
;   without having to retrieve the existing styles first.  For example, if
;   p_Style is set to LVS_EX_FULLROWSELECT and  p_StyleMask is set to 0, the
;   LVS_EX_FULLROWSELECT style will be cleared but all other styles will remain
;   the same.
;
; * If this message is used to set the LVS_EX_CHECKBOXES style, any previously
;   set state image index will be discarded.  All check boxes will be
;   initialized to the unchecked state.
;
;-------------------------------------------------------------------------------
LVM_SetExtendedStyle(hLV,p_Style,p_StyleMask)
    {
    Static Dummy4056

          ;-- Extended styles
          ,LVS_EX_GRIDLINES            :=0x1
          ,LVS_EX_SUBITEMIMAGES        :=0x2
          ,LVS_EX_CHECKBOXES           :=0x4
          ,LVS_EX_TRACKSELECT          :=0x8
          ,LVS_EX_HEADERDRAGDROP       :=0x10
          ,LVS_EX_FULLROWSELECT        :=0x20
          ,LVS_EX_ONECLICKACTIVATE     :=0x40
          ,LVS_EX_TWOCLICKACTIVATE     :=0x80
          ,LVS_EX_FLATSB               :=0x100
          ,LVS_EX_REGIONAL             :=0x200          ;-- Version 4.71 thru 5.80 only. Not supported on Windows Vista.
          ,LVS_EX_INFOTIP              :=0x400
          ,LVS_EX_UNDERLINEHOT         :=0x800
          ,LVS_EX_UNDERLINECOLD        :=0x1000
          ,LVS_EX_MULTIWORKAREAS       :=0x2000
          ,LVS_EX_LABELTIP             :=0x4000
          ,LVS_EX_BORDERSELECT         :=0x8000
          ,LVS_EX_DOUBLEBUFFER         :=0x10000        ;-- Version 6.0+
          ,LVS_EX_HIDELABELS           :=0x20000        ;-- Version 6.0+
          ,LVS_EX_SINGLEROW            :=0x40000        ;-- Version 6.0+ (Not used)
          ,LVS_EX_SNAPTOGRID           :=0x80000        ;-- Version 6.0+
          ,LVS_EX_SIMPLESELECT         :=0x100000       ;-- Version 6.0+
          ,LVS_EX_JUSTIFYCOLUMNS       :=0x200000       ;-- Windows Vista+
          ,LVS_EX_TRANSPARENTBKGND     :=0x400000       ;-- Windows Vista+
          ,LVS_EX_TRANSPARENTSHADOWTEXT:=0x800000       ;-- Windows Vista+
          ,LVS_EX_AUTOAUTOARRANGE      :=0x1000000      ;-- Windows Vista+
          ,LVS_EX_HEADERINALLVIEWS     :=0x2000000      ;-- Windows Vista+
          ,LVS_EX_DontKnowWhatThisIs1  :=0x4000000      ;-- Windows Vista+
          ,LVS_EX_AUTOCHECKSELECT      :=0x8000000      ;-- Windows Vista+
          ,LVS_EX_AUTOSIZECOLUMNS      :=0x10000000     ;-- Windows Vista+
          ,LVS_EX_DontKnowWhatThisIs2  :=0x20000000     ;-- Windows Vista+
          ,LVS_EX_COLUMNSNAPPOINTS     :=0x40000000     ;-- Windows Vista+
          ,LVS_EX_COLUMNOVERFLOW       :=0x80000000     ;-- ??

          ;-- Message
          ,LVM_SETEXTENDEDLISTVIEWSTYLE:=0x1036         ;-- LVM_FIRST + 54

    SendMessage LVM_SETEXTENDEDLISTVIEWSTYLE,p_Style,p_StyleMask,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetFocus
;
; Description:
;
;   Sets input focus to the specified ListView control.
;
; Parameters:
;
;   p_ActivateParent - If TRUE, the function will call <LVM_ActivateParent>
;       which will activate the parent window if it is not already active.  The
;       default is FALSE.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Calls To Other Functions:
;
; * <LVM_ActivateParent>
; * <LVM_GetParent>
; * <LVM_HasFocus>
;
; Remarks:
;
; * Functional input focus (aka "keyboard focus") can only be achieved if the
;   control has focus AND the parent window is active (foremost).  If requested,
;   this function will activate the parent window if is not already active.
;
; * For AutoHotkey GUIs, use the
;   *<GUIControl at http://www.autohotkey.com/docs/commands/GuiControl.htm>*
;   command for improved efficiency.  Ex: GUIControl 32:Focus,MyListView
;
; * This function uses the AutoHotKey
;   *<ControlFocus at http://www.autohotkey.com/docs/commands/ControlFocus.htm>*
;   command.  See the AHK documentation for additional restrictions
;   (Ex: *<SetControlDelay at http://www.autohotkey.com/docs/commands/SetControlDelay.htm>*).
;
; * This function can be used to set focus on any control.  Just specify the
;   handle to the desired control as the first parameter.
;   Ex: LVM_SetFocus(hEdit) where "hEdit" is the handle to an Edit control.
;
;-------------------------------------------------------------------------------
LVM_SetFocus(hLV,p_ActivateParent=False)
    {
    ;-- If requested, activate parent
    if p_ActivateParent
        if not LVM_ActivateParent(hLV)
            Return False

    ;-- Does the control already have focus?
    if LVM_HasFocus(hLV)
        Return True

    ;-- Set focus
    ControlFocus,,ahk_id %hLV%
    Return ErrorLevel ? False:True
    }


;------------------------------
;
; Function: LVM_SetFont
;
; Description:
;
;   Sets the font that the ListView control is to use when drawing text.
;
; Parameters:
;
;   hLV - Handle to the ListView control.
;
;   hFont - Handle to the font (HFONT).  Set to 0 to use the default system
;       font.
;
;   p_Redraw - Specifies whether the control should be redrawn immediately upon
;       setting the font.  If set to TRUE, the control redraws itself.
;
; Remarks:
;
; * This function can be used to set the font on any control.  Just specify
;   the handle to the desired control as the first parameter.
;   Ex: LVM_SetFont(hEdit,hFont) where "hEdit" is the handle to an Edit control.
;
; * The size of the control does not change as a result of receiving this
;   message.  To avoid clipping text that does not fit within the boundaries of
;   the control, the program should set/correct the size of the control window
;   before it sets the font.
;
;-------------------------------------------------------------------------------
LVM_SetFont(hLV,hFont,p_Redraw=False)
    {
    Static WM_SETFONT:=0x30
    SendMessage WM_SETFONT,hFont,p_Redraw,,ahk_ID %hLV%
    }


;------------------------------
;
; Function: LVM_SetHotCursor
;
; Description:
;
;   Sets the HCURSOR (handle to the cursor) that the ListView control uses when
;   the pointer is over an item while hot tracking is enabled.
;
; Parameters:
;
;   hCursor - Handle to the cursor to be set.
;
; Returns:
;
;   An HCURSOR value that is the previous hot cursor.
;
; Remarks:
;
;   The hot cursor is only shown when hot tracking is enabled.  Hot tracking is
;   enabled when the ListView control is using the LVS_EX_TRACKSELECT,
;   LVS_EX_ONECLICKACTIVATE, or LVS_EX_TWOCLICKACTIVATE extended ListView style.
;
;-------------------------------------------------------------------------------
LVM_SetHotCursor(hLV,hCursor)
    {
    Static LVM_SETHOTCURSOR:=0x103E                     ;-- LVM_FIRST + 62
    SendMessage LVM_SETHOTCURSOR,0,hCursor,,ahk_ID %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetHotItem
;
; Description:
;
;   Sets the hot item in a ListView control.
;
; Parameters:
;
;   p_Item - Zero-based index of the item to be set as the hot item.
;
; Returns:
;
;   The index of the item that was previously hot.
;
;-------------------------------------------------------------------------------
LVM_SetHotItem(hLV,p_Item)
    {
    Static LVM_SETHOTITEM:=0x103C                       ;-- LVM_FIRST + 60
    SendMessage LVM_SETHOTITEM,p_Item,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;------------------------------
;
; Function: LVM_SetHoverTime
;
; Description:
;
;   Sets the amount of time that the mouse cursor must hover over an item before
;   it is selected.
;
; Parameters:
;
;   p_HoverTime - The new amount of time, in milliseconds, that the mouse cursor
;       must hover over an item before it is selected.  If set to -1 (the
;       default), the hover time is set to the default hover time.
;
; Returns:
;
;   The previous hover time.  If the previous hover time was the default hover
;   time, -1 is returned.
;
; Remarks:
;
; * The hover time only affects ListView controls that have the
;   LVS_EX_TRACKSELECT, LVS_EX_ONECLICKACTIVATE, or LVS_EX_TWOCLICKACTIVATE
;   extended ListView style.
;
; * This message only affects the hover time on the specified ListView control.
;   It does not affect the hover time on other controls or other windows.
;
; * The default hover time is determined by the following registry key:
;
;       (start code)
;       HKEY_CURRENT_USER\Control Panel\Mouse\MouseHoverTime
;       (end)
;
;   The default hover time can be modfied by updating the registry directly,
;   using a utility (Ex: TweakUI), or by calling the "SystemParametersInfo" API
;   function. 
;
; Observations:
;
;   Setting the hover time to 0 does not work as expected (no hover time delay).
;   When set to 0, the hover time appears to be the default value.  To use the
;   shortest hover time possible, set to 1.
;
;-------------------------------------------------------------------------------
LVM_SetHoverTime(hLV,p_HoverTime=-1)
    {
    Static LVM_SETHOVERTIME:=0x1047                     ;-- LVM_FIRST + 71
    SendMessage LVM_SETHOVERTIME,0,p_HoverTime,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;------------------------------
;
; Function: LVM_SetIconSpacing
;
; Description:
;
;   Sets the spacing between icons in ListView controls set to the LVS_ICON
;   style.
;
; Parameters:
;
;   X - The distance, in pixels, to set between icons on the X-axis.
;
;   Y - the distance, in pixels, to set between icons on the Y-axis.
;
; Returns:
;
;   A unsigned integer that holds the previous X-axis spacing (in the LOWORD)
;   and the previous Y-axis spacing (in the HIWORD), in pixels.  To extract
;   these values from the return value, use the following logic:
;
;       (start code)
;       RC:=LVM_SetIconSpacing(hLV,...)
;       PreviousX:=RC & 0xFFFF  ;-- LOWORD
;       PreviousY:=RC >> 16     ;-- HIWORD
;       (end)
;
; Remarks:
;
;   If needed, use <LVM_Redraw> to force the ListView control to correctly show
;   the item spacing changes.
;
;-------------------------------------------------------------------------------
LVM_SetIconSpacing(hLV,X,Y)
    {
    Static LVM_SETICONSPACING:=0x1035                   ;-- LVM_FIRST + 53
    SendMessage LVM_SETICONSPACING,0,(Y<<16)|X,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetImageList
;
; Description:
;
;   Assigns an image list to a ListView control.
;
; Parameters:
;
;   hIL - Handle to the image list to assign.
;
;   ILTyple - Image List type.  See the function's static variables for a list
;   of values.
;
; Returns:
;
;   Returns the handle to the image list previously associated with the control
;   if successful, or FALSE otherwise.
;
; Remarks:
;
;   Use the AutoHotkey
;   *<IL_Create at http://www.autohotkey.com/docs/commands/ListView.htm#IL_Create>*,
;   *<IL_Add at http://www.autohotkey.com/docs/commands/ListView.htm#IL_Add>*,
;   and
;   *<IL_Destroy at http://www.autohotkey.com/docs/commands/ListView.htm#IL_Destroy>*
;   functions to create, add to, and if needed, destroy image lists.
;
;-------------------------------------------------------------------------------
LVM_SetImageList(hLV,hIL,ILType=1)
    {
    Static Dummy9371

          ;-- Image list types
          ,LVSIL_NORMAL     :=0     ;-- Image list with large icons
          ,LVSIL_SMALL      :=1     ;-- Image list with small icons
          ,LVSIL_STATE      :=2     ;-- Image list with state images
          ,LVSIL_GROUPHEADER:=3     ;-- Image list for group header

          ;-- Message
          ,LVM_SETIMAGELIST :=0x1003                    ;-- LVM_FIRST + 3

    SendMessage LVM_SETIMAGELIST,ILType,hIL,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetInfotip
;
; Description:
;
;   Sets the tooltip text for a ListView item in delayed response to the
;   LVN_GETINFOTIP notification.
;
; Returns:
;
;   TRUE if the tooltip text is set successful, or FALSE otherwise.
;
; Requirements:
;
;   Windows XP+
;
; Calls To Other Functions:
;
; * <LVM_ANSI2Unicode>
;
; Remarks:
;
; * The infotip feature is only activated when the LVS_EX_INFOTIP extended style
;   is added to the ListView control.
;
; * The LVM_SETINFOTIP message can only be sent in response to a LVN_GETINFOTIP
;   notification which is sent via a WM_NOTIFY message.  This notification is
;   sent when the user moves the mouse pointer over a ListView item and the
;   control requests additional text information to be displayed in a tooltip.
;   See the example script included with this library for an example on how to
;   use this message.
;
;-------------------------------------------------------------------------------
LVM_SetInfotip(hLV,p_Item,p_Text)
    {
    Static LVM_SETINFOTIP:=0x10AD                       ;-- LVM_FIRST + 173

    ;-- Workaround for AutoHotkey Basic
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

    ;-- If neeced, convert text to Unicode
    wText:=p_Text
    if not A_IsUnicode
        LVM_ANSI2Unicode(&p_Text,wText)

    ;-- Define/Populate LVSETINFOTIP structure
    cbSize:=VarSetCapacity(LVSETINFOTIP,(A_PtrSize=8) ? 24:20,0)
    NumPut(cbSize,LVSETINFOTIP,0,"UInt")                ;-- cbSize
    NumPut(0,     LVSETINFOTIP,4,"UInt")                ;-- dwFlags
    NumPut(&wText,LVSETINFOTIP,8,PtrType)               ;-- pszText
    NumPut(p_Item,LVSETINFOTIP,(A_PtrSize=8) ? 16:12,"Int")
        ;-- iItem

    ;-- Set Infotip
    SendMessage LVM_SETINFOTIP,0,&LVSETINFOTIP,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetInsertMark
;
; Description:
;
;   Sets the insertion point to the defined position.
;
; Parameters:
;
;   p_Item - Item next to which the insertion point is set.  Set to -1 to remove
;       the insertion point.
;
;   dwFlags - Flag that specifies where the insertion point should appear.  If
;       set to 0 (the default), the insertion point appears before the item
;       specified.  If set to 1 (aka LVIM_AFTER), the insertion point appears
;       after the item specified.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.  FALSE is also returned if the
;   insertion point does not apply in the current view or if the LVS_AUTOARRANGE
;   style is not set.  See the *Remarks* section for more information.
;
; Requirement:
;
;   Windows XP+
;
; Remarks:
;
; * An insertion point can only appear if the control is in the Icon, Small
;   Icon, or Tile view, and is not in Group View mode.
;
; * The insertion point feature is only enabled if the LVS_AUTOARRANGE window
;   style is set.
;
;-------------------------------------------------------------------------------
LVM_SetInsertMark(hLV,p_Item,dwFlags=0x0)
    {
    Static Dummy4219

          ;-- Insert mark flags
          ,LVIM_AFTER       :=0x1

          ;-- Message
          ,LVM_SETINSERTMARK:=0x10A6                    ;-- LVM_FIRST + 166


    ;-- Define/Populate LVINSERTMARK structure
    VarSetCapacity(LVINSERTMARK,16,0)
    NumPut(16,     LVINSERTMARK,0,"UInt")               ;-- cbSize
    NumPut(dwFlags,LVINSERTMARK,4,"UInt")               ;-- dwFlags
    NumPut(p_Item, LVINSERTMARK,8,"Int")                ;-- iItem

    ;-- Set Insert Mark
    SendMessage LVM_SETINSERTMARK,0,&LVINSERTMARK,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetInsertMarkColor
;
; Description:
;
;   Sets the color of the insertion point.
;
; Parameters:
;
;   p_Color - Insert point color. [Optional] If null (the default), the insert
;       point color is set to 0xFF000000 (CLR_DEFAULT).
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Returns:
;
;   The previous insert point color (BGR format).  Possible values include
;   0xFF000000 (CLR_DEFAULT) and 0xFFFFFFFF (CLR_NONE) (rare).
;
; Requirement:
;
;   Windows XP+
;
;-------------------------------------------------------------------------------
LVM_SetInsertMarkColor(hLV,p_Color="",p_Convert2BGR=True)
    {
    Static Dummy4580

          ;-- Color constants
          ,CLR_DEFAULT:=0xFF000000
          ,CLR_NONE   :=0xFFFFFFFF

          ;-- Message
          ,LVM_SETINSERTMARKCOLOR:=0x10AA               ;-- LVM_FIRST + 170

    l_Color:=p_Color  ;-- Default if all other conditions are not met
    if p_Color is Space
        l_Color:=CLR_DEFAULT
     else
        if (p_Color>0xFFFFFF)
            l_Color:=p_Color
         else
            if p_Convert2BGR
                l_Color:=((p_Color&0xFF)<<16)
                       +  (p_Color&0xFF00)
                       + ((p_Color>>16)&0xFF)

    ;-- Set insert mark color
    SendMessage LVM_SETINSERTMARKCOLOR,0,l_Color,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- Description: Sets some or all of a ListView item's attributes.
LVM_SETITEM()
    {
    Static LVM_SETITEMA:=0x1006                         ;-- LVM_FIRST + 6
          ,LVM_SETITEMW:=0x104C                         ;-- LVM_FIRST + 76
    }

;-- ##### Under construction
;-- ##### Need a test for this
;-- Description: Causes the ListView control to allocate memory for the
;   specified number of items.
;-- ##### If the control is empty, there is anecdotal information out there that
;   this command provides the most value if called immediately after the
;   first item is added to the control.\
;-- p_NumberOfItems - Number of items that the ListView control will ultimately
;   contain.
;-- Returns TRUE if successful, or FALSE otherwise.  Note: This is a minor
;   modification to value returned from the LVM_SETITEMCOUNT message.
LVM_SetItemCount(hLM,p_NumberOfItems,p_Flags=0x0)  ;-- ##### Not sure if p_Flags should have an other-than-zero default.
    {
    Static Dummy8558

          ;-- Set item count constants 
          ,LVSICF_NOINVALIDATEALL:=0x1
                ;-- The ListView control will not repaint unless affected items
                ;   are currently in view.

          ,LVSICF_NOSCROLL       :=0x2
                ;-- The ListView control will not change the scroll position
                ;   when the item count changes.

          ;-- Message
          ,LVM_SETITEMCOUNT      :=0x102F               ;-- LVM_FIRST + 47

    SendMessage LVM_SETITEMCOUNT,p_NumberOfItems,p_Flags,,ahk_id %hLV%
    Return ErrorLevel ? True:False
    }


;-----------------------------
;
; Function: LVM_SetItemIcon
;
; Description:
;
;   Adds or removes an icon to/from a ListView item or subitem.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Column - Zero-based column index.  Set to 0 to set the item icon.  Set to
;       a valid zero-based column index (other than 0) to set the icon for a
;       subitem.  See the *Remarks* section for more information.
;
;   p_Icon - Zero-based icon index.  Set to -1 to remove the icon.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Remarks:
;
; * Item and/or subitem icons are not displayed unless an image list is attached
;   to the ListView control.  Use <LVM_SetImageList> or the AutoHotkey
;   *<LV_SetImageList at http://www.autohotkey.com/docs/commands/ListView.htm#LV_SetImageList>*
;   function to attach the desired image list(s) to the ListView control.
;
; * Subitem icons (p_Column>0) cannot be set unless the LVS_EX_SUBITEMIMAGES
;   extended style is set.  Requests to set a subitem icon when the
;   LVS_EX_SUBITEMIMAGES style has not been set are effectively ignored.
;
; * Subitem icons are not lost if the LVS_EX_SUBITEMIMAGES extended style is
;   removed from ListView control, they are just temporarily hidden.  If the
;   LVS_EX_SUBITEMIMAGES extended style is restored, the subitem icons are also
;   restored.  See the <LVM_GetItemIcon> documentation for additional
;   information.
;
;-------------------------------------------------------------------------------
LVM_SetItemIcon(hLV,p_Item,p_Column,p_Icon)
    {
    Static Dummy5609
          ,FirstCall:=True
          ,sizeofLVITEM

          ;-- Item flags
          ,LVIF_IMAGE:=0x2

          ;-- Messages
          ,LVM_SETITEMA:=0x1006                         ;-- LVM_FIRST + 6
          ,LVM_SETITEMW:=0x104C                         ;-- LVM_FIRST + 76

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM structure
    VarSetCapacity(LVITEM,sizeOfLVITEM,0)
    NumPut(LVIF_IMAGE,LVITEM,0,"UInt")                  ;-- mask
    NumPut(p_Item,    LVITEM,4,"Int")                   ;-- iItem
    NumPut(p_Column,  LVITEM,8,"Int")                   ;-- iSubItem
    NumPut(p_Icon,    LVITEM,(A_PtrSize=8) ? 36:28,"Int")
        ;-- iImage

    ;-- Set icon
    SendMessage
        ,% A_IsUnicode ? LVM_SETITEMW:LVM_SETITEMA
        ,0
        ,&LVITEM
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetItemIndent
;
; Description:
;
;   Sets the item indent level.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Indent - Indent level.  0 is no indention, 1 is one level of indention, 2
;       is two levels of indention, and so on.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
;-------------------------------------------------------------------------------
LVM_SetItemIndent(hLV,p_Item,p_Indent)
    {
    Static Dummy8371
          ,FirstCall:=True
          ,sizeofLVITEM

          ;-- Item flags
          ,LVIF_INDENT :=0x10

          ;-- Messages
          ,LVM_SETITEMA:=0x1006                         ;-- LVM_FIRST + 6
          ,LVM_SETITEMW:=0x104C                         ;-- LVM_FIRST + 76

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }


    ;-- Define/Populate LVITEM structure
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_INDENT,LVITEM,0,"UInt")                 ;-- mask
    NumPut(p_Item,     LVITEM,4,"Int")                  ;-- iItem
    NumPut(p_Indent,   LVITEM,(A_PtrSize=8) ? 48:36,"Int")
        ;-- iIndent

    ;-- Update item
    SendMessage
        ,% A_IsUnicode ? LVM_SETITEMW:LVM_SETITEMA
        ,0
        ,&LVITEM
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- Description: Sets the state of a specified ListView item.
;-- Requirement: Windows Vista+
LVM_SetItemIndexState()
    {
    Static LVM_SETITEMINDEXSTATE:=0x10D2                ;-- LVM_FIRST + 210
    }

;------------------------------
;
; Function: LVM_SetItemPosition
;
; Description:
;
;   Moves an item to a specified position in a ListView control (in Icon or
;   Small Icon view).
;
; Parameters:
;
;   p_Item - Zero-based item index
;
;   X, Y - X/Y position in view coordinates.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
; Remarks:
;
; * If the ListView control has the LVS_AUTOARRANGE style, the items in the
;   ListView control are arranged after the position of the item is set.
;
; * On Windows Vista, sending this message to a ListView control with the
;   LVS_AUTOARRANGE style does nothing, and the return value is FALSE.
;
;-------------------------------------------------------------------------------
LVM_SetItemPosition(hLV,p_Item,X,Y)
    {
    Static LVM_SETITEMPOSITION:=0x100F                  ;-- LVM_FIRST + 15
;;;;;    SendMessage LVM_SETITEMPOSITION,p_Item,(Y<<16)|X,,ahk_id %hLV%
    SendMessage LVM_SETITEMPOSITION,p_Item,(X&0xFFFF)|(Y&0xFFFF)<<16,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetItemPosition32
;
; Description:
;
;   Moves an item to a specified position in a ListView control (in Icon or
;   Small Icon view).  This function is the same as <LVM_SetItemPosition> except
;   that 32-bit coordinates are used.
;
;-------------------------------------------------------------------------------
LVM_SetItemPosition32(hLV,p_Item,X,Y)
    {
    Static LVM_SETITEMPOSITION32:=0x1031                ;-- LVM_FIRST + 49
    VarSetCapacity(POINT,8,0)
    NumPut(X,POINT,0,"Int")
    NumPut(Y,POINT,4,"Int")
    SendMessage LVM_SETITEMPOSITION32,p_Item,&POINT,,ahk_id %hLV%
    }


;-----------------------------
;
; Function: LVM_SetItemState
;
; Description:
;
;   Changes the state of an item in a ListView control.
;
; Parameters:
;
;   p_Item - Zero-based index of the item. If set to -1, the state change is
;       applied to all items.
;
;   p_State, p_StateMask - p_stateMask specifies which state bits to change and
;       p_State contains the new values for those bits.  The other state members
;       are ignored.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
;-------------------------------------------------------------------------------
LVM_SetItemState(hLV,p_Item,p_State,p_StateMask)
    {
    Static Dummy7168
          ,FirstCall:=True
          ,sizeofLVITEM

          ;-- State flags
          ,LVIF_STATE         :=0x8
          ,LVIS_FOCUSED       :=0x1
          ,LVIS_SELECTED      :=0x2
          ,LVIS_CUT           :=0x4
          ,LVIS_DROPHILITED   :=0x8
          ,LVIS_OVERLAYMASK   :=0xF00
          ,LVIS_UNCHECKED     :=0x1000
          ,LVIS_CHECKED       :=0x2000
          ,LVIS_STATEIMAGEMASK:=0xF000

          ;-- Message
          ,LVM_SETITEMSTATE   :=0x102B                  ;-- LVM_FIRST + 43

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM structure
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_STATE, LVITEM,0,"UInt")                 ;-- mask
    NumPut(p_Item,     LVITEM,4,"Int")                  ;-- iItem
    NumPut(p_State,    LVITEM,12,"UInt")                ;-- state
    NumPut(p_StateMask,LVITEM,16,"UInt")                ;-- stateMask

    ;-- Set state
    SendMessage LVM_SETITEMSTATE,p_Item,&LVITEM,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetItemText
;
; Description:
;
;   Changes the text of a ListView item or subitem.
;
; Parameters:
;
;   p_Item - Zero-based item index.
;
;   p_Column - Zero-based column index.
;
;   p_Text - Item text.  Set to null to remove the text from the item/column.
;
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
;-------------------------------------------------------------------------------
LVM_SetItemText(hLV,p_Item,p_Column,p_Text)
    {
    Static Dummy9252
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVITEM

          ;-- Item flags
          ,LVIF_TEXT:=0x1

          ;-- Messages
          ,LVM_SETITEMTEXTA:=0x102E                     ;-- LVM_FIRST +  46
          ,LVM_SETITEMTEXTW:=0x1074                     ;-- LVM_FIRST + 116

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;-- Define/Populate LVITEM structure
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_TEXT,LVITEM,0,"UInt")                   ;-- mask
    NumPut(p_Item,   LVITEM,4,"Int")                    ;-- iItem
    NumPut(p_Column, LVITEM,8,"Int")                    ;-- iSubItem
    NumPut(&p_Text,  LVITEM,(A_PtrSize=8) ? 24:20,PtrType)
        ;-- pszText

    ;-- Set item text
    SendMessage
        ,% A_IsUnicode ? LVM_SETITEMTEXTW:LVM_SETITEMTEXTA
        ,p_Item
        ,&LVITEM
        ,,ahk_id %hLV%

    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetOutlineColor
;
; Description:
;
;   Sets the color of the icon border.
;
; Parameters:
;
;   p_Color - Outline color. [Optional] If null (the default), the outline color
;       is set to the default (CLR_DEFAULT).
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Returns:
;
;   The previous border color (BGR format).  Possible values include 0xFF000000
;   (CLR_DEFAULT) and 0xFFFFFFFF (CLR_NONE) (rare).
;
; Requirement:
;
;   Windows XP+
;
; Remarks:
;
; * The icon border feature is only enabled if the LVS_EX_BORDERSELECT extended
;   window style is set.
;
; * The icon border is only visible if the ListView control is in the Icon view.
;
; * If needed, use <LVM_Redraw> or <LVM_RedrawItems> to force the ListView
;   control to show the changes to border color.
;
;-------------------------------------------------------------------------------
LVM_SetOutlineColor(hLV,p_Color="",p_Convert2BGR=True)
    {
    Static Dummy9596

          ;-- Color constants 
          ,CLR_DEFAULT:=0xFF000000
          ,CLR_NONE   :=0xFFFFFFFF

          ;-- Message
          ,LVM_SETOUTLINECOLOR:=0x10B1                  ;-- LVM_FIRST + 177

    ;-- Parameters
    l_Color:=p_Color  ;-- Default if all other conditions are not met
    if p_Color is Space
        l_Color:=CLR_DEFAULT
     else
        if (p_Color>0xFFFFFF)
            l_Color:=p_Color
         else
            if p_Convert2BGR
                l_Color:=((p_Color&0xFF)<<16)
                       +  (p_Color&0xFF00)
                       + ((p_Color>>16)&0xFF)

    ;-- Set outline color
    SendMessage LVM_SETOUTLINECOLOR,0,l_Color,,ahk_id %hLV%
    Return ErrorLevel
    }

;------------------------------
;
; Function: LVM_SetPOINTValues
;
; Description:
;
;   Creates (if it doesn't already exist) and sets the values to a POINT
;   structure.
;
; Type:
;
;   Internal function.  Subject to change.  Do not use.
;
; Parameters:
;
;   POINT - Output variable that contains the POINT structure.
;
;   X, Y - Coordinate values that are loaded to the POINT structure.
;
;-------------------------------------------------------------------------------
;-- #### Name is not firm
LVM_SetPOINTValues(byRef POINT,X,Y)
    {
    VarSetCapacity(POINT,8,0)
    NumPut(X,POINT,0,"Int")
    NumPut(Y,POINT,4,"Int")
    }


;------------------------------
;
; Function: LVM_SetRECTValues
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
;   Left..Bottom - RECT values that are loaded to the RECT structure.
;
;-------------------------------------------------------------------------------
;-- #### Name is not firm
LVM_SetRECTValues(byRef RECT,Left,Top,Right,Bottom)
    {
    VarSetCapacity(RECT,16,0)
    NumPut(Left,  RECT,0,"Int")
    NumPut(Top,   RECT,4,"Int")
    NumPut(Right, RECT,8,"Int")
    NumPut(Bottom,RECT,12,"Int")
    }


;------------------------------
;
; Function: LVM_SetRedraw
;
; Description:
;
;   Allows or prevents changes to the ListView object from being redrawn.  This
;   function can be used to increase performance and reduce flickering when
;   making multiple changes to a ListView object.  Simply call this function
;   with p_State=False, make the necessary changes (Ex: adding multiple items),
;   and then call this function again with p_State=True.
;
; Parameters:
;
;   p_State - The redraw state.  If TRUE (the default), the ListView object can
;       be redrawn after a change.  If FALSE, the ListView object cannot be
;       redrawn after a change.
;
;   p_Redraw - If TRUE (the default) and p_State=TRUE, a request to redraw the
;       ListView object is submitted.
;
; Remarks:
;
; * For AutoHotkey GUIs, the "GUIControl -Redraw,MyListView" and "GUIControl
;   +Redraw,MyListView" commands can be used to prevent and enable changes to
;   the ListView control from being redrawn.
;
; * There are a small number of messages (Ex: LVM_SETCOLUMN* messages) that
;   ignore the current redraw status of the ListView control.
;
;-------------------------------------------------------------------------------
LVM_SetRedraw(hLV,p_State=True,p_Redraw=True)
    {
    Static WM_SETREDRAW:=0xB
    SendMessage WM_SETREDRAW,p_State,0,,ahk_id %hLV%
    if p_State and p_Redraw
        WinSet Redraw,,ahk_id %hLV%
    }


;-----------------------------
;
; Function: LVM_SetSelectedColumn
;
; Description:
;
;   Sets the index of the selected column.
;
; Parameters:
;
;   p_Column - Zero-based column index.  Set to -1 to unselect any selected
;       column.
;
;   p_Redraw - If set to TRUE (the default), a request to redraw the ListView
;       object is made after a column is selected or unselected.
;
; Requirement:
;
;   Windows XP+
;
;-------------------------------------------------------------------------------
LVM_SetSelectedColumn(hLV,p_Column,p_Redraw=True)
    {
    Static LVM_SETSELECTEDCOLUMN:=0x108C                ;-- LVM_FIRST + 140
    SendMessage LVM_SETSELECTEDCOLUMN,p_Column,0,,ahk_id %hLV%
    if p_Redraw
        WinSet Redraw,,ahk_id %hLV%
    }


;------------------------------
;
; Function: LVM_SetSelectionMark
;
; Description:
;
;   Sets the selection mark in a ListView control.
;
; Parameters:
;
;   p_Item: Zero-based item index of the new selection mark.  If set to -1, the
;       selection mark is removed.
;
; Returns:
;
;   Returns the previous selection mark, or -1 if there is no previous selection
;   mark.
;
; Remarks (msdn):
;
;   The selection mark is the item index from which a multiple selection starts.
;   This message does not affect the selection state of the item.
;
;-------------------------------------------------------------------------------
LVM_SetSelectionMark(hLV,p_Item)
    {
    Static LVM_SETSELECTIONMARK:=0x1043                 ;-- LVM_FIRST + 67
    SendMessage LVM_SETSELECTIONMARK,0,p_Item,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;-----------------------------
;
; Function: LVM_SetStyle
;
; Description:
;
;   Adds, removes, or toggles a style for a ListView control.
;
; Parameters:
;
;   p_Style - Style to set.
;
;   p_Option - Use "+" (the default) to add, "-" to remove, and "^" to toggle.
;
; Returns:
;
;   TRUE if the request completed successfully, otherwise FALSE.
;
; Remarks:
;
; * Use <LVM_IsStyle> to determine if a style is currently set.
;
;-------------------------------------------------------------------------------
LVM_SetStyle(hLV,p_Style,p_Option="+")
    {
    LVS_ICON           :=0x0        ;-- Use <LVS_SetView> to change view
    LVS_REPORT         :=0x1        ;-- Use <LVS_SetView> to change view
    LVS_SMALLICON      :=0x2        ;-- Use <LVS_SetView> to change view
    LVS_LIST           :=0x3        ;-- Use <LVS_SetView> to change view

    LVS_ALIGNTOP       :=0x0
    LVS_SINGLESEL      :=0x4
    LVS_SHOWSELALWAYS  :=0x8
    LVS_SORTASCENDING  :=0x10
    LVS_SORTDESCENDING :=0x20
    LVS_SHAREIMAGELISTS:=0x40
    LVS_NOLABELWRAP    :=0x80
    LVS_AUTOARRANGE    :=0x100
    LVS_EDITLABELS     :=0x200
    LVS_OWNERDRAWFIXED :=0x400
    LVS_ALIGNLEFT      :=0x800
    LVS_OWNERDATA      :=0x1000
    LVS_NOSCROLL       :=0x2000
    LVS_NOCOLUMNHEADER :=0x4000
    LVS_NOSORTHEADER   :=0x8000

    LVS_ALIGNMASK      :=0xC00
    LVS_TYPESTYLEMASK  :=0xFC00

    ;-- Set style
    Control Style,%p_Option%%p_Style%,,ahk_id %hLV%
    Return ErrorLevel ? False:True
    }


;-----------------------------
;
; Function: LVM_SetTextBkColor
;
; Description:
;
;   Sets the background color of the text in a ListView control.
;
; Parameters:
;
;   p_Color - Text background color. [Optional] If null (the default), the text
;       background color, if any, is removed.
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_SetTextBkColor(hLV,p_Color="",p_Convert2BGR=True)
    {
    Static Dummy2102

          ;-- Color constants
          ,CLR_NONE:=0xFFFFFFFF

          ;-- Message
          ,LVM_SETTEXTBKCOLOR:=0x1026                   ;-- LVM_FIRST + 38

    l_Color:=p_Color  ;-- Default if all other conditions are not met
    if p_Color is Space
        l_Color:=CLR_NONE
     else
        if (p_Color>0xFFFFFF)
            l_Color:=p_Color
         else
            if p_Convert2BGR
                l_Color:=((p_Color&0xFF)<<16)
                       +  (p_Color&0xFF00)
                       + ((p_Color>>16)&0xFF)

    ;-- Set text background color
    SendMessage LVM_SETTEXTBKCOLOR,0,l_Color,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetTextColor
;
; Description:
;
;   Sets the text color of a ListView control.
;
; Parameters:
;
;   p_Color - Text color. [Optional] If null (the default), the text color is
;       is set to the default color.
;
;   p_Convert2BGR - If TRUE (the default), the color value in the p_Color
;       parameter is converted from RGB format to BGR format.  If FALSE, the
;       color value in the p_Color parameter is assumed to already be in BGR
;       format.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
LVM_SetTextColor(hLV,p_Color="",p_Convert2BGR=True)
    {
    Static Dummy6057

          ;-- Color constants
          ,CLR_DEFAULT     :=0xFF000000

          ;-- Message
          ,LVM_SETTEXTCOLOR:=0x1024                     ;-- LVM_FIRST + 36

    l_Color:=p_Color  ;-- Default if all other conditions are not met
    if p_Color is Space
        l_Color:=CLR_DEFAULT
     else
        if (p_Color>0xFFFFFF)
            l_Color:=p_Color
         else
            if p_Convert2BGR
                l_Color:=((p_Color&0xFF)<<16)
                       +  (p_Color&0xFF00)
                       + ((p_Color>>16)&0xFF)

    ;-- Set color
    SendMessage LVM_SETTEXTCOLOR,0,l_Color,,ahk_id %hLV%
    Return ErrorLevel
    }

;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-----------------------------
/*

 Function: LVM_SetTileInfo

 Description:

    Sets information for an existing tile of a ListView control.

 Parameters:

    p_Item - Zero-based item index.  Set to -1 to apply settings to all items.

    p_Column - Column index or comma-delimited list of column indexes to show as
        lines in the tile label. [Optional] Columns should be defined in the
        order they are to be displayed (top to bottom).  In addition, the
        following values can be used:

        (start code)
        Value(s)
        --------
                Description/Comment
                -------------------

        -1

                All columns in column index order, i.e., the original order the
                columns were arranged. [Default]

        -2

                All columns in the current order they are arranged.
        (end)

 Requirement: Windows XP+

 Remarks:

 *  Text from column index 0 is used as the title/caption for each tile and is
    displayed as the first line of the label.  This line cannot be excluded or
    hidden.  For the p_Column parameter, do not include column 0.  If column 0
    is included (accidentally or otherwise), it is automatically removed before
    the request is submitted.

*/
;-------------------------------------------------------------------------------
LVM_SetTileInfo(hLV,p_Item=-1,p_Column=-1)
    {
    Static Dummy9421
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVITEM

          ;-- Message
          ,LVM_SETTILEINFO:=0x10A4                      ;-- LVM_FIRST + 164

    ;-- First call
    if FirstCall
        {
        FirstCall:=False

        ;-- Workaround for AutoHotkey Basic
        PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"

        ;-- Determine size of LVITEM structure
        sizeofLVITEM:=LVM_GetSizeOfLVITEM()
        }

    ;[==============]
    ;[  Initialize  ]
    ;[==============]
    l_ItemCount  :=LVM_GetItemCount(hLV)
    l_MaxItem    :=l_ItemCount-1

    l_ColumnCount:=LVM_GetColumnCount(hLV)
    l_MaxColumn  :=l_ColumnCount-1

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;----------
    ;-- p_Item
    ;----------
    ;-- Clean it up
    p_Item:=LVM_CleanDL(p_Item)

    ;-- All items?
    if (p_Item=-1)
        p_Item:=LVM_GetAllItems(hLV)

    ;-- Bounce if empty (nothing specified or no items)
    if p_Item is Space
        Return False

    ;------------
    ;-- p_Column
    ;------------
    ;-- Clean it up
    p_Column:=LVM_CleanDL(p_Column)

    ;-- All columns (original order)
    if (p_Column=-1)
        {
        p_Column:=""
        Loop %l_ColumnCount%
            p_Column.=((A_Index>1) ? ",":"") . A_Index-1
        }

    ;-- All columns (current order)
    if (p_Column=-2)
        p_Column:=LVM_GetColumnOrder(hLV)

    ;-- Rebuild p_Column to drop column 0 (title/caption) if specified
    t_Column:=p_Column
    p_Column:=""
    Loop Parse,t_Column,`,
        if (A_LoopField<>0)
            p_Column.=(StrLen(p_Column) ? ",":"") . A_LoopField

    ;-- Bounce if empty (nothing specified or no columns)
    if p_Column is Space
        Return False

    ;[======================]
    ;[    Define/Populate   ]
    ;[  variables, arrays,  ]
    ;[    and structures    ]
    ;[======================]
    ;-- Count columns
    cColumns:=0
    Loop Parse,p_Column,`,
        cColumns++

    ;-- Define/Populate the column array
    VarSetCapacity(uColumns,cColumns*4,0)
    Loop Parse,p_Column,`,
        NumPut(A_LoopField,uColumns,(A_Index-1)*4,"Int")

    ;-- Define/Populate LVTILEINFO structure
    VarSetCapacity(LVTILEINFO,sizeofLVITEM,0)
    NumPut(sizeofLVITEM,LVTILEINFO,0,"UInt")            ;-- cbSize
    NumPut(cColumns,    LVTILEINFO,8,"UInt")            ;-- cColumns
    NumPut(&uColumns,   LVTILEINFO,(A_PtrSize=8) ? 16:12,PtrType)
        ;-- puColumns

    ;-- Set Tile Info
    Loop Parse,p_Item,`,
        {
        Numput(A_LoopField,LVTILEINFO,4,"UInt")         ;-- iItem
        SendMessage LVM_SETTILEINFO,0,&LVTILEINFO,,ahk_id %hLV%
        if not ErrorLevel  ;-- Not successful
            {
            outputdebug,
               (ltrim join`s
                Function: %A_ThisFunc% -
                Unable to set tile info for item %A_LoopField%. Request halted.
               )

            Break
            }
        }

    Return ErrorLevel
    }


;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-- ##### Under construction
;-----------------------------
/*

  Function: LVM_SetTileViewInfo

  Description:

    Sets information that a ListView control uses in tile view.

  Parameters:

    p_Lines - Maximum number of text lines in each item label, not counting the
        title/caption. [Optional]  Set to -2 to make no changes to this setting.
        Set to -1 (the default) to set the maximum number of text lines to the
        total number of columns, less 1.  See the *Remarks* section for more
        information.

    p_Width, p_Height - Width and Height (in pixels) of an individual tile.
        [Optional]  Set to -1 (the default) to make no changes to these
        settings.  Set either or both of these parameters to 0 (the OS default)
        to size the width and/or height of each tile automatically.  Set either
        or both parameters to a value greater than 0 to apply a fixed width
        and/or height to the tiles.

    p_Left, p_Top, p_Right, p_Bottom - Coordinates (measured in pixels) of the
        label margin. [Optional] Set to -1 (the default) to make no changes to
        the current settings.  Set any of these parameters to 0 to reset the
        associated setting to 0 (the OS default).

  Returns:

    TRUE if successful, or FALSE otherwise.

  Requirement:

    Windows XP+

  Calls To Other Functions:

  * <LVM_GetColumnCount>

  Remarks:

  * For the Tile view, the ListView control always allocates room for the
    title/caption line (text from column 0) in each item label.  The p_Lines
    parameter is used to define the maximum number of lines to display in
    addition to the title/caption line.  The default for this setting is 1
    which will allow for the display of 2 lines -- the title/caption and and one
    addtional line.  If needed, this setting can be set to 0 which would allow
    the display of title/caption line only.

*/
;-------------------------------------------------------------------------------
LVM_SetTileViewInfo(hLV,p_Lines=-1,p_Width=-1,p_Height=-1,p_Left=-1,p_Top=-1,p_Right=-1,p_Bottom=-1)
    {
    Static Dummy4581

          ;-- dwMask values
          ,LVTVIM_TILESIZE    :=0x1
          ,LVTVIM_COLUMNS     :=0x2
          ,LVTVIM_LABELMARGIN :=0x4

          ;-- dwFlags values
          ,LVTVIF_AUTOSIZE    :=0x0
          ,LVTVIF_FIXEDWIDTH  :=0x1
          ,LVTVIF_FIXEDHEIGHT :=0x2
          ,LVTVIF_FIXEDSIZE   :=0x3

          ;-- Message
          ,LVM_SETTILEVIEWINFO:=0x10A2                  ;-- LVM_FIRST + 162

    ;-- Initialize
    dwMask :=0
    dwFlags:=LVTVIF_AUTOSIZE  ;-- The default
        ;-- Note: dwFlags is only considered if dwMask=LVTVIM_TILESIZE

    ;-- Determine dwMask and dwFlags values
    if (p_Lines=-1)
        p_Lines:=LVM_GetColumnCount(hLV)-1

;;;;;    if (p_Lines>0)
    if (p_Lines>-1) ;-- ##### Temporary comment.  Any value greater than -1
        dwMask|=LVTVIM_COLUMNS

;;;;;    if (p_Width>0 or p_Height>0)
    if (p_Width>-1 or p_Height>-1)  ;-- ##### Temporary comment.  Any value greater than -1
        {
        dwMask|=LVTVIM_TILESIZE
        if (p_Width>0)
            dwFlags|=LVTVIF_FIXEDWIDTH

        if (p_Height>0)
            dwFlags|=LVTVIF_FIXEDHEIGHT

        ;-- ##### Temporary comment.
        ;   If both Witdth and Height are zero, dwFlag is set to/remains as
        ;   AutoSize
        }

    if (p_Left>-1 or p_Top>-1 or p_Right>-1 or p_Bottom>-1)
        dwMask|=LVTVIM_LABELMARGIN

    ;-- Bounce if there are no usable parameters
    if not dwMask
        {
        ;-- ##### Need an outputdebug statement here
        Return False
        }

    ;-- Define/Populate LVTILEVIEWINFO structure
    cbSize:=VarSetCapacity(LVTILEVIEWINFO,40,0)
    NumPut(cbSize, LVTILEVIEWINFO,0,"UInt")             ;-- cbSize
    NumPut(dwMask, LVTILEVIEWINFO,4,"UInt")             ;-- dwMask
    NumPut(dwFlags,LVTILEVIEWINFO,8,"UInt")             ;-- dwFlags

    if dwFlags & LVTVIF_FIXEDWIDTH
        Numput(p_Width,LVTILEVIEWINFO,12,"Int")         ;-- cx

    if dwFlags & LVTVIF_FIXEDHEIGHT
        Numput(p_Height,LVTILEVIEWINFO,16,"Int")        ;-- cy

    if dwMask & LVTVIM_COLUMNS
        Numput(p_Lines,LVTILEVIEWINFO,20,"UInt")        ;-- cLines

    if dwMask & LVTVIM_LABELMARGIN
        {
        if (p_Left>-1)
            NumPut(p_Left,  LVTILEVIEWINFO,24,"Int")    ;-- left

        if (p_Top>-1)
            NumPut(p_Top,   LVTILEVIEWINFO,28,"Int")    ;-- top

        if (p_Right>-1)
            NumPut(p_Right, LVTILEVIEWINFO,32,"Int")    ;-- right

        if (p_Bottom>-1)
            NumPut(p_Bottom,LVTILEVIEWINFO,36,"Int")    ;-- bottom
        }

    ;-- Set Tile View Info
    SendMessage LVM_SETTILEVIEWINFO,0,&LVTILEVIEWINFO,,ahk_id %hLV%
    Return ErrorLevel
    }


;-- Message is not supported
;;;;;LVM_SETTILEWIDTH()
;;;;;    {
;;;;;    }


;------------------------------
;
; Function: LVM_SetTooltips
;
; Description:
;
;   Sets the tooltip control that the ListView control will use to display
;   tooltips.
;
; Parameters:
;
;   hTT - Handle to the tooltip control to be set.
;
; Returns:
;
;   the handle to the previous tooltip control.
;
;-------------------------------------------------------------------------------
;-- ##### Many attempts have been made to write a test for the is message.  The
;   message responds correctly but the new tooltip is never shown.  Still
;   working on it but running out of ideas.  If I were to guess, there are
;   specific requirements (heretofore not found) about how to create a tooltip
;   control that can be used with a ListView control.
LVM_SetTooltips(hLV,hTT)
    {
    Static LVM_SETTOOLTIPS:=0x104A                      ;-- LVM_FIRST + 74
    SendMessage LVM_SETTOOLTIPS,hTT,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;------------------------------
;
; Function: LVM_SetUnicodeFormat
;
; Description:
;
;   Sets the Unicode character format flag for the control.  This message allows
;   the developer to change the character set used by the control at run time
;   rather than having to re-create the control.
;
; Parameters:
;
;  p_Format - Determines the character set that is used by the control.  If
;       set to TRUE (or any non-zero value), the control will use Unicode
;       characters.  If set to FALSE, the control will use ANSI characters.
;
; Returns:
;
;   Returns the previous Unicode format flag for the control.
;
;-------------------------------------------------------------------------------
LVM_SetUnicodeFormat(hLV,p_Format)
    {
    CCM_FIRST           :=0x2000
    CCM_SETUNICODEFORMAT:=CCM_FIRST+5
    LVM_SETUNICODEFORMAT:=CCM_SETUNICODEFORMAT
    SendMessage LVM_SETUNICODEFORMAT,p_Format,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;-----------------------------
;
; Function: LVM_SetView
;
; Description:
;
;   Sets the view of a ListView control.
;
; Parameters:
;
;   p_View - A ListView control view.
;
; Returns:
;
;   1 if successful, or -1 otherwise.  For example, -1 is returned if the
;   specified view is invalid.
;
;-------------------------------------------------------------------------------
LVM_SetView(hLV,p_View)
    {
    Static Dummy3894

          ;-- ListView views
          ,LV_VIEW_ICON     :=0x0
          ,LV_VIEW_DETAILS  :=0x1
          ,LV_VIEW_SMALLICON:=0x2
          ,LV_VIEW_LIST     :=0x3
          ,LV_VIEW_TILE     :=0x4

          ;-- Message
          ,LVM_SETVIEW      :=0x108E                    ;-- LVM_FIRST + 142

    ;-- If needed, try to convert p_View to a valid LVM_SETVIEW message value.
    ;-- Note: There is no default.  If invalid, the message should return -1.
    if p_View is not Integer
        {
        p_View=%p_View%  ;-- AutoTrim
        StringUpper p_View,p_View,T  ;-- Just in case StringCaseSense is On
        if (p_View="Icon")
            p_View:=LV_VIEW_ICON
         else
            if p_View in Detail,Details,Report
                p_View:=LV_VIEW_DETAILS
             else
                if InStr(p_View,"Small")  ;-- Small Icon (in any word arrangement)
                    p_View:=LV_VIEW_SMALLICON
                 else
                    if (p_View="List")
                        p_View:=LV_VIEW_LIST
                     else
                        if (p_View="Tile")
                            p_View:=LV_VIEW_TILE
        }

    ;-- Set view
    SendMessage LVM_SETVIEW,p_View,0,,ahk_id %hLV%
    Return ErrorLevel<<32>>32  ;-- Convert UInt to Int
    }


;------------------------------
;
; Function: LVM_Show
;
; Description:
;
;   Shows a ListView control if it was previously hidden.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * For AutoHotkey GUIs, use the
;   *<GUIControl at http://www.autohotkey.com/docs/commands/GuiControl.htm>*
;   command for improved efficiency.  Ex: GUIControl 79:Show,MyListView
;
;-------------------------------------------------------------------------------
LVM_Show(hLV)
    {
    Control Show,,,ahk_id %hLV%
    Return ErrorLevel ? False:True
    }


;------------------------------
;
; Function: LVM_ShowAllScrollBars
;
; Description:
;
;   Shows the horizontal and vertical scroll bars on a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_ShowScrollBar>
;
; Remarks:
;
;   See <LVM_ShowScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_ShowAllScrollBars(hLV)
    {
    Static SB_BOTH:=3
    Return LVM_ShowScrollBar(hLV,SB_BOTH,True)
    }


;------------------------------
;
; Function: LVM_ShowHScrollBar
;
; Description:
;
;   Shows the horizontal scroll bar on a ListView control.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_ShowScrollBar>
;
; Remarks:
;
;   See <LVM_ShowScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_ShowHScrollBar(hLV)
    {
    Static SB_HORZ:=0
    Return LVM_ShowScrollBar(hLV,SB_HORZ,True)
    }


;------------------------------
;
; Function: LVM_ShowScrollBar
;
; Description:
;
;   Shows or hides the specified scroll bar on a ListView control.
;
; Parameters:
;
;   wBar - Specifies the scroll bar(s) to be shown or hidden.  See the
;       function's static variables for a list of possible values.
;
;   p_Show - Determines whether the scroll bar is shown or hidden.  If set to
;       TRUE (the default), the scroll bar is shown; otherwise, it is hidden.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Remarks:
;
; * You should not call this function to hide a scroll bar while processing a
;   scroll bar message.
;
; * Under most circumstances, showing/hiding a scroll bar is only a temporary
;   effect.  Many changes to the ListView control (selecting, scrolling,
;   resizing, etc.) will re-show or re-hide a scroll bar.
;
; Observations:
;
; * Unlike <LVM_EnableScrollBar>, this function returns TRUE (successful) even
;   if the scroll bar(s) are already in the requested state (showing/hidden).
;   To determine if a scroll bar is showing, use <LVM_IsHScrollBarVisible> or
;   <LVM_IsVScrollBarVisible>.
;
;-------------------------------------------------------------------------------
LVM_ShowScrollBar(hLV,wBar,p_Show=True)
    {
    Static Dummy6622

          ;-- Scroll bar flags
          ,SB_HORZ:=0
            ;-- Shows or hides a window's standard horizontal scroll bars.

          ,SB_VERT:=1
            ;-- Shows or hides a window's standard vertical scroll bar.

          ,SB_CTL:=2
            ;-- Shows or hides a scroll bar control.  The hLV parameter must be
            ;   the handle to the scroll bar control.

          ,SB_BOTH:=3
            ;-- Shows or hides a window's standard horizontal and vertical
            ;   scroll bars.

    RC:=DllCall("ShowScrollBar"
        ,(A_PtrSize=8) ? "Ptr":"UInt",hLV               ;-- hWnd
        ,"UInt",wBar                                    ;-- wbar
        ,"UInt",p_Show)                                 ;-- bShow

    Return RC ? True:False
    }


;------------------------------
;
; Function: LVM_ShowVScrollBar
;
; Description:
;
;   Shows the vertical scroll bar.
;
; Returns:
;
;   TRUE if successful, otherwise FALSE.
;
; Calls To Other Functions:
;
; * <LVM_ShowScrollBar>
;
; Remarks:
;
;   See <LVM_ShowScrollBar> for more information.
;
;-------------------------------------------------------------------------------
LVM_ShowVScrollBar(hLV)
    {
    Static SB_VERT:=1
    Return LVM_ShowScrollBar(hLV,SB_VERT,True)
    }



;;;;;;-- Description: Uses an application-defined comparison function to sort the
;;;;;;   items of a ListView control.  The index of each item changes to reflect the
;;;;;;   new sequence.
;;;;;LVM_SORTITEMS()
;;;;;    {
;;;;;    Static LVM_SORTITEMS:=0x1030                        ;-- LVM_FIRST + 48
;;;;;    }

;;;;;;-- Description: Uses an application-defined comparison function to sort the
;;;;;;   items of a ListView control.  The index of each item changes to reflect the
;;;;;;   new sequence.
;;;;;LVM_SORTITEMSEX()
;;;;;    {
;;;;;    Static LVM_SORTITEMSEX:=0x1051                      ;-- LVM_FIRST + 81
;;;;;    }


;------------------------------
;
; Function: LVM_SubItemHitTest
;
; Description:
;
;   Determines which list-view item or subitem is at a given position.
;
; Parameters:
;
;   X, Y - The position to hit test, in client coordinates.
;
;   r_Flags - The variable that receives information about the results of a hit
;       test. [Optional] See the function's static variables for a list of
;       possible values.
;
;   r_Item - Variable that contains the index to the matching item, if any.
;       [Optional]
;
;   r_Column - Variable that contains the index to the matching subitem
;       (column), if any.  [Optional]
;
; Returns:
;
;   The index of the item at the specified position, if any, or -1 otherwise.
;
;-------------------------------------------------------------------------------
LVM_SubItemHitTest(hLV,X,Y,ByRef r_Flags="",ByRef r_Item="",ByRef r_Column="")
    {
    Static Dummy7859

          ;-- Hit test flags
          ,LVHT_NOWHERE            :=0x1
          ,LVHT_ONITEMICON         :=0x2
          ,LVHT_ONITEMLABEL        :=0x4
          ,LVHT_ABOVE              :=0x8
          ,LVHT_BELOW              :=0x10
          ,LVHT_ONITEMSTATEICON    :=0x8
          ,LVHT_TORIGHT            :=0x20
          ,LVHT_TOLEFT             :=0x40

          ,LVHT_EX_GROUP_STATEICON :=0x1000000          ;-- Windows Vista+
          ,LVHT_EX_GROUP_SUBSETLINK:=0x2000000          ;-- Windows Vista+
          ,LVHT_EX_ONCONTENTS      :=0x4000000          ;-- Windows Vista+
          ,LVHT_EX_FOOTER          :=0x8000000          ;-- Windows Vista+
          ,LVHT_EX_GROUP_HEADER    :=0x10000000         ;-- Windows Vista+
          ,LVHT_EX_GROUP_FOOTER    :=0x20000000         ;-- Windows Vista+
          ,LVHT_EX_GROUP_COLLAPSE  :=0x40000000         ;-- Windows Vista+
          ,LVHT_EX_GROUP_BACKGROUND:=0x80000000         ;-- Windows Vista+

          ;-- Message
          ,LVM_SUBITEMHITTEST      :=0x1039             ;-- LVM_FIRST + 57

    ;-- Additional constants
    LVHT_ONITEM  :=LVHT_ONITEMICON|LVHT_ONITEMLABEL|LVHT_ONITEMSTATEICON
    LVHT_EX_GROUP:=LVHT_EX_GROUP_BACKGROUND|LVHT_EX_GROUP_COLLAPSE|LVHT_EX_GROUP_FOOTER|LVHT_EX_GROUP_HEADER|LVHT_EX_GROUP_STATEICON|LVHT_EX_GROUP_SUBSETLINK

    ;-- Define/Populate LVHITTESTINFO structure
    VarSetCapacity(LVHITTESTINFO,24,0)
    NumPut(X,LVHITTESTINFO,0,"Int")                     ;-- x
    NumPut(Y,LVHITTESTINFO,4,"Int")                     ;-- y

    ;-- Subitem hit test
    SendMessage LVM_SUBITEMHITTEST,0,&LVHITTESTINFO,,ahk_id %hLV%

    ;-- Extract and return values
    r_Flags :=NumGet(LVHITTESTINFO,8,"UInt")            ;-- flags
    r_Item  :=NumGet(LVHITTESTINFO,12,"Int")            ;-- iItem
    r_Column:=NumGet(LVHITTESTINFO,16,"Int")            ;-- iSubItem
    Return r_Item
    }


;-----------------------------
;
; Function: LVM_Unicode2ANSI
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
LVM_Unicode2ANSI(lpWideCharStr,ByRef MultiByteStr)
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


;------------------------------
;
; Function: LVM_Update
;
; Description:
;
;   Updates a ListView item.  If the ListView control has the LVS_AUTOARRANGE
;   style, this message causes the ListView control to be arranged.
;
; Parameters:
;
;   p_Item - Index of the item to update.
;
; Returns:
;
;   TRUE if successful, or FALSE otherwise.
;
;-------------------------------------------------------------------------------
;-- ##### Not sure what "update a ListView item" means/does.  A test has been
;   created but it does nothing.  Not sure how to write a test for this.
LVM_Update(hLV,p_Item)
    {
    Static LVM_UPDATE:=0x102A                           ;-- LVM_FIRST + 42
    SendMessage LVM_UPDATE,p_Item,0,,ahk_id %hLV%
    Return ErrorLevel
    }


;**********************************
;*                                *
;*                                *
;*        Helper functions        *
;*                                *
;*                                *
;**********************************
;-----------------------------
;
; Function: LVM_GetActiveHandles
;
; Description:
;
;   Finds the handles for the active control and active window.
;
; Parameters:
;
;   hLV - Variable that contains the handle of the active ListView control.
;       [Optional] Value is zero if the active control is not an ListView
;       control.
;
;   hWindow - Variable that contains the handle of the active window. [Optional]
;
;   p_MsgBox - Display error message. [Optional] If TRUE, an error MsgBox is
;       displayed if the active control is not an ListView control.
;
; Returns:
;
;   Handle of the active ListView control or FALSE (0) if the active control is
;   not a ListView control.
;
;-------------------------------------------------------------------------------
LVM_GetActiveHandles(ByRef hLV="",ByRef hWindow="",p_MsgBox=False)
    {
    WinGet hWindow,ID,A
    ControlGetFocus l_Control,A
    if (SubStr(l_Control,1,13)="SysListView32")
        {
        ControlGet hLV,hWnd,,%l_Control%,A
        Return hLV
        }

    if p_MsgBox
        MsgBox
            ,0x40010    ;-- 0x0 (OK button) + 0x10 (Error icon) + 0x40000 (AOT)
            ,Error
            ,This request cannot be performed on this control.  %A_Space%

    Return False
    }


;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Initial plan was to use this to drag drag image.  No longer needed.
;-- Internal function.  Subject to change.  Do not use.
LVM_ILDraw(hIL,iIL,hDC,X,Y,fStyle=0x0)
    {
    outputdebug Function: %A_ThisFunc% hIL=%hIL%, iIL=%iIL%,hDC=%hDC%, X=%X%, Y=%Y%, fStyle=%fStyle%
    Static ILD_NORMAL      :=0x0
          ,ILD_TRANSPARENT :=0x1
          ,ILD_BLEND25     :=0x2                        ;-- aka ILD_FOCUS
          ,ILD_BLEND50     :=0x4                        ;-- aka ILD_BLEND or ILD_SELECTED
          ,ILD_MASK        :=0x10
          ,ILD_IMAGE       :=0x20
          ,ILD_ROP         :=0x40                       ;-- ??? Not used
          ,ILD_OVERLAYMASK :=0xF00

    ILD_FOCUS   :=ILD_BLEND25
    ILD_BLEND   :=ILD_BLEND50
    ILD_SELECTED:=ILD_BLEND50


    /*
    ImageList_Draw function
    Draws an image list item in the specified device context.

    Syntax
    BOOL ImageList_Draw(
      HIMAGELIST himl,
      int i,
      HDC hdcDst,
      int x,
      int y,
      UINT fStyle
    );


    Parameters
        himl
            Type: HIMAGELIST

            A handle to the image list.

        i
            Type: int

            The zero-based index of the image to draw.

        hdcDst
            Type: HDC

            A handle to the destination device context.
        x
            Type: int

            The x-coordinate at which to draw within the specified device
            context.

        y
            Type: int

            The y-coordinate at which to draw within the specified device context.

        fStyle
            Type: UINT

            The drawing style and, optionally, the overlay image.  For
            information about specifying an overlay image index, see the
            comments section at the end of this topic.  This parameter can be a
            combination of an overlay image index and one or more of the
            following values:

                Value
                -----
                    Meaning
                    -------

                ILD_BLEND

                ILD_BLEND25
                    Draws the image, blending 25 percent with the system
                    highlight color.  This value has no effect if the image list
                    does not contain a mask.

                ILD_BLEND50
                    Draws the image, blending 50 percent with the system
                    highlight color.  This value has no effect if the image list
                    does not contain a mask.

                ILD_FOCUS

                ILD_IMAGE
                    Set this flag if the overlay does not require a mask to be
                    drawn.  This flag causes ImageList_DrawEx to draw just the
                    image, ignoring the mask.

                ILD_MASK
                    Draws the mask.

                ILD_NORMAL
                    Draws the image using the background color for the image
                    list.  If the background color is the CLR_NONE value, the
                    image is drawn transparently using the mask.

                ILD_SELECTED

                ILD_TRANSPARENT
                    Draws the image transparently using the mask, regardless of
                    the background color.  This value has no effect if the image
                    list does not contain a mask.

    Return value
        Type: BOOL

        Returns nonzero if successful, or zero otherwise.
    */

    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    RC:=DllCall("ImageList_Draw"
        ,PtrType,hIL                                    ;-- himl
        ,"Int",iIL                                      ;-- i
        ,PtrType,hDC                                    ;-- hdcDst
        ,"Int",X                                        ;-- x
        ,"Int",Y                                        ;-- y
        ,"UInt",fStyle)                                 ;-- fStyle

    outputdebug RC from ImageList_Draw=%RC%
    Return RC ? True:False
    }



;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Initial plan was to use this to draw drag image.  No longer needed.  A
;   more sophisticated version of this function may be useful in the future.
LVM_DrawDragImage(hLV,hIL,X,Y)
    {
;;;;;    ;-- ##### Pull this call out?  Does it make more sense to call this outside
;;;;;    ;   the function and send the X/Y parameters.
;;;;;    ;-- ##### If this call remains, there is no need for the X and Y
;;;;;    ;   parameters.
;;;;;    ;-- Mouse position.  Bounce if not over the ListView control
;;;;;    MouseGetPos MousePosX,MousePosY,,hMouseControl,2
;;;;;    if (hMouseControl<>hLV)
;;;;;        return

    /*
    GetWindowDC function
    The GetWindowDC function retrieves the device context (DC) for the entire
    window, including title bar, menus, and scroll bars.  A window device
    context permits painting anywhere in a window, because the origin of the
    device context is the upper-left corner of the window instead of the client
    area.

    GetWindowDC assigns default attributes to the window device context each
    time it retrieves the device context.  Previous attributes are lost.

    Syntax
    HDC GetWindowDC(
      __in  HWND hWnd
    );


    Parameters
        hWnd [in]
            A handle to the window with a device context that is to be
            retrieved.  If this value is NULL, GetWindowDC retrieves the device
            context for the entire screen.

            If this parameter is NULL, GetWindowDC retrieves the device context
            for the primary display monitor.  To get the device context for
            other display monitors, use the EnumDisplayMonitors and CreateDC
            functions.
    */

    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    hDC:=DllCall("GetWindowDC",PtrType,hLV,PtrType)
    outputdebug hDC=%hDC%


    ;-- Draw
    LVM_InvalidateRECT(hLV)
;;;;;    LVM_Redraw(hLV)
    Sleep 0
    LVM_ILDraw(hIL,0,hDC,X,Y)



    /*
    ReleaseDC function
    The ReleaseDC function releases a device context (DC), freeing it for use by
    other applications.  The effect of the ReleaseDC function depends on the
    type of DC.  It frees only common and window DCs.  It has no effect on class
    or private DCs.

    Syntax

    int ReleaseDC(
      __in  HWND hWnd,
      __in  HDC hDC
    );

    Parameters
        hWnd [in]
            A handle to the window whose DC is to be released.

        hDC [in]
            A handle to the DC to be released.

    Return value
        The return value indicates whether the DC was released.  If the DC was
        released, the return value is 1.

        If the DC was not released, the return value is zero.

    Remarks
        The application must call the ReleaseDC function for each call to the
        GetWindowDC function and for each call to the GetDC function that
        retrieves a common DC.

        An application cannot use the ReleaseDC function to release a DC that
        was created by calling the CreateDC function; instead, it must use the
        DeleteDC function.  ReleaseDC must be called from the same thread that
        called GetDC.
    */
    ;-- ##### Not 64-bit tested
    ;-- ##### Return value not checked (for now)
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    RC:=DllCall("ReleaseDC"
        ,PtrType,hLV                                    ;-- hWnd
        ,PtrType,hDC)                                   ;-- hDC

    outputdebug RC for ReleaseDC=%RC%
    }





/*
InvalidateRECT function
The InvalidateRect function adds a rectangle to the specified window's update
region.  The update region represents the portion of the window's client area
that must be redrawn

Syntax
BOOL InvalidateRect(
  __in  HWND hWnd,
  __in  const RECT *lpRect,
  __in  BOOL bErase
);

Parameters:

    hWnd [in]
        A handle to the window whose update region has changed.  If this
        parameter is NULL, the system invalidates and redraws all windows, not
        just the windows for this application, and sends the WM_ERASEBKGND and
        WM_NCPAINT messages before the function returns.  Setting this parameter
        to NULL is not recommended.

    lpRect [in]
        A pointer to a RECT structure that contains the client coordinates of
        the rectangle to be added to the update region.  If this parameter is
        NULL, the entire client area is added to the update region.

    bErase [in]
        Specifies whether the background within the update region is to be
        erased when the update region is processed.  If this parameter is TRUE,
        the background is erased when the BeginPaint function is called.  If
        this parameter is FALSE, the background remains unchanged.
*/


;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Under construction/Experimental
;-- ##### Written for a function that is set to be retired.  No need for this function.
;-- ##### However, there might be a future need for this.
LVM_InvalidateRECT(hLV,lpRect=0,bErase=True)
    {
;;;;;       ;-- Define/Populate RECT structure
;;;;;       VarSetCapacity(RECT,16,0)  ;-- #### All values set to 0

    ;-- ##### Return value not checked (for now)
    PtrType:=(A_PtrSize=8) ? "Ptr":"UInt"
    RC:=DLLCall("InvalidateRect"
        ,PtrType,hLV                                    ;-- hWnd
        ,"Int",lpRect
            ;-- lpRect.  When set to null (0), the entire client area is added
            ;   to the update region.
        ,"Int",bErase)                                  ;-- bErase

    outputdebug RC for InvalidateRect=%RC%
    }
