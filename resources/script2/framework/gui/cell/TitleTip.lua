-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TitleTip.txt

autoImport("BaseTip")
TitleTip = class("TitleTip", BaseTip)
local yellowEffectColor = Color(0.6313725490196078, 0.6313725490196078, 0.6313725490196078, 1)
local grayEffectColor = Color(0.6196078431372549, 0.33725490196078434, 0 / 255, 1)
local lockBtnSpriteName = "com_btn_13"
local unlockBtnSpriteName = "com_btn_2"
local standardHeight = 58
local bgStandardHeight = 103

function TitleTip:Init()
    self.titleName = self:FindComponent("titleName", UILabel)
    self.propDesGO = self:FindGO("propDes")
    self.propDesLab = self:FindComponent("propDesLab", UILabel)
    self.unlockDes = self:FindComponent("unlockDes", UILabel)
    self.DesLab = self:FindComponent("DesLab", UILabel)
    self.ArrowBtn = self:FindComponent("ArrowBtn", UISprite)
    self.UseBtn = self:FindComponent("useBtn", UISprite)
    self.useBtnLab = self:FindComponent("useBtnLab", UILabel)
    self.DescFrame = self:FindComponent("Des", UISprite)
    self.bg = self:FindComponent("bg", UISprite)
    self.bgFrame = self:FindComponent("BgFrame", UISprite)
    self:_AddAnchor(self:FindComponent("useBtn", UISprite))
    self:_AddAnchor(self:FindComponent("BgButtomFrame", UISprite))
    self:_AddAnchor(self:FindComponent("bg", UISprite))
    self:_AddAnchor(self.bgFrame)
    self:_AddAnchor(self.titleName)
    self:AddButtonEvent("useBtn",
        function(obj)
            self:ClickUseBtn()
        end)
    self:AddButtonEvent("ArrowBtn",
        function(obj)
            self:ClickArrowBtn()
        end)
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)

    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    EventManager.Me():AddEventListener(ServiceEvent.UserEventChangeTitle, self.SetUseBtnState, self)
    TitleTip.super.Init(self)
end

function TitleTip:SetData(data)
    self.callback = data.callback
    local data2 = data.itemdata
    self.data = data2
    self.id = data2.id
    self.unlocked = data2.unlocked
    self.type = data2.titleType
    self:SetUseBtnState()
    self:SetArrowBtnState()
    local staticData = Table_Appellation[self.id]
    if not staticData then
        return
    end
    local name = staticData.Name
    self.titleName.text = name
    local achieveId = self.data:GetAchievemnetIDByTitle(self.id)
    local unlockDes = nil
    if self.data:bActivityHideLock() then
        self.unlockDes.text = ZhString.UnlockActivityAppellation
        self:Hide(self.ArrowBtn)
    elseif not achieveId or 0 == achieveId then
        if not GameConfig.QuestAppellationIDs or not GameConfig.QuestAppellationIDs[self.id] then
            self:Hide(self.ArrowBtn)
            self.unlockDes.text = ZhString.UnlockActivityAppellation
        else
            if GameConfig.QuestAppellationIDs then
                local QuestAppellationID = GameConfig.QuestAppellationIDs[self.id]
                unlockDes = QuestAppellationID or ""
            else
                unlockDes = ""
            end
            self.unlockDes.text = string.format(ZhString.UnlockQuestAchievenment, unlockDes)
            self:Hide(self.ArrowBtn)
        end
    else
        self:Show(self.ArrowBtn)
        if Table_Achievement[achieveId] then
            local Name = Table_Achievement[achieveId].Name
            unlockDes = Name or ""
        else
            unlockDes = ""
        end
        self.unlockDes.text = string.format(ZhString.UnlockAchievenment, unlockDes)
    end
    local content = Table_Item[self.id].Desc
    self.DesLab.text = content
    local prop = staticData.BaseProp
    local propDesc = nil
    local hasProp = false
    for k, v in pairs(prop) do
        hasProp = true
        if propDesc then
            propDesc = propDesc .. " , " .. tostring(k) .. "+" .. tostring(v)
        else
            propDesc = tostring(k) .. "+" .. tostring(v)
        end
    end
    if not hasProp or not propDesc then
        self.propDesGO:SetActive(false)
        self.propDesLab.text = ""
    else
        self.propDesGO:SetActive(true)
        self.propDesLab.text = propDesc
    end
    self.callbackParam = data2.callbackParam
    self:_CalculateBgHeight()
    self:_UpdateAnchor()
