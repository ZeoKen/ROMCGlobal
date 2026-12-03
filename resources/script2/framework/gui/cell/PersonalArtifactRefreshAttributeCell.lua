-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PersonalArtifactRefreshAttributeCell.txt

PersonalArtifactRefreshAttributeCell = class("PersonalArtifactRefreshAttributeCell", CoreView)
local str = "＋"
local num = 352
local ins, tickManager, strfmt, abs, round, epsilon = nil
local num2 = 0.6
local num3 = 0.2
local valueJumpDuration = 0.2
local num4 = 32
local UniqueDescPadding = 12

local function _getValueText(value, isPercent)
    local format = isPercent and "%s%%" or "%s"
    if not isPercent then
        return strfmt(format, round(value * 100) / 100)
    end
    local num = value * 100
    if num then
        value = num
    end
    return strfmt(format, round(value * 100) / 100)
end

local New = LuaColor.New(0.2549019607843137, 0.2549019607843137, 0.2549019607843137)
local unavailableUniqueDescColor = LuaColor.New(0.7333333333333333, 0.7333333333333333,
    0.7333333333333333)

function PersonalArtifactRefreshAttributeCell:ctor(obj)
    if not ins then
        ins = PersonalArtifactProxy.Instance
        tickManager = TimeTickManager.Me()
        strfmt = string.format
        abs = math.abs
        round = math.round
        epsilon = math.Epsilon
    end
    PersonalArtifactRefreshAttributeCell.super.ctor(self, obj)
    self:Init()
end

function PersonalArtifactRefreshAttributeCell:Init()
    self.bg = self:FindComponent("Bg", UISprite)
    self.cellWidget = self.gameObject:GetComponent(UIWidget)
    self.indexLab = self:FindComponent("IndexLab", UILabel)
    self.drag = self.gameObject:GetComponent(UIDragScrollView)
    self.label = self:FindComponent("Name", UILabel)
    self.attrLab = self:FindComponent("AttrLab", UILabel)
    self.valueLabel = self:FindComponent("Value", UILabel)
    self.indicator = self:FindComponent("Indicator", UISprite)
    self.infoBtn = self:FindGO("Info")
    self.uniqueDesc = self:FindComponent("UniqueDesc", UILabel)
    if self.uniqueDesc then
        self.uniqueDesc.overflowMethod = 3
    end
    self.sliderParent = self:FindComponent("SliderBg", UISprite)
    self.foreSlider = self:FindComponent("ForeSlider", UISlider)
    self.foreSliderSp = self:FindComponent("ForeSlider", UISprite)
    self.backSlider = self:FindComponent("BackSlider", UISlider)
    self.backSliderSp = self:FindComponent("BackSlider", UISprite)
    self.conditionIndicatorTrans = self:FindGO("ConditionIndicator").transform
    self.effContainer = self:FindGO("EffectContainer")
    self:AddGameObjectComp()
    self:AddClickEvent(self.infoBtn,
        function()
            if self.data then
                MsgManager.FloatMsg(nil,
                    string.format(ZhString.PersonalArtifact_UniqueEffectFormatTip,
                        self.data.personalArtifactData.percentage))
                return
            else
                return
            end
        end)
    UIUtil.HandleDragScrollForObj(self.infoBtn, self.drag)
end

