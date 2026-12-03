-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Prop/Special/EquipProps.txt

autoImport("Props")
EquipProps = class("EquipProps", Props)

function EquipProps:ctor()
    EquipProps.super.ctor(self)
    self.cacheEffect = nil
    self.wholeEffectCount = 0
    self.configs = UserProxy.Instance.creatureProps
end

function EquipProps:CreateByConfig(effects, factor)
    self:ResetCount()
    if not factor then
        factor = 1
    end
    self.cacheEffect = effects
    for k, v in pairs(self.cacheEffect) do
        self:SetValueByName(k, v * factor)
    end
end

function EquipProps:Multiply(factor)
    local p = nil
    for k, v in pairs(self.cacheEffect) do
        p = self:GetPropByName(k)
        if p then
            p.value = p.value * factor
        end
    end
end

function EquipProps:Add(equipProps, justSame)
    local selfP, otherP = nil
    if justSame then
        self:ResetCount()
    end
    for k, v in pairs(equipProps.cacheEffect) do
        otherP = equipProps:GetPropByName(k)
        selfP = self:GetPropByName(k)
        if otherP then
            if selfP then
                self:CountProp(k)
                selfP.value = selfP.value + otherP.value
            elseif not justSame then
                self:SetValueByName(k, otherP.value)
            end
        end
    end
end

function EquipProps:ResetCount()
    self.cacheWholeEffectName = {}
    self.wholeEffectCount = 0
end

function EquipProps:CountProp(name)
    if not self.cacheWholeEffectName[name] then
        self.cacheWholeEffectName[name] = name
        self.wholeEffectCount = self.wholeEffectCount + 1
    end
end

function EquipProps:SetValueByName(name, value)
    self:CountProp(name)
    EquipProps.super.SetValueByName(self, name, value)
end

function EquipProps:ToString(seperator, newLineChar, valueColorStr)
    local wholeEffectCount = self.wholeEffectCount
    local i = 0
    local prop = nil
    local sb = LuaStringBuilder.CreateAsTable()
    for k, v in pairs(self.cacheWholeEffectName) do
        i = i + 1
        prop = self[v]
        if prop then
            sb:Append(EquipProps.MakeStr(prop.propVO.displayName, seperator, prop:ValueToString(),
                valueColorStr))
            if i < wholeEffectCount then
                sb:Append(newLineChar or "\n")
            end
        end
    end
    local s = sb:ToString()
    sb:Destroy()
    return s
end

function EquipProps.MakeStr(displayName, separator, value, valueColorStr)
    local sb = LuaStringBuilder.CreateAsTable()
    sb:Append(displayName)
    if valueColorStr then
        sb:Append(string.format("[c][%s]", valueColorStr))
    end
    sb:Append(separator or ":")
    sb:Append(value)
    if valueColorStr then
        sb:Append("[-][/c]")
    end
    local s = sb:ToString()
    sb:Destroy()
    return s
end
