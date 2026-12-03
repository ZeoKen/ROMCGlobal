-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GainWayTipCellV1.txt

local baseCell = autoImport("BaseCell")
GainWayTipCellV1 = class("GainWayTipCellV1", baseCell)

local function DescInfo(id)
    if not _DescInfo then
        _DescInfo = {
            [GainWayData.Type.Dungeon] = { table = "Table_PveRaidEntrance", field = "Name" },
            [GainWayData.Type.Monster] = {
                [GainWayData.MonsterType.Wild] = { table = "Table_Map", field = "NameZh" }
            },
            [GainWayData.Type.Compose] = {
                [GainWayData.ComposeType.PicMake] = { table = "Table_Item", field = "NameZh" },
                [GainWayData.ComposeType.Compose] = { table = "Table_Item", field = "NameZh" }
            },
            [GainWayData.Type.Guild] = { table = "Table_GuildBuilding", field = "Name" },
            [GainWayData.Type.Achievement] = {
                [GainWayData.AchievementType.System] = {
                    table = "Table_Achievement",
                    field = "Name"
                },
                [GainWayData.AchievementType.Dungeon] = {
                    table = "Table_PveRaidEntrance",
                    field = "Name"
                }
            }
        }
    end
    return _DescInfo[id]
end

function GainWayTipCellV1:Init()
    self:FindObjs()
    self:AddCellClickEvent()
end

function GainWayTipCellV1:FindObjs()
    self.itemName = self:FindGO("itemName"):GetComponent(UILabel)
    self.getWay = self:FindGO("getWay"):GetComponent(UILabel)
    self.signSprite = self:FindGO("signSprite"):GetComponent(UISprite)
    self.Icon_Sprite = self:FindGO("Icon_Sprite"):GetComponent(UISprite)
    self.bossLevel = self:FindGO("bossLevel"):GetComponent(UILabel)
    self.gotoBtn = self:FindGO("GoToButton")
    self:AddClickEvent(self.gotoBtn,
        function(go)
            self:PassEvent(ItemEvent.GoTraceItem, self.data)
        end)
end

function GainWayTipCellV1:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.signSprite.gameObject:SetActive(false)
    do
        local config = GameConfig.GainWay[data.type]
        self.itemName.text = data.name or config.name
        UIUtil.WrapLabel(self.itemName)
        local canTrace = data:CanTrace()
        self.gotoBtn:SetActive(canTrace)
        local descinfo = DescInfo(data.type)
        if descinfo == nil then
            local desc = data.desc or canTrace and config.desc or config.expiredesc
            if data.subtype ~= nil then
                local item = desc[data.subtype]
                if item then
                    desc = item
                end
            end
            if data.value ~= nil then
                desc = string.format(desc, data.value)
            end
            self.getWay.text = desc
        else
            if data.subtype ~= nil then
                local item = descinfo[data.subtype]
                if item then
                    descinfo = item
                end
            end
            local table = descinfo.table
            if table == nil then
                local desc = config.desc
                local item = desc[data.subtype]
                if item then
                    desc = item
                end
                self.getWay.text = desc
            else
                table = _G[table]
                if table ~= nil then
                    table = table[data.value]
                    if table ~= nil then
                        local desc = config.desc
                        local item = desc[data.subtype]
                        if item then
                            desc = item
                        end
                        self.getWay.text = string.format(desc, table[descinfo.field])
                    end
                end
            end
        end
        self.bossLevel.text = ""
        if data.icon then
            IconManager:SetFaceIcon(data.icon, self.Icon_Sprite)
        elseif data.subtype == GainWayData.PetType.Compose then
            IconManager:SetNpcMonsterIconByID(data.value, self.Icon_Sprite)
        else
            IconManager:SetUIIcon(config.icon, self.Icon_Sprite)
        end
    end
end
