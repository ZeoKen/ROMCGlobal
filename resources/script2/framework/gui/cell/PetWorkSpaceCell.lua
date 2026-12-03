-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetWorkSpaceCell.txt

local BaseCell = autoImport("BaseCell")
autoImport("PetWorkSpaceEmoji")
PetWorkSpaceCell = class("PetWorkSpaceCell", BaseCell)
local path = ResourcePathHelper.UICell("PetWorkSpaceEmoji")

function PetWorkSpaceCell:Init()
    self:FindObjs()
    self:AddEvt()
    self:AddCellClickEvent()
end

function PetWorkSpaceCell:FindObjs()
    self.emojiRoot = self:FindGO("emojiRoot")
    self.emoji = self:LoadPreferb_ByFullPath(path, self.emojiRoot)
    self.emoji.transform.localPosition = LuaGeometry.GetTempVector3()
    self.spaceEmoji = PetWorkSpaceEmoji.new(self.emoji)
    self.spaceEmoji:AddEventListener(MouseEvent.MouseClick, self.OnReward, self)
    self.icon = self:FindComponent("icon", UISprite)
    self.lockImg = self:FindGO("locked")
    self.unlockImg = self:FindGO("unlocked")
    self.name = self:FindComponent("name", UILabel)
    self.content = self:FindGO("Content")
    self.effectContainer = self:FindGO("EffectContainer")
    self.workingEffContainer = self:FindGO("WorkingEffContainer")
    self.activeImg = self:FindGO("ActiveImg")
end

function PetWorkSpaceCell:AddEvt()
    self:AddClickEvent(self.icon.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function PetWorkSpaceCell:OnReward(cellCtl)
    if not self.data then
        return
    end
    local data = PetWorkSpaceProxy.Instance:GetWorkSpaceDataById(self.data.id)
    if not data or not data.activeForbiddenFlag then
        ServiceScenePetProxy.Instance:CallGetPetWorkRewardPetCmd(self.data.id)
        return
    end
    MsgManager.ShowMsgByID(25716)
end

function PetWorkSpaceCell:SetData(data)
    self.data = data
    if data then
        self.content:SetActive(true)
        self:UpdateUI()
    else
        self.content:SetActive(false)
    end
end

function PetWorkSpaceCell:SetChoose(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function PetWorkSpaceCell:PlayChooseEffect()
    self.chooseEff = self:PlayUIEffect(EffectMap.UI.PetWorkSelected, self.effectContainer)
end

function PetWorkSpaceCell:UpdateChoose()
    if not self.id or self.id ~= self.chooseId then
        self:Hide(self.effectContainer)
    else
        if nil == self.chooseEff then
            self:PlayChooseEffect()
        end
        self:Show(self.effectContainer)
    end
end

function PetWorkSpaceCell:UpdateUI()
    local staticData = self.data.staticData
    self.name.text = staticData.Name
    if not self.activeImg then
        self:_setStatus()
        self:UpdateChoose()
        self.timeTick = TimeTickManager.Me():CreateTick(0, 1000, self.Update, self)
        return
    end
    self.activeImg:SetActive(nil ~= staticData.ActID)
    self:_setStatus()
    self:UpdateChoose()
    self.timeTick = TimeTickManager.Me():CreateTick(0, 1000, self.Update, self)
end

function PetWorkSpaceCell:Update()
    if Slua.IsNull(self.gameObject) then
        self:ClearTick()
        return
    end
    local data = self.data
    if not data then
        return
    end
    if data:MaxRewardLimited() and data.petEggs and 0 < #data.petEggs then
        self.spaceEmoji:SetData("rest")
        return
    end
    do
        local reward = data:GetUIReward()
        if data.state ~= PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_WORKING
            or data.activeForbiddenFlag then
            if data.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_REST then
                if reward then
                    self.spaceEmoji:SetData(reward)
                else
                    self.spaceEmoji:SetData("rest")
                end
            end
        else
            self.spaceEmoji:SetData(reward)
        end
    end
end

function PetWorkSpaceCell:_refreshWorkingEff()
    local data = self.data
    local isWorking = data:IsWorking()
    if not data:IsUnlock() or not isWorking or data:IsOverCfgTime() or data:MaxRewardLimited() then
        self.Hide(self.workingEffContainer)
    else
        if nil == self.workingEff then
            self.workingEff = self:PlayUIEffect(EffectMap.UI.PetWork, self.workingEffContainer)
        end
        self:Show(self.workingEffContainer)
    end
end

local tempColor = LuaColor(0.00392156862745098, 0.00784313725490196, 0.011764705882352941,
    0.6274509803921569)

function PetWorkSpaceCell:_setStatus()
    local data = self.data
    self.id = data.id
    IconManager:SetUIIcon(data.staticData.Gate, self.icon)
    ColorUtil.WhiteUIWidget(self.icon)
    self:_refreshWorkingEff()
    if data:IsOpen() then
        if data:IsUnlock() then
            if data.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_UNUSED then
                self:Show(self.unlockImg)
                self:Hide(self.lockImg)
                self:Hide(self.emoji)
            elseif data.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_WORKING
                or data.state == PetWorkSpaceProxy.ESpaceStatus.EWORKSTATE_REST then
                self:Show(self.emoji)
                self:Hide(self.lockImg)
                self:Hide(self.unlockImg)
            end
        else
            self:Show(self.lockImg)
            self:Hide(self.unlockImg)
            self:Hide(self.emoji)
        end
    else
        self:Hide(self.lockImg)
        self:Hide(self.unlockImg)
        self.name.text = ZhString.PetWorkSpace_unLockSpaceName
        self.icon.color = tempColor
        self:Hide(self.emoji)
    end
end

function PetWorkSpaceCell:ClearTick()
    if self.timeTick then
        TimeTickManager.Me():ClearTick(self)
    end
end

function PetWorkSpaceCell:OnDestroy()
    self:ClearTick()
end
