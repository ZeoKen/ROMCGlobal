-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MainViewAimMonsterCell.txt

local baseCell = autoImport("BaseCell")
MainViewAimMonsterCell = class("MainViewAimMonsterCell", baseCell)
MainViewAimMonsterCellEvent = {
    ValueChange = "MainViewAimMonsterCellEvent_ValueChange",
    BossCellHasSet = "MainViewAimMonsterCellEvent_BossCellHasSet"
}

function MainViewAimMonsterCell:Init()
    self:FindObjs()
    self:InitShow()
    self:AddCellClickEvent()
end

function MainViewAimMonsterCell:FindObjs()
    self.icon = self:FindGO("Icon"):GetComponent(UISprite)
    self.name = self:FindGO("Name"):GetComponent(UILabel)
    self.level = self:FindGO("Level"):GetComponent(UILabel)
    self.choose = self:FindComponent("choose", UIToggle)
    self.all = self:FindGO("All")
end

function MainViewAimMonsterCell:InitShow()

end

function MainViewAimMonsterCell:SetData(data)
    self.data = data
    local gameObject = self.gameObject
    local SetActive = gameObject.SetActive
    local result
    if data == nil then
        result = false
    else
        result = data:IsShow()
    end
    SetActive(gameObject, result)
    if not data then
        return
    end
    do
        local id = data:GetId()
        if id == 0 then
            self.all:SetActive(true)
            self.level.gameObject:SetActive(false)
            self.name.gameObject:SetActive(false)
            self.icon.gameObject:SetActive(false)
            if data.showToggle then
                self.choose.gameObject:SetActive(true)
            else
                self.choose.gameObject:SetActive(false)
            end
        else
            self.all:SetActive(false)
            self.level.gameObject:SetActive(true)
            self.name.gameObject:SetActive(true)
            self.choose.gameObject:SetActive(true)
            local monster = Table_Monster[id]
            local boss = Table_Boss[id]
            if monster then
                self.name.text = monster.NameZh
                self.level.text = "Lv." .. data:GetLevel()
                if monster.Features and 0 < monster.Features & 1024 then
                    self.level.text = "Lv.???"
                end
                local symbolName = nil
                if data:GetBossType() == 3 then
                    symbolName = "ui_mvp_dead11_JM"
                elseif monster.Type == "MVP" then
                    symbolName = "map_mvpboss"
                elseif monster.Type == "MINI" then
                    symbolName = "map_miniboss"
                end
                if boss and boss.Type == 3 then
                    symbolName = "ui_mvp_dead11_JM"
                end
                if symbolName then
                    IconManager:SetMapIcon(symbolName, self.icon)
                    self.icon.gameObject:SetActive(true)
                    EventManager.Me():PassEvent(MainViewAimMonsterCellEvent.BossCellHasSet, id)
                else
                    self.icon.gameObject:SetActive(false)
                end
            end
            self:RegisterGuide(id)
        end
    end
end

function MainViewAimMonsterCell:GetChooseValue()
    return self.choose.value
end

function MainViewAimMonsterCell:SetChoose(isChoose)
    self.choose.value = isChoose
end

function MainViewAimMonsterCell:RegisterGuide(id)
    if id == 50021 then
        self:AddOrRemoveGuideId(self.gameObject, 464)
    end
end
