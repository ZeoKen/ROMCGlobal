-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PostItemCell.txt

PostItemCell = class("PostItemCell", ItemCell)

function PostItemCell:Init()
    self.itemobj = self:LoadPreferb("cell/ItemCell", self.gameObject)
    self.itemobj.transform.localPosition = LuaGeometry.GetTempVector3()
    PostItemCell.super.Init(self)
    self:FindObjs()
    self:AddCellClickEvent()
end

function PostItemCell:FindObjs()
    self.emptyPos = self:FindGO("EmptyPos")
end

function PostItemCell:SetData(data)
    self.emptyPos:SetActive(nil == data)
    self.itemobj:SetActive(nil ~= data)
    if data then
        PostItemCell.super.SetData(self, data)
        self:SetPostGray(data.attach)
    end
    self.data = data
end

function PostItemCell:SetPostGray(var)
    local func = var and ColorUtil.GrayUIWidget or ColorUtil.WhiteUIWidget
    func(self.icon)
    func(self:GetBgSprite())
end
