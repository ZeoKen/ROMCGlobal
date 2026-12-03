-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/TeamOptionGSonCell.txt

local BaseCell = autoImport("BaseCell")
TeamOptionGSonCell = class("TeamOptionGSonCell", BaseCell)

function TeamOptionGSonCell:Init()
    self:InitCell()
end

function TeamOptionGSonCell:InitCell()
    self.label = self:FindComponent("Label", UILabel)
    self.tog = self:FindComponent("Toggle", UIToggle)
    self:SetEvent(self.gameObject,
        function()
            self.tog.value = true
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function TeamOptionGSonCell:SetData(data)
    self.data = data
    if not data or data.SetShow ~= 1 then
        self.gameObject:SetActive(false)
    else
        self.label.text = data.NameZh
        self.gameObject:SetActive(true)
    end
end

function TeamOptionGSonCell:SetChoose(b)
    self.tog.value = b
end
