-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetDropItemCell.txt

PetDropItemCell = class("PetDropItemCell", ItemCell)

function PetDropItemCell:Init()
    local itemCell = self:FindGO("Common_ItemCell")
    if not itemCell then
        local go = self:LoadPreferb("cell/ItemCell", self.gameObject)
        go.name = "Common_ItemCell"
    end
    PetDropItemCell.super.Init(self)
    self.chooseSymbol = self:FindGO("ChooseSymbol")
    self.rare = self:FindGO("rare")
    self.conditionLab = self:FindGO("condition")
    self:AddCellClickEvent()
end

function PetDropItemCell:SetData(data)
    self.data = data
    PetDropItemCell.super.SetData(self, data)
    if data then
        self.rare:SetActive(data.Rare)
        if data.Locked then
            self:SetTextureGrey(self.gameObject)
            self:Hide(self.numLab)
            self.conditionLab:SetActive(true)
        else
            self:SetTextureWhite(self.gameObject)
            self:Show(self.numLab)
            self.conditionLab:SetActive(false)
        end
        local chooseData = PetAdventureProxy.Instance:GetChooseQuestData()
        if not data.Locked then
            local matchNum = PetAdventureProxy.Instance:GetMatchNum()
            if not data.DynamicReward or chooseData.status ~= PetAdventureProxy.QuestPhase.MATCH then
                if data.rewardCount <= 1 then
                    if matchNum == 0 then
                        self:UpdateNumLabel("")
                    elseif data.Rare or chooseData.status ~= PetAdventureProxy.QuestPhase.MATCH then
                        local t = data.rewardCount == 1 and "" or data.rewardCount
                        self:UpdateNumLabel(t)
                    else
                        self:UpdateNumLabel("0-?")
                    end
                else
                    self:UpdateNumLabel(data.rewardCount)
                end
            elseif matchNum == 0 then
                self:UpdateNumLabel("")
            else
                self:UpdateNumLabel("0~" .. math.max(1, data.rewardCount))
            end
        end
        self.gameObject:SetActive(true)
    else
        self.gameObject:SetActive(false)
    end
end
