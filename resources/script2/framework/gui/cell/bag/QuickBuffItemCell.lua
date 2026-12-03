-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/QuickBuffItemCell.txt

autoImport("BagItemCell")
QuickBuffItemCell = class("QuickBuffItemCell", BagItemCell)

function QuickBuffItemCell:Init()
    QuickBuffItemCell.super.Init(self)
    local longPress = self.gameObject:GetComponent(UILongPress)
        or self.gameObject:AddComponent(UILongPress)
    longPress.pressTime = 0.3

    function longPress.pressEvent(obj, isPressing)
        if isPressing then
            self:PassEvent(MouseEvent.LongPress, self)
        end
    end
end
