-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/MainSubviews/BeingHeadCell.txt

autoImport("PlayerFaceCell")
BeingHeadCell = class("BeingHeadCell", PlayerFaceCell)

function BeingHeadCell:Init()
    BeingHeadCell.super.Init(self)
    self.headData = HeadImageData.new()
    self.bgSp = self.gameObject:GetComponent(UIWidget)
    self:SetData(nil)
end

function BeingHeadCell:RefreshSelf(data)
    local data2 = data or self.data
    if data2 then
        self.gameObject:SetActive(true)
        self.headData:TransByBeingInfoData(data2)
        BeingHeadCell.super.RefreshSelf(self, self.headData)
        self.level.text = self.headData.level
        self:SetIconActive(data2:IsAliveAndNotBeEaten())
        self:UpdateBeingHp()
    else
        self.gameObject:SetActive(false)
    end
end

function BeingHeadCell:UpdateBeingHp()
    if self.data == nil then
        return
    end
    local hpPct = 1
    if self.data:IsAliveAndNotBeEaten() then
        local nbeing = NScenePetProxy.Instance:Find(self.data.guid)
        if nbeing then
            local props = nbeing.data.props
            if props then
                local hp = ((props:GetPropByName("Hp"))):GetValue()
                local maxhp = ((props:GetPropByName("MaxHp"))):GetValue()
                hpPct = hp / maxhp
            end
        end
    else
        hpPct = 0
    end
    self:UpdateHp(hpPct)
    if hpPct <= 0 then
        self:SetIconActive(false, false)
    else
        self:SetIconActive(true, true)
    end
end
