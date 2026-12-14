;-----------------------------
;
; Function: LVM_MoveItem
;
; Description:
;
;   Move one or more items to a specified position or direction in a ListView
;   control.
;
; Parameters:
;
;   p_Item - Item index or comma delimited list of item indexes to be moved.  In
;       addition, the following values can be used:
;
;       (start code)
;       Value(s)
;       --------
;               Description/Comment
;               -------------------
;
;       Check
;       Checked
;
;               Move all checked (checkbox marked as checked) items.  This
;               value should only be used on ListView controls that have the
;               LVS_EX_CHECKBOXES style.
;
;       Select
;       Selected
;
;               Move all selected items.
;
/*
    p_Command - Direction or location to move the item(s) in p_Item.  The
        following values can be used:
 
        (start code)
        Value(s)
        --------
                Description/Comment
                -------------------
 
        After
                Move item(s) after the item specified in p_Target.

        Before

                Move item(s) before the item specified in p_Target.

        B
        Bottom
 
                Move item(s) to the bottom of the ListView control.
 
        D
        Down
 
                Move item(s) down one index item level.  See the *Remarks*
                section for more information.
 
        T
        Top

                Move item(s) to the top of the the ListView control.

        U
        Up

                Move item(s) up one index item level.  See the *Remarks* section
                for more information.

    p_Target - Target item location. [Optional]  This parameter is only used
        if p_Command is "Before" or "After"

*/
; Returns:
;
;   For all commands, TRUE is returned if the request to resequence items is
;   submited and FALSE is returned if the request was not submitted because
;   the list of items to move is empty (p_Item is empty or there are no
;   selected items).  For the "Up" and "Down" commands, FALSE is also returned
;   if p_Item contains a boundary item -- the first item if p_Command
;   is "Up" or the last item if p_Command is "Down".
;
; Calls To Other Functions:
;
; * <LVM_CleanDL>
; * <LVM_GetCheckedItems>
; * <LVM_GetItemCount>
; * <LVM_GetNext>
; * <LVM_GetSelectedItems>
; * <LVM_Int32Sort> (via callback)
;
; Remarks:
;
; * The function accomplishes this task by resequencing the order in which the
;   items are displayed in the ListView control.  This technique works even if
;   the NoSort, NoSortHdr (LVS_NOSORTHEADER), Sort (LVS_SORTASCENDING), or
;   SortDesc (LVS_SORTDESCENDING) options/styles are set.  As with any
;   sequencing technique, the ID attached to the item remains static.
;
; * Items specified in the p_Item parameter don't have to be in order or
;   contiguous.  Duplicate items, if any, are ignored.
;
; * For the "Up" and "Down" commands, the specified items are moved together, as
;   a group.  For example, if items 3, 4, and 7 are specified, they will be
;   resequenced as items 2, 3, and 6 if p_Command is "Up" or 4, 5, and 8 if
;   p_Command is "Down".  Items affected by the move request are resequenced so
;   that they correctly precede or follow the specified items.
;
; * For the "Before", "After", "Top", and "Bottom" commands, items are moved in
;   the order they are defined in p_Item.  For example, if items 7, 8, and 2
;   (in this order) are specified with the "Top" command, item 7 is resequenced
;   as the first item, item 8 as the second, and item 2 and the third.
;   Everything else is moved down to accommodate for the new sequences.
;
;------------------------------------------------------------------------------
LVM_MoveItem(hLV,p_Item,p_Command,p_Target="")
    {
    Static Dummy80572
          ,FirstCall:=True
          ,PtrType
          ,sizeofLVITEM

          ;-- Mask flags
          ,LVIF_PARAM:=0x4

          ;-- Messages
          ,LVM_SETITEMA :=0x1006                        ;-- LVM_FIRST + 6
          ,LVM_SETITEMW :=0x104C                        ;-- LVM_FIRST + 76
          ,LVM_SORTITEMS:=0x1030                        ;-- LVM_FIRST + 48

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
    l_ItemCount:=LVM_GetItemCount(hLV)

    ;-- Create and initialize LVITEM structure
    VarSetCapacity(LVITEM,sizeofLVITEM,0)
    NumPut(LVIF_PARAM,LVITEM,0,"UInt")                  ;-- mask

    ;[==============]
    ;[  Parameters  ]
    ;[==============]
    ;----------
    ;-- p_Item
    ;----------
    ;-- Clean it up
    p_Item:=LVM_CleanDL(p_Item)

    ;-- Checked items
    if (SubStr(p_Item,1,3)="Che")
        p_Item:=LVM_GetCheckedItems(hLV)
     else
        ;-- Selected items
        if (SubStr(p_Item,1,3)="Sel")
            p_Item:=LVM_GetSelectedItems(hLV)

    ;-- Bounce if empty (nothing specified, checked, or selected)
    if p_Item is Space
        Return False

    ;-------------
    ;-- p_Command
    ;-------------
    p_Command=%p_Command%  ;-- AutoTrim
    StringUpper p_Command,p_Command,T
        ;-- Just in case StringCaseSense is On

    if p_Command not in After,Before,B,Bottom,D,Down,T,Top,U,Up,
        Return False

    ;-- For the "Up" and "Down" commands, bounce if the item list includes the
    ;   boundary (first or last) item
    if p_Command in U,Up
        {
        l_FirstItem:=0
        if l_FirstItem in %p_Item%
            Return False
        }
     else
        if p_Command in D,Down
            {
            l_LastItem:=l_ItemCount-1
            if l_LastItem in %p_Item%
                Return False
            }

    ;------------
    ;-- p_Target
    ;------------
    if p_Command in After,Before
        {
        ;-- Ensure that p_Target is a actual item in the ListView control.
        ;   Adjust if necessary.
        p_Target=%p_Target%
        if p_Target is not Integer
            Return False
         else
            if (p_Target<0)
                p_Target:=0
             else
                if (p_Target>l_ItemCount-1)
                    p_Target:=l_ItemCount-1
        }

    ;-- Count the number of items
    l_ItemListCount:=0
    Loop Parse,p_Item,`,
        l_ItemListCount++

    ;[=====================]
    ;[  Set sort sequence  ]
    ;[=====================]
    ;-- Initialize
    l_Pivot:=False  ;-- Used by the "Up" and "Down" command
    if p_Command in U,Up
        l_ThisItem:=l_ItemCount
     else
        l_ThisItem:=-1

    ;-- Update lParam on all items
    ;   Note: If p_Command is "Up", the ListView is processed from bottom to
    ;   top, otherwise the list is processed from top to bottom.
    Loop %l_ItemCount%
        {
        if p_Command in U,Up
            l_ThisItem--
         else
            l_ThisItem++

        ;-- Is this one of the items to be moved?
        if l_ThisItem in %p_Item%
            {
            if p_Command in Up,Down  ;-- Up or Down
                {
                ;-- If not already set, define pivot
                if not l_Pivot
                    {
                    l_Pivot    :=True
                    l_PivotItem:=l_ThisItem
                    }

                ;-- Set lParam (sort sequence) for the current item
                if p_Command in U,Up
                    lParam:=l_ThisItem-1
                 else
                    lParam:=l_ThisItem+1
                }
             else  ;-- everything else
                {
                Loop Parse,p_Item,`,
                    if (A_LoopField=l_ThisItem)
                        {
                        if p_Command in T,Top
                            lParam:=A_Index-1
                         else
                            if p_Command in B,Bottom
                                lParam:=(l_ItemCount-1)+A_Index
                             else
                                if (p_Command="Before")
                                    lParam:=p_Target+A_Index-1
                                 else
                                    if (p_Command="After")
                                        lParam:=p_Target+A_Index

                        Break
                        }
                }
            }
         else  ;-- item not specified in p_Item
            {
            ;-- Set lParam (sort sequence) for the current item
            if p_Command in D,Down,U,Up     ;-- Up or Down
                {
                if l_Pivot
                    {
                    lParam :=l_PivotItem
                    l_Pivot:=False
                    }
                 else
                    lParam :=l_ThisItem
                }
             else
                if p_Command in T,Top
                    lParam:=l_ThisItem+l_ItemListCount
                 else
                    if p_Command in B,Bottom
                        lParam:=l_ThisItem
                     else
                        if (p_Command="Before")
                            {
                            if (l_ThisItem<p_Target)
                                lParam:=l_ThisItem
                             else
                                lParam:=l_ThisItem+l_ItemListCount
                            }
                         else
                            if (p_Command="After")
                                {
                                if (l_ThisItem<=p_Target)
                                    lParam:=l_ThisItem
                                 else
                                    lParam:=l_ThisItem+l_ItemListCount
                                }
            }

        ;-- Set (update) current item
        NumPut(l_ThisItem,LVITEM,4,"Int")               ;-- iItem
        NumPut(lParam,    LVItem,(A_PtrSize=8) ? 40:32,A_PtrSize ? "Ptr":"Int")
            ;-- lParam
        SendMessage
            ,% A_IsUnicode ? LVM_SETITEMW:LVM_SETITEMA
            ,0
            ,&LVITEM
            ,,ahk_id %hLV%
        }

    ;[==============]
    ;[  Resequence  ]
    ;[==============]
    ;-- Move the items by sorting
    pCallback:=RegisterCallback("LVM_Int32Sort","Fast")
    SendMessage
        ,LVM_SORTITEMS
        ,True                                           ;-- True=Sort ascending
        ,pCallback
        ,,ahk_id %hLV%

    ;-- Free memory allocated by RegisterCallback
    DllCall("GlobalFree",PtrType,pCallback)

    ;-- Return to sender
    Return True
    }
