-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TriplePlayerPvpWaittingCell.txt

local baseCell = autoImport("BaseCell")
TriplePlayerPvpWaittingCell = class("TriplePlayerPvpWaittingCell", baseCell)
local tempVector3 = LuaVector3.Zero()

function TriplePlayerPvpWaittingCell:Init()
    TriplePlayerPvpWaittingCell.super.Init(self)
    self:FindObjs()
end

function TriplePlayerPvpWaittingCell:FindObjs()
    self.emptyRoot = self:FindGO("EmptyRoot")
end

function TriplePlayerPvpWaittingCell:InitHead()
    if self.portraitCell then
        return
    end
    self.portraitCell = PlayerFaceCell.new(self.gameObject)
    self.portraitCell:SetMinDepth(1)
end

function TriplePlayerPvpWaittingCell:SetData(data)
    self.data = data
    if data and TriplePlayerPvpProxy.EmptyHead ~= data then
        self:InitHead()
        self.emptyRoot:SetActive(false)
        self.portraitCell.gameObject:SetActive(true)
        self.portraitCell:SetData(data)
        return
    end
    self.emptyRoot:SetActive(true)
    if self.portraitCell then
        self.portraitCell.gameObject:SetActive(false)
    end
end

function TriplePlayerPvpWaittingCell:OnCellDestroy()
    if self.portraitCell then
        self.portraitCell:RemoveIconEvent()
    end
end
