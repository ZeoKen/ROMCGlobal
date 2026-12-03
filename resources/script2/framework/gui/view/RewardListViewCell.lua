-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/RewardListViewCell.txt

RewardListViewCell = class("RewardListViewCell", BaseCell)

function RewardListViewCell:Init()
    self:GetGameObjects()
end

function RewardListViewCell:GetGameObjects()
    self.icon = self:FindGO("Icon", self.gameObject):GetComponent(UISprite)
    self.itemName = self:FindGO("ItemName", self.gameObject):GetComponent(UILabel)
    self.count = self:FindGO("Count", self.gameObject):GetComponent(UILabel)
end

function RewardListViewCell:SetData(data)
    local itemStaticData = Table_Item[data.itemid]
    if not self.icon then
        self.itemName.text = itemStaticData.NameZh
        self.count.text = "x " .. data.count
        return
    end
    do
        local setSuc = false
        local scaleVec3 = LuaVector3.One()
        if dType == 1200 then
            setSuc = IconManager:SetFaceIcon(itemStaticData.Icon, self.icon)
                or IconManager:SetFaceIcon("boli", self.icon)
            LuaVector3.Mul(scaleVec3, 0.53)
        else
            setSuc = IconManager:SetItemIcon(itemStaticData.Icon, self.icon)
                or IconManager:SetItemIcon("item_45001", self.icon)
            LuaVector3.Mul(scaleVec3, 0.75)
        end
        if setSuc then
            self.icon.gameObject:SetActive(true)
            self.icon:MakePixelPerfect()
            self.icon.transform.localScale = scaleVec3
        else
            self.icon.gameObject:SetActive(false)
        end
        self.itemName.text = itemStaticData.NameZh
        self.count.text = "x " .. data.count
    end
end