function PersonalArtifactRefreshAttributeCell:SetData(data)
    tickManager:ClearTick(self)
    self.data = data
    if not data then
        LogUtility.Error("Cannot get data")
        return
    end
    local isUniqueEffect = data.isUniqueEffect == true
    self.sliderParent.gameObject:SetActive(not isUniqueEffect)
    self:UpdateCompareResult()
    self.label.gameObject:SetActive(not isUniqueEffect)
    self.attrLab.gameObject:SetActive(not isUniqueEffect)
    self.uniqueDesc.gameObject:SetActive(isUniqueEffect)
    self.infoBtn:SetActive(isUniqueEffect)
    if isUniqueEffect then
        local personalArtifactData = data.personalArtifactData
        local sb = LuaStringBuilder.CreateAsTable()
        local UniqueEffect = personalArtifactData.staticComposeData.UniqueEffect
        local isAvailable = personalArtifactData:IsUniqueEffectAvailable()
        for i = 1, #UniqueEffect do
            sb:Append(OverSea.LangManager.Instance():GetLangByKey(Table_Buffer[ UniqueEffect[i] ].Dsc))
            if i < #UniqueEffect then
                sb:Append("\n")
            end
        end
        self.uniqueDesc.text = strfmt("%s", sb:ToString())
        self.uniqueDesc.color = isAvailable and New or unavailableUniqueDescColor
        sb:Destroy()
        self:Hide(self.indexLab)
    else
        local value = ins
        local GetStaticAttrDataByIdAndValue = value.GetStaticAttrDataByIdAndValue
        local id = self.data.id
        local sAttrData = GetStaticAttrDataByIdAndValue(value, id, self.data.value or 0)
        if not sAttrData then
            LogUtility.WarningFormat("Cannot find StaticAttrData by id = {0} and value = {1}",
                self.data.id, self.data.value)
            return
        end
        self.isPercent, self.max, self.desc = 0 < sAttrData.IsPercent, sAttrData.AttrMax, string.split(OverSea.LangManager.Instance():GetLangByKey(sAttrData.Dsc),
            str)[1]
        self:UpdateMainLabel()
        self.conditionIndicatorTrans.localPosition = LuaGeometry.GetTempVector3(num
            * self:GetRealPercentage() - num / 2)
        self:UpdateForeSlider()
        self:Show(self.indexLab)
        self.indexLab.text = StringUtil.IntToRoman(data.index)
    end
    self:UpdateCellHeight()
    self:SetAlpha()
end

function PersonalArtifactRefreshAttributeCell:UpdateCellHeight()
    local height = num4
    if self.data and self.data.isUniqueEffect == true and self.uniqueDesc then
        height = math.max(height, self.uniqueDesc.printedSize.y + UniqueDescPadding)
    end
    if self.cellWidget then
        self.cellWidget.height = height
    end
    if self.bg then
        self.bg.height = height
    end
end

function PersonalArtifactRefreshAttributeCell:SetAlpha()
    local alpha = self.data.fake and 0.3 or 1
    self.label.alpha = alpha
    self.sliderParent.alpha = alpha
    self.attrLab.alpha = alpha
end

function PersonalArtifactRefreshAttributeCell:UpdateMainLabel(v)
    if not v then
        v = self.data and self.data.value
    end
    if not v then
        LogUtility.Warning("PersonalArtifactRefreshAttributeCell: update main label failed.")
        self.label.text = ""
        self.attrLab.text = ""
        return
    end
    self.label.text = self.desc or ""
    if self.max then
        self.attrLab.text = _getValueText(PersonalArtifactProxy.GetRealValue(v), self.isPercent)
            .. "/" .. _getValueText(self.max, self.isPercent)
        return
    end
    self.attrLab.text = ""
end

function PersonalArtifactRefreshAttributeCell:UpdateValueLabel(v, flag)
    if not v or flag == nil then
        self.valueLabel.text = ""
        return
    end
    local _, valueColor = ColorUtil.TryParseHexString(flag and "EA5654FF" or "397FC3FF")
    self.valueLabel.color = valueColor
    self.valueLabel.text = strfmt(flag and "+%s" or "-%s",
        _getValueText(PersonalArtifactProxy.GetRealValue(v), self.isPercent))
end

function PersonalArtifactRefreshAttributeCell:UpdateForeSlider(v)
    if not v then
        if self.data then
            local value = self.data.value
            v = value or 0
        else
            v = 0
        end
    end
    local realV = PersonalArtifactProxy.GetRealValue(v)
    if not self.max or self.max == 0 then
        return
    end
    local ratio = realV / self.max
    local _, valueColor = ColorUtil.TryParseHexString(0.8 <= ratio + epsilon and "A3F46D"
        or "F4D86D")
    self.foreSliderSp.color = valueColor
    self.foreSlider.value = ratio
end

