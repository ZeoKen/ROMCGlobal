-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Home/HouseChooseCell.txt

HouseChooseCell = class("HouseChooseCell", BaseCell)

function HouseChooseCell.SetSelectID(id)
    HouseChooseCell.CurSelectID = id
end

function HouseChooseCell:Init()
    HouseChooseCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
end

function HouseChooseCell:FindObjs()
    self.objHouseIcon = self:FindGO("sprHouseIcon")
    self.sprHouseIcon = self.objHouseIcon:GetComponent(UISprite)
    self.objLock = self:FindGO("lock")
    self.labHouseName = self:FindComponent("labHouseName", UILabel)
    self.objSelect = self:FindGO("select")
end

function HouseChooseCell:AddEvts()
    self:AddCellClickEvent()
end

function HouseChooseCell:SetData(data)
    self.data = data
    local haveData = data ~= nil
    if self.isActive ~= haveData then
        self.gameObject:SetActive(haveData)
        self.isActive = haveData
    end
    if not haveData then
        return
    end
    self.labHouseName.text = data.NameZh
    local success = IconManager:SetHomeBuildingIcon(data.Icon, self.sprHouseIcon)
    self.objHouseIcon:SetActive(success == true)
    if success then
        self.sprHouseIcon:MakePixelPerfect()
    end
    self.objLock:SetActive(not FunctionUnLockFunc.Me():CheckCanOpen(data.MenuID))
    self:RefreshSelect()
end

function HouseChooseCell:RefreshSelect()
    local objSelect = self.objSelect
    local SetActive = objSelect.SetActive
    local ok
    if self.CurSelectID == nil then
        ok = false
    else
        ok = (self.data and self.data.id) == self.CurSelectID
    end
    SetActive(objSelect, ok)
end
