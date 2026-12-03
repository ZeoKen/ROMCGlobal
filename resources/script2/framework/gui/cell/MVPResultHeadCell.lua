-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MVPResultHeadCell.txt

local baseCell = autoImport("BaseCell")
MVPResultHeadCell = class("MVPResultHeadCell", baseCell)

function MVPResultHeadCell:Init()
    self:FindObjs()
end

function MVPResultHeadCell:FindObjs()
    self.icon = self:FindGO("Icon"):GetComponent(UISprite)
end

function MVPResultHeadCell:SetData(data)
    self.data = data
    if data == nil then
        return
    end
    do
        local staticData = Table_Monster[data]
        if staticData ~= nil then
            IconManager:SetFaceIcon(staticData.Icon, self.icon)
        end
    end
end
