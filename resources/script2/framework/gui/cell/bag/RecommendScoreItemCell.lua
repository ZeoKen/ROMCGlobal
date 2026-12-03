-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/RecommendScoreItemCell.txt

local BaseCell = autoImport("BaseCell")
RecommendScoreItemCell = class("RecommendScoreItemCell", BaseCell)

function RecommendScoreItemCell:Init()
    self:FindObjs()
end

function RecommendScoreItemCell:FindObjs()
    self.iconGo = self:FindGO("icon")
    self.iconSprite = self.iconGo:GetComponent(UISprite)
    self.numberGo = self:FindGO("nmberBg")
    self.number = self:FindComponent("number", UILabel)
end

function RecommendScoreItemCell:SetData(_data)
    self.data = _data
    if self.data then
        self.number.text = self.data.num or self.data.count
        local itemData = Table_Item[self.data.id]
        if not itemData or not itemData.Icon then
            redlog("Table_Item have no id or no Icon ,this id = ", self.data.id)
        else
            IconManager:SetItemIcon(itemData.Icon, self.iconSprite)
        end
    else
        self.numberGo:SetActive(false)
        self.iconGo:SetActive(false)
    end
end

function RecommendScoreItemCell:Destroy()
    GameObject.Destroy(self.gameObject)
end

return RecommendScoreItemCell
