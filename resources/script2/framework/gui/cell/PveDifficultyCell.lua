-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PveDifficultyCell.txt

local baseCell = autoImport("BaseCell")
local _BgSpriteName = {
    unlockSp = "Novicecopy_bg_06",
    unlockSp2 = "Novicecopy_bg_15",
    lockSp = "Novicecopy_bg_07",
    unlockOutlineColor = Color(0.4980392156862745, 0.6941176470588235, 0.8705882352941177, 1),
    unlock2OutlineColor = Color(0.592156862745098, 0.5686274509803921, 0.8313725490196079, 1),
    lockOutlineColor = Color(0.3803921568627451, 0.3803921568627451, 0.3803921568627451, 1)
}
local _RomanType = 9
PveDifficultyCell = class("PveDifficultyCell", baseCell)

function PveDifficultyCell:Init()
    PveDifficultyCell.super.Init(self)
    self:FindObj()
    self:AddCellClickEvent()
end

function PveDifficultyCell:FindObj()
    self.root = self:FindGO("Root")
    self.emptyRoot = self:FindGO("EmptyRoot")
    self.bg = self:FindComponent("Sprite", UISprite, self.root)
    self.choosenObj = self:FindGO("Choosen", self.root)
    self.desc = self:FindComponent("Desc", UILabel, self.root)
    self.finishGo = self:FindGO("Finish", self.root)
    self.lvLab = self:FindComponent("Lv", UILabel, self.root)
    self.lockGo = self:FindGO("Lock", self.root)
end

function PveDifficultyCell:SetData(data)
    self.data = data
    if data == PveEntranceProxy.EmptyDiff then
        self:Show(self.emptyRoot)
        self:Hide(self.root)
        return
    end
    self:Hide(self.emptyRoot)
    self:Show(self.root)
    local entranceData = data.staticEntranceData
    self.diff = entranceData.staticDifficulty
    self.lvLab.text = string.format(ZhString.Pve_Lv, entranceData.lv)
    local isPveCard = entranceData:IsPveCard()
    self.desc.text = entranceData:GetDifficultyDesc()
    local open = PveEntranceProxy.Instance:IsOpen(data.id)
    self.lockGo:SetActive(not open)
    if open then
        self.bg.spriteName = entranceData:IsHardMode() and _BgSpriteName.unlockSp2
            or _BgSpriteName.unlockSp
        self.desc.effectColor = entranceData:IsHardMode() and _BgSpriteName.unlock2OutlineColor
            or _BgSpriteName.unlockOutlineColor
    else
        self.bg.spriteName = _BgSpriteName.lockSp
        self.desc.effectColor = _BgSpriteName.lockOutlineColor
    end
    self:UpdateChoose()
    local max_challengeCount = entranceData.staticData.ChallengeCount
    if isPveCard then
        max_challengeCount = max_challengeCount + (PveEntranceProxy.Instance.pveCard_addTimes or 0)
    end
    local server_challengeCount = data:GetPassTime()
    if isPveCard or entranceData:IsElement() or entranceData:IsStarArk() then
        self.finishGo:SetActive(data:GetQuick())
    elseif entranceData:IsAstral() then
        self.finishGo:SetActive(data:CheckAccPass() or false)
    else
        self.finishGo:SetActive(max_challengeCount == server_challengeCount)
    end
end

function PveDifficultyCell:SetChoosen(id)
    self.chooseDifficulty = id
    self:UpdateChoose()
end

function PveDifficultyCell:UpdateChoose()
    if not self.diff or not self.chooseDifficulty or self.diff ~= self.chooseDifficulty then
        self.choosenObj:SetActive(false)
    else
        self.choosenObj:SetActive(true)
    end
end
