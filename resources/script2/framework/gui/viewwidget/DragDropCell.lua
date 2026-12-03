-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/ViewWidget/DragDropCell.txt

DragDropCell = class("DragDropCell")

function DragDropCell:ctor(dragItemComponent, longPressTime)
    self.dragDropComponent = dragItemComponent
    if not longPressTime then
        longPressTime = 0.3
    end
    if not longPressTime or not (0 < longPressTime) then
        self.dragDropComponent.OnCursor = DragCursorPanel.Instance.JustShowIcon
        self:SetDragEnable(false)
        return
    end
    self.longPress = self.dragDropComponent.gameObject:GetComponent(UILongPress)
    if self.longPress == nil then
        self.longPress = self.dragDropComponent.gameObject:AddComponent(UILongPress)
    end
    if self.longPress then
        self.longPress.checkHoverSelf = false
        self.longPress.pressTime = longPressTime

        function self.longPress.pressEvent(obj, state)
            if state and self.dragScrollView then
                return
            end
            self.dragDropComponent.DragEnable = state and self.DragEnable
            if not state or not self.DragEnable then
                self.dragDropComponent:ManualEndDrag()
                if self.DragEnable and self.onManualEndDrag then
                    self.onManualEndDrag()
                end
            else
                self.dragDropComponent:ManualStartDrag()
                if self.DragEnable and self.onManualStartDrag then
                    self.onManualStartDrag()
                end
            end
        end
    end
    self.dragDropComponent.OnCursor = DragCursorPanel.Instance.JustShowIcon
    self:SetDragEnable(false)
end

function DragDropCell:SetDragEnable(value)
    self.DragEnable = value
    if self.dragDropComponent and not value then
        self.dragDropComponent.DragEnable = false
    end
end

function DragDropCell:GetDragEnable()
    return self.DragEnable
end

function DragDropCell:SetScrollView(isDrag)
    self.dragScrollView = isDrag
end

function DragDropCell:OnDestroy()
    if self.longPress then
        self.longPress.pressEvent = nil
    end
end
