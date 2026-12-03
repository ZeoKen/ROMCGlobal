-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ItemTipFuncCell.txt

local BaseCell = autoImport("BaseCell")
ItemTipFuncCell = class("ItemTipFuncCell", BaseCell)
local SnowManualFuncType = "Train"
local SnowManualItemId = 45563
local SnowManualRedTipId = SceneTip_pb.EREDSYS_SNOWMANUAL or 10788
ItemTipFuncCell.EBtnStyle = { Yellow = 1, Blue = 2, Red = 3, Grey = 4 }
local BtnStyle = ItemTipFuncCell.EBtnStyle
ItemTipFuncCell.backgroundSprite = {
    [BtnStyle.Yellow] = "new-com_btn_c",
    [BtnStyle.Blue] = "new-com_btn_a",
    [BtnStyle.Red] = "new-com_btn_red",
    [BtnStyle.Grey] = "new-com_btn_a_gray"
}
ItemTipFuncCell.outlineColor = {
    [BtnStyle.Yellow] = Color(0.7686274509803922, 0.5254901960784314, 0, 1),
    [BtnStyle.Blue] = Color(0.27058823529411763, 0.37254901960784315, 0.6823529411764706, 1),
    [BtnStyle.Red] = Color(0.6901960784313725, 0.29411764705882354, 0.29411764705882354, 1),
    [BtnStyle.Grey] = Color(0.39215686274509803, 0.40784313725490196, 0.4627450980392157, 1)
}

function ItemTipFuncCell:Init()
    self.label = self:FindChild("Label"):GetComponent(UILabel)
    self.label_effect_oriColor = self.label.effectColor
    self.label_effect_blueColor = LuaGeometry.GetTempColor(0.27058823529411763, 0.37254901960784315,
        0.6823529411764706, 1)
    self.originalPos = {}
    local originalPos = self.originalPos
    local originalPos2 = self.originalPos
    local originalPos3 = self.originalPos
    local x, y, z = LuaGameObject.GetLocalPositionGO(self.gameObject)
    originalPos3.z = z
    originalPos2.y = y
    originalPos.x = x
    self.bg = self:FindChild("Background"):GetComponent(UISprite)
    self.collider = self.gameObject:GetComponent(BoxCollider)
    self.funcTip = self:FindComponent("FuncTipLab", UILabel)
    self:AddCellClickEvent()
end

function ItemTipFuncCell:SetData(data)
    self:UnRegisterSnowManualRedTip()
    self.data = data
    if not data then
        self.gameObject:SetActive(false)
        self:UpdateGuideTarget()
        self:RegisterSnowManualRedTip()
        return
    end
    self.gameObject:SetActive(true)
    LuaGameObject.SetLocalPositionGO(self.gameObject, self.originalPos.x, self.originalPos.y,
        self.originalPos.z)
    self.bg.width = 180
    if self.funcTip then
        self:Hide(self.funcTip)
    end
    self.bg.spriteName = ItemTipFuncCell.backgroundSprite[data.btnStyle or BtnStyle.Yellow]
    self.label.effectColor = ItemTipFuncCell.outlineColor[data.btnStyle or BtnStyle.Yellow]
    if data.type == "Active" then
        if not data.itemData or not data.itemData.isactive then
            self.label.text = data.name
        else
            self.label.text = ZhString.ItemTipFuncCell_Down
        end
    elseif data.type == "GetTask" then
        if not data.itemData or not data.itemData.staticData then
            return
        end
        local questID = Table_UseItem[data.itemData.staticData.id].UseEffect.questid
        if questID then
            local bContain, enum = QuestProxy.Instance:checkQuestHasAccept(questID)
            if not bContain or not enum or enum ~= 1 then
                self.label.text = data.name
            else
                self.label.text = ZhString.AdventureRewardPanel_HasGetAward
                self:SetTextureGrey(self.gameObject)
            end
        end
    elseif data.type == "BeVIP" then
        LuaGameObject.SetLocalPositionGO(self.gameObject, self.originalPos.x, -30,
            self.originalPos.z)
        self.bg.width = 220
        self.label.text = data.name
        if self.funcTip then
            self:Show(self.funcTip)
            self.funcTip.text = ZhString.Lottery_VipFuncTip
        end
    elseif data.type == "UseAnonymousItem" then
        local isAnonymous = Game.Myself.data:IsAnonymous()
        self.label.text = isAnonymous and ZhString.ItemTip_TakeOff or ZhString.ItemTip_PutOn
    elseif not data.itemData or not data.itemData.isactive then
        self.label.text = data.name
    else
        self.label.text = ZhString.FunctionNpcFunc_Cancel
    end
    if data.inactive == true then
        self.collider.enabled = false
        self.bg.color = ColorUtil.NGUIShaderGray
        self.label.effectColor = ColorUtil.NGUIGray
    else
        self.collider.enabled = true
        self.bg.color = ColorUtil.NGUIWhite
        self.label.effectColor = ItemTipFuncCell.outlineColor[data.btnStyle or 1]
    end
    self:UpdateGuideTarget()
    self:RegisterSnowManualRedTip()
end

function ItemTipFuncCell:UnRegisterSnowManualRedTip()
    if self.bg and RedTipProxy and RedTipProxy.Instance then
        RedTipProxy.Instance:UnRegisterUI(SnowManualRedTipId, self.bg.gameObject)
    end
end

function ItemTipFuncCell:RegisterSnowManualRedTip()
    if not self.data or self.data.type ~= SnowManualFuncType then
        return
    end
    local itemData = self.data.itemData
    if not itemData or not itemData.staticData or itemData.staticData.id ~= SnowManualItemId then
        return
    end
    RedTipProxy.Instance:RegisterUI(SnowManualRedTipId, self.bg.gameObject, self.bg.depth + 10)
end

function ItemTipFuncCell:AddQuestCallback(note)
    if not self.data or self.data.type ~= "GetTask" then
        return
    end
    local result = false
    local useItemID = self.data.itemData.staticData.id
    local itemQuestID = Table_UseItem[useItemID].UseEffect.id
    if itemQuestID then
        for k, v in pairs(note.data) do
            if v == itemQuestID then
                result = true
                break
            end
        end
    end
    local name
    if not result or name then

    end
end

function ItemTipFuncCell:UpdateGuideTarget()
    if not self.data or self.data.type ~= "Apply" then
        if self.data and self.data.type == "EmbedGem" then
            self.guideTarget = ClientGuide.TargetType.itemtip_embedgembutton
            self:RegisterGuideTarget(ClientGuide.TargetType.itemtip_embedgembutton, self.gameObject)
        end
    else
        self.guideTarget = ClientGuide.TargetType.itemtip_applybutton
        self:RegisterGuideTarget(ClientGuide.TargetType.itemtip_applybutton, self.gameObject)
    end
end

function ItemTipFuncCell:OnCellDestroy()
    self:UnRegisterSnowManualRedTip()
    ItemTipFuncCell.super.OnCellDestroy(self)
    if self.guideTarget then
        self:UnRegisterGuideTarget(self.guideTarget)
        self.guideTarget = nil
    end
end
