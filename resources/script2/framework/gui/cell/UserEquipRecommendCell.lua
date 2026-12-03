-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/UserEquipRecommendCell.txt

autoImport("HeadIconCell")
UserEquipRecommendCell = class("UserEquipRecommendCell", BaseCell)

function UserEquipRecommendCell:Init()
    self:FindObjs()
end

function UserEquipRecommendCell:FindObjs()
    self:AddCellClickEvent()
    self.headContainer = self:FindGO("HeadContainer")
    self.careerBg = self:FindGO("CareerBg")
    self.profession = self:FindComponent("ProfessionIcon", UISprite)
    self.colorIcon = self:FindComponent("Color", UISprite)
    self.empty = self:FindGO("Empty")
    self.pvp = self:FindGO("pvp")
    self:TryInitHeadIcon()
end

function UserEquipRecommendCell:SetData(data)
    self.data = data
    if not data or data == BagItemEmptyType.Empty then
        self:SetEmpty(true)
    else
        local profession = data:GetProfession()
        local config = Table_Class[profession]
        if config then
            IconManager:SetNewProfessionIcon(config.icon, self.profession)
            local colorKey = "CareerIconBg" .. config.Type
            self.colorIcon.color = ProfessionProxy.Instance:SafeGetColorFromColorUtil(colorKey)
        end
        if self.headIcon then
            local randomUserIcons = GameConfig.PassUserInfo.randomUserIcons
            if randomUserIcons then
                if not data.id or not (0 < data.id) then
                    local props = data.playerData.props
                    local prop = props:GetPropByName("Atk")
                    local per = props:GetPropByName("AtkPer")
                    if per then
                        local value = per:GetValue()
                        per = value or 0
                    else
                        per = 0
                    end
                    local value = prop:GetValue() * (1 + per)
                    math.randomseed(value)
                else
                    math.randomseed(data.id)
                end
                local index = math.random(1, #randomUserIcons)
                local headId = randomUserIcons[index]
                local headConfig = Table_HeadImage[headId]
                if headConfig then
                    self.headIcon:SetSimpleIcon(headConfig.Picture)
                end
            end
        end
        self:SetEmpty(false)
        self.pvp:SetActive(data:IsFromPvp())
    end
end

function UserEquipRecommendCell:TryInitHeadIcon()
    if self.headIcon == nil then
        self.headIcon = HeadIconCell.new()
        self.headIcon:CreateSelf(self.headContainer)
        self.headIcon:SetScale(0.6)
        self.headIcon:SetMinDepth(1)
        self.headIcon:DisableBoxCollider(false)
        return
    else
        return
    end
end

function UserEquipRecommendCell:SetEmpty(empty)
    self.empty:SetActive(empty)
    self.careerBg:SetActive(not empty)
    self.headContainer:SetActive(not empty)
end
