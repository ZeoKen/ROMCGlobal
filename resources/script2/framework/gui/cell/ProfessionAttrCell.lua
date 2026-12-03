-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ProfessionAttrCell.txt

BaseCell = autoImport("BaseCell")
ProfessionAttrCell = class("ProfessionAttrCell", BaseCell)

function ProfessionAttrCell:Init()
    self:FindObjs()
end

function ProfessionAttrCell:FindObjs()
    self.attrName = self:FindGO("AttrName"):GetComponent(UILabel)
    self.attrNum = self:FindGO("AttrNum"):GetComponent(UILabel)
    self.dotLine = self:FindGO("DotLine")
end

function ProfessionAttrCell:SetData(data, props)
    self.dotLine:SetActive(self.indexInList ~= 1)
    self.data = data
    local total, value, name, icon = nil
    local addPointAttr = ""
    local lastTotal = 0
    if data ~= nil and data.name ~= nil and data.value ~= nil then
        value = data.value
        name = data.name
    end
    local propVO = data.prop and data.prop.propVO
    local per = props:GetPropByName(propVO.name .. "Per")
    if per then
        local value2 = per:GetValue()
        per = value2 or nil
    else
        per = nil
    end
    local maxPer = props:GetPropByName("Max" .. propVO.name .. "Per")
    if maxPer then
        local value2 = maxPer:GetValue()
        maxPer = value2 or nil
    else
        maxPer = nil
    end
    local maxPropValue = props:GetPropByName("Max" .. propVO.name)
    if maxPropValue then
        local value2 = maxPropValue:GetValue()
        maxPropValue = value2 or 0
    else
        maxPropValue = 0
    end
    if not per then
        per = 0
    end
    if maxPer then

    end
    if propVO.name == "Sp" or propVO.name == "Hp" then
        addPointAttr = data.maxAddData or nil
    else
        addPointAttr = data.addData or nil
    end
    if CommonFun.checkIsNoNeedPercent(propVO.name) then
        total = data.prop:GetValue()
    else
        total = data.prop:GetValue() * (1 + per)
    end
    if propVO.name == "Sp" or propVO.name == "Hp" then

    end
    if not addPointAttr or addPointAttr == 0 then
        addPointAttr = ""
    elseif propVO.IsClientPercent then
        if math.floor(addPointAttr * 1000) == 0 then
            addPointAttr = ""
        else
            local formatStr = "  [c][FF8A29FF]%s%%[-][/c]"
            if 0 < addPointAttr then
                formatStr = "  [c][FF8A29FF]+%s%%[-][/c]"
            end
            addPointAttr = string.format(formatStr, math.floor(addPointAttr * 1000) / 10)
        end
    elseif math.floor(addPointAttr) == 0 then
        addPointAttr = ""
    else
        local formatStr = "  [c][FF8A29ff]%s[-][/c]"
        if 0 < addPointAttr then
            formatStr = "  [c][FF8A29ff]+%s[-][/c]"
        end
        addPointAttr = string.format(formatStr, math.floor(addPointAttr))
    end
    if propVO.IsClientPercent then
        local tmp = math.floor(total * 1000) / 10
        total = tmp .. "%"
    else
        total = math.floor(total)
    end
    if propVO.name == "Sp" or propVO.name == "Hp" then
        maxPropValue = math.floor(maxPropValue)
        value = total .. "/" .. maxPropValue .. addPointAttr
        name = propVO.name
    else
        value = total .. addPointAttr
        name = propVO.displayName
    end
    if self.checkBoxCt then
        if propVO.name == "SaveHp" or propVO.name == "SaveSp" then
            self:Show(self.checkBoxCt)
            self:PassEvent(InfomationPage.CheckHasSelected, self)
        else
            self:Hide(self.checkBoxCt)
        end
    end
    if propVO.name == "SlimHeight" then
        local _, scaleY = Game.Myself:GetScaleWithFixHW()
        value = math.floor(scaleY * 100) .. "%"
        if 1 < scaleY then
            value = ZhString.Charactor_SlimHeightDes_L .. value
        elseif scaleY == 1 then
            value = ZhString.Charactor_SlimDes_Nomal .. value
        else
            value = ZhString.Charactor_SlimHeightDes_S .. value
        end
    end
    if propVO.name ~= "SlimWeight" then
        self.attrName.text = name
        self.attrNum.text = value
        return
    end
    do
        local scaleX = Game.Myself:GetScaleWithFixHW()
        value = math.floor(scaleX * 100) .. "%"
        if 1 < scaleX then
            value = ZhString.Charactor_SlimWeightDes_L .. value
        elseif scaleX == 1 then
            value = ZhString.Charactor_SlimDes_Nomal .. value
        else
            value = ZhString.Charactor_SlimWeightDes_S .. value
        end
        self.attrName.text = name
        self.attrNum.text = value
    end
end
