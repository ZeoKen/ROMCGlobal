-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ReturnInviteFellowCell.txt

local BaseCell = autoImport("BaseCell")
ReturnInviteFellowCell = class("ReturnInviteFellowCell", BaseCell)

function ReturnInviteFellowCell:Init()
    ReturnInviteFellowCell.super.Init(self)
    self:FindObjs()
end

function ReturnInviteFellowCell:FindObjs()
    self.bindLabel = self:FindGO("BindLabel"):GetComponent(UILabel)
    self.unbindLabel = self:FindGO("UnbindLabel")
    self.nameLabel = self:FindGO("NameLabel"):GetComponent(UILabel)
    self.bg = self:FindGO("Bg"):GetComponent(UISprite)
    self.stages = {}
    for i = 1, 4 do
        local root = self:FindGO("Stage" .. i)
        local stage = {}
        stage.root = root
        stage.check = self:FindGO("Check", root)
        stage.claimMark = self:FindGO("ClaimMark", root):GetComponent(UILabel)
        stage.icon = self:FindGO("Icon_Sprite", root):GetComponent(UISprite)
        stage.num = self:FindGO("NumLabel", root):GetComponent(UILabel)
        stage.effectContainer = self:FindGO("EffectContainer", root)
        self.stages[i] = stage
        self:AddClickEvent(root,
            function()
                self:OnClickStage(stage)
            end)
    end
end

function ReturnInviteFellowCell:SetData(data)
    self.data = data
    local index = self.indexInList or 1
    self.bg.alpha = index % 2 == 0 and 0.5 or 0
    if data then
        local proxy = ReturnActivityProxy.Instance
        local tiers = proxy:GetCompanionRewardTiers()
        local invited = data.invited == true
        self.bindLabel.gameObject:SetActive(invited)
        if invited then
            self.bindLabel.text = ZhString.ReturnInvite_Fellow_Invited
        end
        self.unbindLabel:SetActive(not invited)
        local nameLabel = self.nameLabel
        local text
        if invited then
            text = data.name or ""
        else
            text = ZhString.ReturnInvite_Fellow_EmptyName
        end
        nameLabel.text = text
        local total = data.total_gained or 0
        local claimed = data.claimed_tier or 0
        for i = 1, 4 do
            local stage = self.stages[i]
            local need = tiers[i]
            if need then
                stage.root:SetActive(true)
                self:SetStageReward(stage, need)
                local isClaimed = invited and need <= claimed
                local canClaim
                if invited then
                    if need <= total then
                        canClaim = not isClaimed
                    else
                        canClaim = false
                    end
                else
                    canClaim = invited
                end
                stage.claimable = canClaim
                stage.check:SetActive(isClaimed)
                stage.claimMark.gameObject:SetActive(canClaim)
                if canClaim then
                    stage.claimMark.text = ZhString.ReturnInvite_Fellow_Claimable
                end
                self:SetStageClaimEffect(stage, canClaim)
            else
                stage.claimable = false
                stage.root:SetActive(false)
                self:SetStageClaimEffect(stage, false)
            end
        end
        return
    end
    for i = 1, #self.stages do
        self:SetStageClaimEffect(self.stages[i], false)
    end
end

function ReturnInviteFellowCell:SetStageReward(stage, tier)
    local proxy = ReturnActivityProxy.Instance
    IconManager:SetItemIconById(proxy:GetInviteCoinItemID(true), stage.icon)
    stage.num.text = tostring(proxy:GetCompanionRewardNum(tier))
end

function ReturnInviteFellowCell:SetStageClaimEffect(stage, show)
    if show then
        if not stage.effect then
            stage.effect = self:PlayUIEffect(EffectMap.UI.ReturnInvite_TierClaimable,
                stage.effectContainer)
        end
    elseif stage.effect then
        stage.effect:Destroy()
        stage.effect = nil
    end
end

function ReturnInviteFellowCell:OnClickStage(stage)
    if stage and stage.claimable then
        self:PassEvent(ReturnInviteEvent.ClickFellowAward, self)
    end
end
