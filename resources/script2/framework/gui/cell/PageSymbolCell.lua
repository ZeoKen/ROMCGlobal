-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PageSymbolCell.txt

PageSymbolCell = class("PageSymbolCell", BaseCell)

function PageSymbolCell:Init()
    PageSymbolCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
end

function PageSymbolCell:FindObjs()
    self.togSelect = self.gameObject:GetComponent(UIToggle)
end

function PageSymbolCell:AddEvts()

end

function PageSymbolCell:SetData(data)
    self.index = data
end

function PageSymbolCell:Select(isSelect)
    self.togSelect.value = isSelect == nil or isSelect
end
