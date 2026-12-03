-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/CommonUnlockInfo.txt

local BaseCell = autoImport("BaseCell")
CommonUnlockInfo = class("CommonUnlockInfo", BaseCell)

function CommonUnlockInfo:Init()
    self.content = self:FindComponent("Content", UILabel)
    self.itemGrid = self:FindComponent("ItemGrid", UIGrid)
    self.bg = self:FindGO("Bg")
    self.ctl = UIGridListCtrl.new(self.itemGrid, ItemCell, "ItemCell")
    self.icon = self:FindComponent("TitleIcon", UISprite)
    self:AddClickEvent(self.gameObject,
        function(go)
            self:PassEvent(SystemUnLockEvent.ShowNextEvent, self.data)
        end)
    self.effectMap = {}
    self.effectMap[1] = self:FindGO("TitleEffect")
    self.effectMap[2] = self:FindGO("TitleEffect2")
end

function CommonUnlockInfo:SetData(data)
    self.data = data
    local data2 = data and data.data
    if not data2 then
        return
    end
    local icontype = data2.icontype
    local icon = data2.icon
    local datas = data2.datas
    do
        local effectIndex = data2.effectIndex
        local content = data2.content
        if icontype == 1 then
            IconManager:SetItemIcon(icon, self.icon)
        else
            IconManager:SetUIIcon(icon, self.icon)
        end
        self.icon:MakePixelPerfect()
        if content then
            self.itemGrid.gameObject:SetActive(false)
            self.content.gameObject:SetActive(true)
            self.content.text = content
        else
            self.itemGrid.gameObject:SetActive(true)
            self.content.gameObject:SetActive(false)
            self.ctl:ResetDatas(datas)
        end
        if not effectIndex then
            effectIndex = 1
        end
        for i = 1, #self.effectMap do
            local effectMap = self.effectMap[i]
            effectMap:SetActive(i == effectIndex)
        end
        if data2.showbg ~= nil then
            self.bg:SetActive(data2.showbg)
        end
    end
end
