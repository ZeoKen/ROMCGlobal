-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PlayerSurveyClassCell.txt

local BaseCell = autoImport("BaseCell")
PlayerSurveyClassCell = class("PlayerSurveyClassCell", BaseCell)

function PlayerSurveyClassCell:Init()
    PlayerSurveyClassCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
end

function PlayerSurveyClassCell:FindObjs()
    self.classIcon = self:FindGO("ClassIcon"):GetComponent(UISprite)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.chooseStatus = false
    self.chooseSymbol:SetActive(false)
end

function PlayerSurveyClassCell:SetData(data)
    local data2 = data
    local classID = data2
    local config = Table_Class[classID]
    if not config then
        return
    end
    if IconManager:SetProfessionIcon(config.icon, self.classIcon) then
        self.classIcon.gameObject:SetActive(true)
    else
        self.classIcon.gameObject:SetActive(true)
    end
end

function PlayerSurveyClassCell:AddEvts()
    self:SetEvent(self.gameObject,
        function()
            self:PassEvent(PlayerSurveyEvent.ClickClassTog, self)
        end)
end

function PlayerSurveyClassCell:SetChoose(bool)
    self.chooseStatus = bool
    self.chooseSymbol:SetActive(bool)
end

function PlayerSurveyClassCell:SwitchStatus()
    self.chooseStatus = not self.chooseStatus
    self.chooseSymbol:SetActive(self.chooseStatus)
end