function PersonalArtifactRefreshAttributeCell:UpdateBackSlider(v, flag)
    if not v or flag == nil then
        self.backSlider.value = 0
        return
    end
    local _, backSliderColor = ColorUtil.TryParseHexString(flag and "FBC6DEFF" or "C6DDFBFF")
    self.backSliderSp.color = backSliderColor
    if not self.max or self.max == 0 then
        return
    end
    local ratio = PersonalArtifactProxy.GetRealValue(v) / self.max
    if flag then
        self.backSlider.value = ratio
    else
        self.backSlider.value = self.foreSlider.value
        self.foreSlider.value = ratio
    end
end

function PersonalArtifactRefreshAttributeCell:UpdateCompareResult(curValue, targetValue)
    if curValue then
        self:UpdateMainLabel(curValue)
        self:UpdateForeSlider(curValue)
    end
    local flag = curValue and targetValue and 0 < targetValue - curValue
    if curValue == targetValue then
        flag = nil
    end
    local hasFlag = flag ~= nil
    self.indicator.gameObject:SetActive(hasFlag)
    self.backSlider.gameObject:SetActive(hasFlag)
    if not hasFlag then
        return
    end
    self.indicator.spriteName = strfmt("magicbox_icon_boli%s", flag and "up" or "down")
    self:UpdateValueLabel(abs(targetValue - curValue), flag)
    self:UpdateBackSlider(targetValue, flag)
end

function PersonalArtifactRefreshAttributeCell:GetRealPercentage()
    return (self.data and self.data.percentage or 0) / 100
end

function PersonalArtifactRefreshAttributeCell:TryCompareAttributes(candidateAttrs)
    if not self.data or self.data.isUniqueEffect then
        return
    end
    local candidateValue = nil
    if not self.data or type(candidateAttrs) ~= "table" then
        self:UpdateCompareResult(self.data.value, candidateValue)
        return
    end
    for i = 1, #candidateAttrs do
        if self.data.id == candidateAttrs[i].id then
            candidateValue = candidateAttrs[i].value
            break
        end
    end
    self:UpdateCompareResult(self.data.value, candidateValue)
end

function PersonalArtifactRefreshAttributeCell:TryShowRefreshAnim(cachedAttrMap, onFinished,
    onFinishedArg)
    local data = self.data
    if not data or data.isUniqueEffect or type(cachedAttrMap) ~= "table" then
        return
    end
    local cachedValue = cachedAttrMap[data.id]
    if not cachedValue or cachedValue == data.value then
        onFinished(onFinishedArg)
    else
        self:UpdateCompareResult(cachedValue, data.value)
        self.animValue, self.animDelta, self.animInterval = cachedValue, data.value - cachedValue, 0.033
        self.animOnFinished, self.animOnFinishedArg, self.exValueRemained = onFinished, onFinishedArg, 0
        tickManager:CreateTick(0, self.animInterval * 1000, self._RefreshAnimUpdate, self, 1, true)
    end
end

function PersonalArtifactRefreshAttributeCell:_RefreshAnimUpdate(interval)
    self.animValue = self.animValue + self.animDelta * interval / num2
    local valueRemained = self.data.value - self.animValue
    if self.exValueRemained == 0 or not (valueRemained * self.exValueRemained <= 0) then
        self.exValueRemained = valueRemained
        self:UpdateCompareResult(self.animValue, self.data.value)
    else
        self:UpdateCompareResult(self.data.value)
        self.indicator.gameObject:SetActive(true)
        self:UpdateValueLabel(0, 0 < self.animDelta)
        tickManager:ClearTick(self, 1)
        tickManager:CreateOnceDelayTick(num3 * 1000,
            function(self)
                if not self then
                    return
                end
                if self.indicator then
                    self.indicator.gameObject:SetActive(false)
                end
                if self.animOnFinished then
                    self.animOnFinished(self.animOnFinishedArg)
                end
            end,
            self, 2)
    end
    self:UpdateValueLabel()
end

function PersonalArtifactRefreshAttributeCell:OnDestroy()
    tickManager:ClearTick(self)
end
