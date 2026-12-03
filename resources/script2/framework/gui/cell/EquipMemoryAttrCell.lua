-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/EquipMemoryAttrCell.txt

EquipMemoryAttrCell = class("EquipMemoryAttrCell", BaseCell)

function EquipMemoryAttrCell:Init()
    self.attrName = self:FindComponent("AttrName", UILabel)
    self.attrValue = self:FindComponent("AttrValue", UILabel)
    self.chooseSymbol = self:FindGO("ChooseSymbol"):GetComponent(UISprite)
    self.chooseSymbolBg = self:FindGO("ChooseSymbolBg")
    if self.chooseSymbolBg then
        self.chooseSymbolBg = self.chooseSymbolBg:GetComponent(UISprite)
    end
    self.colorSymbol = self:FindGO("ColorSymbol"):GetComponent(UISprite)
    self.bg = self.gameObject:GetComponent(UISprite)
    self:AddClickEvent(self.bg.gameObject,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
    self.sizeContainer = self:FindGO("Container"):GetComponent(UIWidget)
    self.lockSymbol = self:FindGO("LockSymbol")
    self:AddCellClickEvent()
end

function EquipMemoryAttrCell:SetData(data)
    self.data = data
    local level = 1
    self.attrValue.text = level
    local attrId = data.id
    local attrConfig = Game.ItemMemoryEffect[attrId]
    if attrConfig then
        local descStr = ""
        local staticId = attrConfig.level and attrConfig.level[level]
        local staticData = staticId and Table_ItemMemoryEffect[staticId]
        if staticData then
            local targetStage = self.data and self.data.excess_lv or 0
            local buffIds = staticData.BuffID or {}
            local waxBuffIds = staticData.WaxBuffID or {}
            local excessWaxBuffIds = staticData.ExcessWaxBuffID or {}
            local isSpecialAttr
            if buffIds then
                if type(buffIds) ~= "table" or next(buffIds) ~= nil then
                    isSpecialAttr = false
                else
                    isSpecialAttr = waxBuffIds
                        and type(waxBuffIds) == "table"
                        and next(waxBuffIds) ~= nil
                end
            else
                isSpecialAttr = waxBuffIds
                    and type(waxBuffIds) == "table"
                    and next(waxBuffIds) ~= nil
            end
            if isSpecialAttr then
                local waxDescKey = staticData.WaxDesc or ""
                local baseDesc = OverSea.LangManager.Instance():GetLangByKey(waxDescKey)
                    or waxDescKey
                if 0 < targetStage then
                    local function getExcessWaxBuffDesc(excessWaxBuffIds, stageIndex)
                        if not excessWaxBuffIds then
                            return nil
                        end
                        local targetBuffIds = nil
                        if type(excessWaxBuffIds) == "table" then
                            if excessWaxBuffIds[stageIndex] == nil then
                                if excessWaxBuffIds[0] == nil then
                                    targetBuffIds = excessWaxBuffIds[1]
                                else
                                    targetBuffIds = excessWaxBuffIds[0]
                                end
                            else
                                targetBuffIds = excessWaxBuffIds[stageIndex]
                            end
                        end
                        local buffId = nil
                        if type(targetBuffIds) == "table" then
                            local result = next(targetBuffIds)
                            buffId = result and targetBuffIds[next(targetBuffIds)]
                        else
                            buffId = targetBuffIds
                        end
                        local buffData = buffId and Table_Buffer[buffId]
                        local desc = buffData
                            and buffData.Dsc
                            and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                        if type(desc) == "string" then
                            desc = string.gsub(desc, "%[AttrValue%]", "")
                        end
                        return desc
                    end

                    local excessDesc = getExcessWaxBuffDesc(excessWaxBuffIds, targetStage)
                    if not excessDesc or excessDesc == "" then
                        descStr = baseDesc
                    else
                        descStr = baseDesc .. "\n" .. excessDesc
                    end
                else
                    descStr = baseDesc
                end
            else
                local buffId = nil
                if type(buffIds) == "table" then
                    if buffIds[0] or not (0 < #buffIds) then
                        local maxKey = nil
                        for k, _ in pairs(buffIds) do
                            if type(k) == "number" and k <= targetStage then
                                if not maxKey or maxKey < k then
                                    maxKey = k
                                end
                            end
                        end
                        local targetBuffId = maxKey ~= nil and buffIds[maxKey]
                            or buffIds[0]
                            or buffIds[1]
                        if type(targetBuffId) == "table" then
                            local result = next(targetBuffId)
                            buffId = result and targetBuffId[next(targetBuffId)]
                        else
                            buffId = targetBuffId
                        end
                    else
                        buffId = buffIds[1]
                    end
                end
                local buffData = buffId and Table_Buffer[buffId]
                local dsc = buffData
                    and buffData.Dsc
                    and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                if type(dsc) == "string" then
                    dsc = string.gsub(dsc, "%[AttrValue%]", "")
                end
                local fallbackWaxDesc = staticData and staticData.WaxDesc or ""
                if dsc then
                    descStr = dsc
                else
                    local langByKey = OverSea.LangManager.Instance():GetLangByKey(fallbackWaxDesc)
                    descStr = langByKey or fallbackWaxDesc
                end
            end
        end
        self.attrName.text = descStr
        local color = attrConfig.Color or "attack"
        local _iconName = GameConfig.EquipMemory.AttrTypeIcon
            and GameConfig.EquipMemory.AttrTypeIcon[color].Icon
        self.colorSymbol.spriteName = _iconName
        local height = self.attrName.printedSize.y
        self.bg.height = height + 8
        self.chooseSymbol.height = height + 18
        self.sizeContainer.height = height + 18
        self.lockSymbol:SetActive(false)
        self.colorSymbol.gameObject:SetActive(true)
        self.colorSymbol:MakePixelPerfect()
    else
        if data.unlockLv then
            local formatStr = data.unlockTip or ZhString.EquipMemory_AttrResetUnlockTip
            self.attrName.text = string.format(formatStr, data.unlockLv)
        else
            self.attrName.text = data.text or ""
        end
        self.bg.height = 30
        self.chooseSymbol.height = 40
        self.sizeContainer.height = 40
        self.lockSymbol:SetActive(true)
        self.colorSymbol.gameObject:SetActive(false)
    end
    if self.chooseSymbolBg then
        self.chooseSymbolBg:ResetAndUpdateAnchors()
    end
end

function EquipMemoryAttrCell:SetChoose(bool)
    self.chooseSymbol.gameObject:SetActive(bool)
end

function EquipMemoryAttrCell:SetEnable(bool)
    self.bg.alpha = bool and 1 or 0.6
end

EquipMemoryAttrCellType2 = class("EquipMemoryAttrCellType2", EquipMemoryAttrCell)

function EquipMemoryAttrCellType2:SetData(data)
    self.data = data
    local level = 1
    self.attrValue.text = level
    local attrId = data.id
    local attrConfig = Game.ItemMemoryEffect[attrId]
    if attrConfig then
        local descStr = ""
        local staticId = attrConfig.level and attrConfig.level[level]
        local staticData = staticId and Table_ItemMemoryEffect[staticId]
        if staticData then
            local targetStage = self.data and self.data.excess_lv or 0
            local buffIds = staticData.BuffID or {}
            local waxBuffIds = staticData.WaxBuffID or {}
            local excessWaxBuffIds = staticData.ExcessWaxBuffID or {}
            local isSpecialAttr
            if buffIds then
                if type(buffIds) ~= "table" or next(buffIds) ~= nil then
                    isSpecialAttr = false
                else
                    isSpecialAttr = waxBuffIds
                        and type(waxBuffIds) == "table"
                        and next(waxBuffIds) ~= nil
                end
            else
                isSpecialAttr = waxBuffIds
                    and type(waxBuffIds) == "table"
                    and next(waxBuffIds) ~= nil
            end
            if isSpecialAttr then
                local waxDescKey = staticData.WaxDesc or ""
                local baseDesc = OverSea.LangManager.Instance():GetLangByKey(waxDescKey)
                    or waxDescKey
                if 0 < targetStage then
                    local function getExcessWaxBuffDesc(excessWaxBuffIds, stageIndex)
                        if not excessWaxBuffIds then
                            return nil
                        end
                        local targetBuffIds = nil
                        if type(excessWaxBuffIds) == "table" then
                            if excessWaxBuffIds[stageIndex] == nil then
                                if excessWaxBuffIds[0] == nil then
                                    targetBuffIds = excessWaxBuffIds[1]
                                else
                                    targetBuffIds = excessWaxBuffIds[0]
                                end
                            else
                                targetBuffIds = excessWaxBuffIds[stageIndex]
                            end
                        end
                        local buffId = nil
                        if type(targetBuffIds) == "table" then
                            local result = next(targetBuffIds)
                            buffId = result and targetBuffIds[next(targetBuffIds)]
                        else
                            buffId = targetBuffIds
                        end
                        local buffData = buffId and Table_Buffer[buffId]
                        local desc = buffData
                            and buffData.Dsc
                            and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                        if type(desc) == "string" then
                            desc = string.gsub(desc, "%[AttrValue%]", "")
                        end
                        return desc
                    end

                    local excessDesc = getExcessWaxBuffDesc(excessWaxBuffIds, targetStage)
                    if not excessDesc or excessDesc == "" then
                        descStr = baseDesc
                    else
                        descStr = baseDesc .. "\n" .. excessDesc
                    end
                else
                    descStr = baseDesc
                end
            else
                local buffId = nil
                if type(buffIds) == "table" then
                    if buffIds[0] or not (0 < #buffIds) then
                        local maxKey = nil
                        for k, _ in pairs(buffIds) do
                            if type(k) == "number" and k <= targetStage then
                                if not maxKey or maxKey < k then
                                    maxKey = k
                                end
                            end
                        end
                        local targetBuffId = maxKey ~= nil and buffIds[maxKey]
                            or buffIds[0]
                            or buffIds[1]
                        if type(targetBuffId) == "table" then
                            local result = next(targetBuffId)
                            buffId = result and targetBuffId[next(targetBuffId)]
                        else
                            buffId = targetBuffId
                        end
                    else
                        buffId = buffIds[1]
                    end
                end
                local buffData = buffId and Table_Buffer[buffId]
                local dsc = buffData
                    and buffData.Dsc
                    and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                if type(dsc) == "string" then
                    dsc = string.gsub(dsc, "%[AttrValue%]", "")
                end
                local fallbackWaxDesc = staticData and staticData.WaxDesc or ""
                if dsc then
                    descStr = dsc
                else
                    local langByKey = OverSea.LangManager.Instance():GetLangByKey(fallbackWaxDesc)
                    descStr = langByKey or fallbackWaxDesc
                end
            end
        end
        self.attrName.text = descStr
        local color = attrConfig.Color or "red"
        local _iconName = GameConfig.EquipMemory.AttrTypeIcon
            and GameConfig.EquipMemory.AttrTypeIcon[color].Icon
        self.colorSymbol.spriteName = _iconName .. "s"
        local height = self.attrName.printedSize.y
        self.bg.height = height + 20
        self.chooseSymbol.height = height + 25
        self.lockSymbol:SetActive(false)
        self.colorSymbol.gameObject:SetActive(true)
        self.colorSymbol:MakePixelPerfect()
    else
        local formatStr = data.unlockTip or ZhString.EquipMemory_AttrResetUnlockTip
        self.attrName.text = string.format(formatStr, data.unlockLv)
        self.bg.height = 46
        self.chooseSymbol.height = 51
        self.lockSymbol:SetActive(true)
        self.colorSymbol.gameObject:SetActive(false)
    end
    if self.chooseSymbolBg then
        self.chooseSymbolBg:UpdateAnchors()
    end
end

EquipMemoryAttrCellType3 = class("EquipMemoryAttrCellType3", EquipMemoryAttrCell)

function EquipMemoryAttrCellType3:SetData(data)
    self.data = data
    local level = data.level or 1
    self.attrValue.text = level
    local attrId = data.id
    local descStr = ""
    local attrInfoAgg = nil
    local maxExcessLevel = 0
    local stages = data.stages
    if stages then
        for excess_level, _ in pairs(stages) do
            if maxExcessLevel < excess_level then
                maxExcessLevel = excess_level
            end
        end
        attrInfoAgg = ItemUtil.BuildMemoryEffectAggregate(attrId, stages)
    end
    local attrInfo = attrInfoAgg or ItemUtil.GetMemoryEffectInfo(attrId, maxExcessLevel)
    if attrInfo then
        local _formatStr = attrInfo[1] and attrInfo[1].FormatStr or attrInfo.FormatStr
        local _valueList = attrInfo[1] and attrInfo[1].AttrValue or attrInfo.AttrValue
        local isAggregate = attrInfoAgg ~= nil
        local multiplier = isAggregate and 1 or level or 1
        if _formatStr and _valueList then
            for m in _formatStr:gmatch("[AttrValue]") do
                local _replaceValue = table.remove(_valueList, 1)
                if _replaceValue then
                    local numVal = tonumber(_replaceValue) or 0
                    _formatStr = _formatStr:gsub("%[.-]", numVal * multiplier, 1)
                end
            end
            descStr = descStr .. _formatStr
        end
    else
        redlog("no effect info")
    end
    local attrConfig = Game.ItemMemoryEffect[attrId]
    if attrConfig then
        if 3 < level then
            level = 3
        end
        local staticId = attrConfig.level and attrConfig.level[level]
        local staticData = staticId and Table_ItemMemoryEffect[staticId]
        if staticData then
            local waxBuffId = staticData.WaxBuffID
            if waxBuffId and 0 < #waxBuffId then
                for i = 1, #waxBuffId do
                    local buffData = Table_Buffer[ waxBuffId[i] ]
                    if buffData and buffData.BuffEffect and not buffData.BuffEffect.NoShow then
                        local dscKey = buffData and buffData.Dsc
                        local dsc = dscKey
                            and (OverSea.LangManager.Instance():GetLangByKey(dscKey) or dscKey)
                        if dsc and dsc ~= "" then
                            if descStr ~= "" then
                                descStr = descStr .. "\n"
                            end
                            descStr = descStr .. dsc
                        end
                    end
                end
            end
        end
        local color = attrConfig.Color or "red"
        local _iconName = GameConfig.EquipMemory.AttrTypeIcon
            and GameConfig.EquipMemory.AttrTypeIcon[color].Icon
        self.colorSymbol.spriteName = _iconName .. "s"
        self.colorSymbol:MakePixelPerfect()
    end
    if descStr ~= "" then
        self.attrName.text = descStr
    end
    local height = self.attrName.printedSize.y
    self.bg.height = height + 30
    if self.chooseSymbolBg then
        self.chooseSymbolBg:UpdateAnchors()
    end
end

EquipMemoryAttrCellType5 = class("EquipMemoryAttrCellType5", EquipMemoryAttrCell)

function EquipMemoryAttrCellType5:Init()
    EquipMemoryAttrCellType5.super.Init(self)
    self.waxName = self:FindComponent("WaxName", UILabel)
end

function EquipMemoryAttrCellType5:SetData(data)
    self.data = data
    local level = data.level or 1
    self.attrValue.text = level
    local attrId = data.id
    local descStr = ""
    local attrConfig = Game.ItemMemoryEffect[attrId]
    if attrConfig then
        if 3 < level then
            level = 3
        end
        local staticId = attrConfig.level and attrConfig.level[level]
        local staticData = staticId and Table_ItemMemoryEffect[staticId]
        if staticData then
            local waxBuffId = staticData.WaxBuffID
            if waxBuffId and 0 < #waxBuffId then
                self.waxName.text = OverSea.LangManager.Instance():GetLangByKey(staticData.PreviewDesc)
                    .. string.format("(%d/%d)", level, 3)
                for i = 1, #waxBuffId do
                    local buffData = Table_Buffer[ waxBuffId[i] ]
                    if buffData and buffData.BuffEffect and not buffData.BuffEffect.NoShow then
                        local dscKey = buffData and buffData.Dsc
                        local dsc = dscKey
                            and (OverSea.LangManager.Instance():GetLangByKey(dscKey) or dscKey)
                        if dsc and dsc ~= "" then
                            if descStr ~= "" then
                                descStr = descStr .. "\n"
                            end
                            descStr = descStr .. dsc
                        end
                    end
                end
            end
            local stages = data.stages
            local hasExcess = false
            local excessCount = 0
            local maxExcessLevel = 0
            if stages then
                for excess_level, count in pairs(stages) do
                    if 0 < excess_level then
                        hasExcess = true
                        excessCount = excessCount + count
                        if maxExcessLevel < excess_level then
                            maxExcessLevel = excess_level
                        end
                    end
                end
            end
            if hasExcess then
                local excessLevel = 3 < excessCount and 3 or excessCount
                local excessStaticId = attrConfig.level and attrConfig.level[excessLevel]
                local excessStaticData = excessStaticId and Table_ItemMemoryEffect[excessStaticId]
                local targetExcessWaxBuffIds = excessStaticData and excessStaticData.ExcessWaxBuffID
                    or {}
                if targetExcessWaxBuffIds then
                    if type(targetExcessWaxBuffIds) == "table" then
                        if next(targetExcessWaxBuffIds) ~= nil then
                            local function getExcessWaxBuffDesc(excessWaxBuffIds)
                                if not excessWaxBuffIds then
                                    return nil
                                end
                                local buffId = nil
                                if type(excessWaxBuffIds) == "table" then
                                    local targetBuffId = excessWaxBuffIds[maxExcessLevel]
                                        or excessWaxBuffIds[1]
                                        or excessWaxBuffIds[0]
                                    if type(targetBuffId) == "table" then
                                        buffId = targetBuffId[1]
                                    else
                                        buffId = targetBuffId
                                    end
                                end
                                local buffData = buffId and Table_Buffer[buffId]
                                local desc = buffData
                                    and buffData.Dsc
                                    and OverSea.LangManager.Instance():GetLangByKey(buffData.Dsc)
                                if type(desc) == "string" then
                                    desc = string.gsub(desc, "%[AttrValue%]", "")
                                end
                                return desc
                            end

                            local excessDesc = getExcessWaxBuffDesc(targetExcessWaxBuffIds)
                            if excessDesc then
                                if excessDesc ~= "" then
                                    if descStr ~= "" then
                                        descStr = descStr .. "\n"
                                    end
                                    descStr = descStr .. excessDesc
                                end
                            end
                        end
                    end
                end
            end
        end
        local color = attrConfig.Color or "red"
        local _iconName = GameConfig.EquipMemory.AttrTypeIcon
            and GameConfig.EquipMemory.AttrTypeIcon[color].Icon
        self.colorSymbol.spriteName = _iconName .. "s"
        self.colorSymbol:MakePixelPerfect()
    end
    if descStr ~= "" then
        self.attrName.text = descStr
    end
    local height = self.attrName.printedSize.y
    self.bg.height = height + 60
    if self.chooseSymbolBg then
        self.chooseSymbolBg:UpdateAnchors()
    end
end
