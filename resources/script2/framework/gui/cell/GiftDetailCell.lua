-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GiftDetailCell.txt

GiftDetailCell = class("GiftDetailCell", BaseCell)

function GiftDetailCell:Init()
    self:FindObjs()
end

function GiftDetailCell:FindObjs()
    local itemContainer = self:FindGO("ItemContainer")
    local cell = self:LoadPreferb("cell/ItemCell", itemContainer)
    cell.transform.localPosition = LuaGeometry.Const_V3_zero
    self.itemCell = ItemCell.new(cell)
    self.rateImg = self:FindGO("uiImgRate")
    self.nameLabel = self:FindComponent("Name", UILabel)
    self.descLabel = self:FindComponent("Desc", UILabel)
    self.previewBtn = self:FindGO("PreviewButton")
    self:AddClickEvent(self.previewBtn,
        function()
            self:OnClickPreview()
        end)
end

function GiftDetailCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    do
        local itemData = ItemData.new(data.itemid, data.itemid)
        itemData.num = data.num
        self.itemData = itemData
        self.itemCell:SetData(itemData)
        self.nameLabel.text = itemData:GetName()
        self.rateImg:SetActive(data.probability or false)
        local x, _, z = LuaGameObject.GetLocalPositionGO(self.nameLabel.gameObject)
        if data.safety then
            self.descLabel.text = string.format(ZhString.NewRecharge_Buy_Rate, data.showcount,
                data.guaranteed)
            LuaGameObject.SetLocalPositionGO(self.nameLabel.gameObject, x, 44, z)
        else
            self.descLabel.text = ""
            LuaGameObject.SetLocalPositionGO(self.nameLabel.gameObject, x, 14, z)
        end
        local isActive = false
        if itemData:IsPic() then
            local composeId = itemData.staticData.ComposeID
            local productId = composeId
                and Table_Compose[composeId]
                and Table_Compose[composeId].Product.id
            local product = productId and ItemData.new("Product", productId)
            isActive = not (not product or not product:CanEquip())
        elseif itemData:IsHomePic() then
            isActive = itemData:IsHomeMaterialPic()
        elseif itemData:EyeCanEquip() then
            isActive = true
        elseif itemData:HairCanEquip() then
            isActive = true
        elseif itemData:IsMountPet() then
            isActive = true
        elseif itemData:IsFurniture() then
            isActive = true
        elseif itemData:IsFashion() then
            if not itemData:CanEquip(itemData.equipInfo:IsMount()) or itemData:IsTrolley() then
                isActive = false
            elseif Game.Myself.data:IsInMagicMachine() then
                isActive = false
            else
                isActive = not Game.Myself.data:IsEatBeing()
            end
        else
            local cfgShowShield
            if itemData.equipInfo then
                if itemData.equipInfo:IsWeapon() or itemData.equipInfo:IsMount() then
                    if not itemData:CanEquip(itemData.equipInfo:IsMount()) or itemData:IsTrolley() then
                        isActive = false
                    elseif Game.Myself.data:IsInMagicMachine() then
                        isActive = false
                    else
                        isActive = not Game.Myself.data:IsEatBeing()
                    end
                elseif not itemData.equipInfo
                    or itemData.equipInfo:GetEquipType() ~= EquipTypeEnum.Shield then
                    isActive = not not (GameConfig.BattlePass.EquipPreview
                        and GameConfig.BattlePass.EquipPreview[itemData.staticData.id])
                else
                    cfgShowShield = GameConfig.Profession.show_shield_typeBranches
                    isActive = cfgShowShield ~= nil
                        and 0
                            < TableUtility.ArrayFindIndex(cfgShowShield,
                                MyselfProxy.Instance:GetMyProfessionTypeBranch())
                end
            elseif not itemData.equipInfo
                or itemData.equipInfo:GetEquipType() ~= EquipTypeEnum.Shield then
                isActive = not not (GameConfig.BattlePass.EquipPreview
                    and GameConfig.BattlePass.EquipPreview[itemData.staticData.id])
            else
                cfgShowShield = GameConfig.Profession.show_shield_typeBranches
                isActive = cfgShowShield ~= nil
                    and 0
                        < TableUtility.ArrayFindIndex(cfgShowShield,
                            MyselfProxy.Instance:GetMyProfessionTypeBranch())
            end
        end
        self.previewBtn:SetActive(isActive)
    end
end

function GiftDetailCell:OnClickPreview()
    if not self.itemData then
        return
    end
    if not self.itemData.equipInfo or not self.itemData.equipInfo:IsMyDisplayForbid() then
        self:PassEvent(GiftDetailTip.ShowPreview, self)
        return
    end
    MsgManager.ShowMsgByID(40310)
end

function GiftDetailCell:OnCellDestroy()
    if self.itemCell then
        self.itemCell:ClearAllCellParts()
        self.itemCell = nil
    end
end
