-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Adventure/YoyoRoomToggleCell.txt

local BaseCell = autoImport("BaseCell")
YoyoRoomToggleCell = class("YoyoRoomToggleCell", BaseCell)
local choosen = "com_bg_money3"
local unChoosen = "com_bg_property"
local choosenLabCol = "[365A96]"
local unChoosenLabCol = "[383838]"

function YoyoRoomToggleCell:Init()
    YoyoRoomToggleCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function YoyoRoomToggleCell:FindObjs()
    self.chooseImg = self:FindComponent("bg", UISprite)
    self.roomName = self:FindComponent("roomName", UILabel)
end

function YoyoRoomToggleCell:ShowChooseImg(mapID)
    if mapID == self.data then
        self.chooseImg.spriteName = choosen
        self.roomName.text = string.format("[c]%s%s[-][/c]", choosenLabCol, self.name)
    else
        self.chooseImg.spriteName = unChoosen
        self.roomName.text = string.format("[c]%s%s[-][/c]", unChoosenLabCol, self.name)
    end
end

function YoyoRoomToggleCell:SetData(data)
    self.data = data
    local mapCsv = Table_Map[data]
    if not mapCsv or not mapCsv.NameZh then
        helplog("can't find Table_Map csvData ,error mapID: ", tostring(data))
    else
        self.roomName.text = mapCsv.NameZh
        self.name = mapCsv.NameZh
    end
end
