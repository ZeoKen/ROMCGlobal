-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Gvg/GVGStatCell.txt

GVGStatCell = class("GVGStatCell", BaseCell)

function GVGStatCell:Init()
    self:FindObjs()
end

function GVGStatCell:FindObjs()
    self.dataTable = self:FindComponent("DataTable", UITable)
    self.professionIcon = self:FindComponent("Career", UISprite, self.dataTable.gameObject)
    self.nameLabel = self:FindComponent("Data1", UILabel, self.dataTable.gameObject)
    self.nameLabel.skipTranslation = true
end

function GVGStatCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    self.nameLabel.text = data.name or ""
    do
        local config = Table_Class[data.profession]
        if config then
            IconManager:SetProfessionIcon(config.icon, self.professionIcon)
        end
        self.nameLabel:ProcessText()
        self.dataTable:Reposition()
    end
end
