-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ERSlotTypeCell.txt

local BaseCell = autoImport("BaseCell")
ERSlotTypeCell = class("ERSlotTypeCell", BaseCell)

function ERSlotTypeCell:Init()
    self:FindObjs()
    self:AddCellClickEvent()
end

function ERSlotTypeCell:FindObjs()
    self.select = self:FindGO("Select")
    self.label = self:FindComponent("Label", UILabel)
    self:Select(false)
end

function ERSlotTypeCell:SetData(data)
    self.data = data
    self.label.text = data.data
end

function ERSlotTypeCell:Select(isSelect)
    self.select:SetActive(isSelect)
    local config = GameConfig.Servant.EquipRecommend_SelectColor
    if not config then
        LogUtility.Error(string.format("[%s] Select() Error : GameConfig.Servant.EquipRecommend_SelectColor == nil!",
            self.__cname))
        return nil
    end
    local color = isSelect and 2 or 1
    color = config[color]
    self.label.color = LuaGeometry.GetTempColorByHtml(color)
end
