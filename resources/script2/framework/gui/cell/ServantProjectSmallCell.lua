-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ServantProjectSmallCell.txt

ServantProjectSmallCell = class("ServantProjectSmallCell", BaseCell)

function ServantProjectSmallCell:Init()
    self.selected = self:FindComponent("_selected", UILabel)
    self.normal = self:FindComponent("_normal", UILabel)
    self.red = self:FindGO("red")
    self:AddClickEvent(self.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function ServantProjectSmallCell:SetData(data)
    self.data = data
    self.id = data.id
    self.selected.text = data.name
    self.normal.text = data.name
    local red = self.red
    local SetActive = red.SetActive
    local red2 = self.data.red
    if not red2 then
        SetActive(red, red2)
        return
    end
    SetActive(red, self.data.red == true)
end

function ServantProjectSmallCell:SetSelected(isTrue)
    if isTrue then
        self.selected.gameObject:SetActive(true)
        self.normal.gameObject:SetActive(false)
    else
        self.selected.gameObject:SetActive(false)
        self.normal.gameObject:SetActive(true)
    end
end
