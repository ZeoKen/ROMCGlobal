-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/HitPollyRewardCell.txt

HitPollyRewardCell = class("HitPollyRewardCell", ItemCell)

function HitPollyRewardCell:Init()
    self.finishFlag = self:FindGO("Finish")
    local itemCell = self:FindGO("Common_ItemCell")
    if not itemCell then
        local go = self:LoadPreferb("cell/ItemCell", self.gameObject)
        go.name = "Common_ItemCell"
    end
    HitPollyRewardCell.super.Init(self)
end

function HitPollyRewardCell:SetData(data)
    self.data = data
    if not data or not data.itemdata then
        self.gameObject:SetActive(false)
    else
        HitPollyRewardCell.super.SetData(self, data.itemdata)
        local bg = self:GetBgSprite()
        if bg then
            self:Hide(bg)
        end
        self:SetGOActive(self.empty, false)
        self.gameObject:SetActive(true)
        self:SetFinishFlag(true)
        if data.forcehideFinish then
            self:SetFinishFlag(false)
        end
    end
end

function HitPollyRewardCell:SetFinishFlag(var)
    self.finishFlag:SetActive(var)
end
