-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GvgBuildingItemCell.txt

local _ColorRed = "[c][FF4637]"
local _PACKAGECHECK = GameConfig.PackageMaterialCheck.equipcompose
local _BagProxy = nil
GvgBuildingItemCell = class("GvgBuildingItemCell", ItemCell)

function GvgBuildingItemCell:Init()
    _BagProxy = BagProxy.Instance
    local obj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    obj.transform.localPosition = LuaVector3.Zero()
    GvgBuildingItemCell.super.Init(self)
    self:AddCellClickEvent()
end

function GvgBuildingItemCell:SetData(data)
    if not data then
        self.data = data
        return
    end
    GvgBuildingItemCell.super.SetData(self, data)
    do
        local num = data.num
        if not (1 < num) then
            self.data = data
            return
        end
        local ownNum = _BagProxy:GetItemNumByStaticID(data.staticData.id, _PACKAGECHECK)
        local colorStr = num <= ownNum and "" or _ColorRed
        self.numLab.text = colorStr .. ownNum .. "[-][/c]/" .. num
        self.data = data
    end
end
