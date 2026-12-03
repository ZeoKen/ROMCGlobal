-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/PropUtil.txt

PropUtil = {}
PropUtil.CachedProps = {}

function PropUtil.FormatEffect(effect, factor, separator, valueColorStr)
    return EquipProps.MakeStr(GameConfig.EquipEffect[effect.name], separator, factor * effect.value,
        valueColorStr)
end

function PropUtil.FormatEffects(effects, factor, separator, newLineChar, valueColorStr)
    if not separator then
        separator = ":"
    end
    if not newLineChar then
        newLineChar = "\n"
    end
    local sb = LuaStringBuilder.CreateAsTable()
    for i = 1, #effects do
        sb:Append(PropUtil.FormatEffect(effects[i], factor, separator, valueColorStr))
        if i < #effects then
            sb:Append(newLineChar)
        end
    end
    local s = sb:GetCount() == 0 and ZhString.PropEffect_NoGrow or sb:ToString()
    sb:Destroy()
    return s
end

function PropUtil.FormatEffectsByProp(effects, same, separator, newLineChar, valueColorStr)
    local effect, props, propsLast = nil
    for i = 1, #effects do
        effect = effects[i]
        if 0 < effect.lv then
            props = PropUtil.GetProp(effect)
            if propsLast then
                propsLast:Add(props, same)
            else
                propsLast = props
            end
        end
    end
    return propsLast and propsLast:ToString(separator, newLineChar, valueColorStr)
end

function PropUtil.GetProp(effect)
    local res = PropUtil.CachedProps[effect.name]
    if not res then
        res = EquipProps.new()
        PropUtil.CachedProps[effect.name] = res
    end
    res:CreateByConfig(effect.effect, effect.lv)
    return res
end
