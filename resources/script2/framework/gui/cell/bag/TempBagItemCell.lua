-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/TempBagItemCell.txt

autoImport("BagItemCell")
TempBagItemCell = class("TempBagItemCell", BagItemCell)

function TempBagItemCell:Init()
    TempBagItemCell.super.Init(self)
    self.delWarning = self:FindGO("DelWarning")
end

function TempBagItemCell:SetData(data)
    TempBagItemCell.super.SetData(self, data)
    self:RefreshDelWarning()
end

function TempBagItemCell:RefreshDelWarning()
    if not self.delWarning then
        return
    end
    local data = self.data
    if not data or not data:GetDelWarningState() then
        self.delWarning:SetActive(false)
    else
        self.delWarning:SetActive(true)
    end
    self:ActiveNewTag(false)
end