end

function TitleTip:_CalculateBgHeight()
    local labelHeight = self.DesLab.height or 0
    local delta = labelHeight - standardHeight
    if 0 < delta then
        self.DescFrame.height = bgStandardHeight + delta
    else
        self.DescFrame.height = bgStandardHeight
    end
    if not self.bg or not self.bg.topAnchor or not self.propDesGO then
        return
    end
    do
        local isPropDesVisible = self.propDesGO.activeInHierarchy
        if isPropDesVisible then
            self.bg.topAnchor.absolute = 126
        else
            self.bg.topAnchor.absolute = 59
        end
        self.bg:ResetAndUpdateAnchors()
    end
end

function TitleTip:_AddAnchor(uirect)
    if self.anchors == nil then
        self.anchors = {}
    end
    self.anchors[#self.anchors + 1] = uirect
end

function TitleTip:_UpdateAnchor()
    if not self.anchors then
        return
    end
    for i = 1, #self.anchors do
        self.anchors[i]:ResetAndUpdateAnchors()
    end
end

function TitleTip:SetUseBtnState()
    local curTitle = Game.Myself.data:GetAchievementtitle()
    if self.unlocked then
        if not self.unlocked or self.id == curTitle then
            self.UseBtn.spriteName = unlockBtnSpriteName
            self.useBtnLab.text = ZhString.AchievementTitle_unfix
            self.useBtnLab.effectColor = grayEffectColor
        elseif TitleProxy.Instance:bLowerTitleGroup(self.id) then
            self.UseBtn.spriteName = lockBtnSpriteName
            self.useBtnLab.text = ZhString.QuickUsePopupFuncCell_UseBtn
            self.useBtnLab.effectColor = yellowEffectColor
        else
            self.UseBtn.spriteName = unlockBtnSpriteName
            self.useBtnLab.text = ZhString.QuickUsePopupFuncCell_UseBtn
            self.useBtnLab.effectColor = grayEffectColor
        end
    else
        self.UseBtn.spriteName = lockBtnSpriteName
        self.useBtnLab.text = ZhString.AchievementTitle_Unlock
        self.useBtnLab.effectColor = yellowEffectColor
    end
end

function TitleTip:SetArrowBtnState()
    local bVisibily = self.data:bVisibilyAchievement()
    local bActivityHideLock = self.data:bActivityHideLock()
    local unlock = FunctionUnLockFunc.Me():CheckCanOpen(23)
    if not unlock or self.data.hideFlag then
        self.ArrowBtn.gameObject:SetActive(false)
    elseif bActivityHideLock then
        self.ArrowBtn.gameObject:SetActive(false)
    elseif not bVisibily or self.unlocked then
        self.ArrowBtn.gameObject:SetActive(true)
    else
        self.ArrowBtn.gameObject:SetActive(false)
    end
end

function TitleTip:ClickUseBtn()
    local curTitle = Game.Myself.data:GetAchievementtitle()
    if not self.unlocked then
        return
    end
    local lowerCsv = TitleProxy.Instance:bLowerTitleGroup(self.id)
    if lowerCsv then
        local achieveName = lowerCsv.config.Name
        MsgManager.ShowMsgByIDTable(2871, achieveName)
        return
    end
    if curTitle == self.id then
        TitleProxy.Instance:ChangeTitle(2, 0)
    else
        TitleProxy.Instance:ChangeTitle(self.type, self.id)
    end
end

function TitleTip:ClickArrowBtn()
    local id = self.data:GetAchievemnetIDByTitle()
    if id and id ~= 0 then
        autoImport("AdventurePanel")
        AdventurePanel.OpenAchievePageById(id)
        self:DestroySelf()
    end
end

function TitleTip:AddIgnoreBounds(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:AddTarget(obj.transform)
    end
end

function TitleTip:CloseSelf()
    if self.callback then
        self.callback(self.callbackParam)
    end
    ((TipsView.Me())):HideCurrent()
end

function TitleTip:DestroySelf()
    if not Slua.IsNull(self.gameObject) then
        EventManager.Me():RemoveEventListener(ServiceEvent.UserEventChangeTitle, self.SetUseBtnState,
            self)
        GameObject.Destroy(self.gameObject)
    end
end
