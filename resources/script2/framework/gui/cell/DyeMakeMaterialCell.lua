-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DyeMakeMaterialCell.txt

autoImport("ItemNewCell")
DyeMakeMaterialCell = class("DyeMakeMaterialCell", ItemNewCell)

function DyeMakeMaterialCell:Init()
    local obj = self:LoadPreferb("cell/ItemNewCell", self.gameObject)
    obj.transform.localPosition = LuaVector3.Zero()
    DyeMakeMaterialCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function DyeMakeMaterialCell:FindObjs()
    self.countDesc = self:FindGO("CountLab"):GetComponent(UILabel)
end

function DyeMakeMaterialCell:SetData(data)
    if not data then
        self.data = data
        return
    end
    DyeMakeMaterialCell.super.SetData(self, data)
    if self.numLab then
        self.numLab.text = ""
    end
    do
        local itemid = data.staticData.id
        local own = EquipMakeProxy.Instance:GetItemNumByStaticID(itemid)
        if data.num <= own then
            self.lackItems = nil
            self.countDesc.text = tostring(own) .. "/" .. tostring(data.num)
        else
            self.lackItems = self.lackItems or {}
            self.lackItems.id = itemid
            self.lackItems.count = data.num - own
            self.countDesc.text = string.format("[c][FF6021FF]%s[-][/c]/%s", tostring(own),
                tostring(data.num))
        end
        self.data = data
    end
end

function DyeMakeMaterialCell:GetLackItems()
    return self.lackItems
end

function DyeMakeMaterialCell:IsEnough()
    return nil == self.lackItems
end
