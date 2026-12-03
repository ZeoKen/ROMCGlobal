-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SnowCrownAreaAttrCell.txt

SnowCrownAreaAttrCell = class("SnowCrownAreaAttrCell", BaseCell)

function SnowCrownAreaAttrCell:Init()
    self:FindObjs()
end

function SnowCrownAreaAttrCell:FindObjs()
    self.bg = self.gameObject:GetComponent(UISprite)
    self.icon = self:FindComponent("Icon", UISprite)
    self.level = self:FindComponent("Level", UILabel)
    self.lock = self:FindGO("Lock")
    self.select = self:FindGO("Select")
    self.grey = self:FindGO("Grey")
    self:AddCellClickEvent()
end

function SnowCrownAreaAttrCell:SetData(data, index)
    self.index = index
    self.data = data
    if data and data.staticData then
        self.icon.spriteName = data.staticData.Icon
        self.icon:MakePixelPerfect()
        if 0 < data.level then
            local maxLevel = Game.SnowCrownGroupMaxLevel[data.id // 100]
            self.level.text = maxLevel ~= nil
                and maxLevel <= data.level
                and ZhString.SnowCrown_MaxLevel
                or "Lv." .. data.level
        else
            self.level.text = ""
        end
        self.lock:SetActive(data.isLock or false)
    end
    if not self.grey then
        return
    end
    local grey = self.grey
    local SetActive = grey.SetActive
    local ok
    if data == nil or data.isGrey ~= true then
        ok = false
    else
        ok = not data.isLock
    end
    SetActive(grey, ok)
end

function SnowCrownAreaAttrCell:SetSelect(select)
    self.select:SetActive(select)
end
