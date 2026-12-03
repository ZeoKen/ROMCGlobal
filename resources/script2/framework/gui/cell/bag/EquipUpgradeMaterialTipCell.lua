-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Bag/EquipUpgradeMaterialTipCell.txt

local BaseCell = autoImport("BaseCell")
EquipUpgradeMaterialTipCell = class("EquipUpgradeMaterialTipCell", BaseCell)

function EquipUpgradeMaterialTipCell:Init()
    self.icon = self:FindComponent("Icon", UISprite)
    self.name = self:FindComponent("Name", UILabel)
    self.count = self:FindComponent("Count", UILabel)
end

function EquipUpgradeMaterialTipCell:SetData(data)
    if not data or not data.id then
        self.gameObject:SetActive(false)
        return
    end
    self.gameObject:SetActive(true)
    local id = data.id
    local neednum = data.num
    local itemData = Table_Item[id]
    IconManager:SetItemIcon(itemData.Icon, self.icon)
    self.icon:MakePixelPerfect()
    self.name.text = itemData.NameZh
    if data.hideSearch then
        self.count.text = neednum
    else
        local searchnum = 0
        if id == 100 then
            searchnum = Game.Myself.data.userdata:Get(UDEnum.SILVER)
        elseif ItemData.CheckIsEquip(id) then
            BlackSmithProxy.Instance:GetMaterialEquips_ByEquipId(id, nil, true, nil,
                data.bagTypes or EquipInfo:GetEquipCheckTypes(),
                function(param, itemData)
                    if itemData.id == self.upgrade_equipid then
                        searchnum = searchnum + (itemData.num - 1)
                    else
                        searchnum = searchnum + itemData.num
                    end
                end)
        else
            local searchItems = BagProxy.Instance:GetMaterialItems_ByItemId(id,
                data.bagTypes or EquipInfo.GetEquipCheckTypes())
            for j = 1, #searchItems do
                if BagProxy.Instance:CheckIfFavoriteCanBeMaterial(searchItems[j]) ~= false then
                    searchnum = searchnum + searchItems[j].num
                end
            end
        end
        self.count.text = string.format(ZhString.GuildBuilding_Submit_MatNum, searchnum, neednum)
        local col = searchnum < neednum and "FF6021FF" or "6FA0F9FF"
        local success, value = ColorUtil.TryParseHexString(col)
        if success then
            self.count.color = value
        end
        local lackid = searchnum < neednum and id or nil
        self.lackid = lackid
        local lacknum = searchnum < neednum and neednum - searchnum or nil
        self.lacknum = lacknum
    end
end

function EquipUpgradeMaterialTipCell:GetLackMaterials()
    return self.lackid, self.lacknum
end

function EquipUpgradeMaterialTipCell:SetUpgradeEquipId(upgrade_equipid)
    self.upgrade_equipid = upgrade_equipid
end
