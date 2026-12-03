-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Map/PlotStroy/PlotStoryTimeLineWrapper.txt

PlotStoryTimeLineWrapper = class("PlotStoryTimeLineWrapper")
local getmetatable2 = getmetatable

function PlotStoryTimeLineWrapper.parse(param_keys, param_values, reference_param)
    local param = {}
    if param_keys.Count == param_values.Count then
        local maxCnt = param_keys.Count - 1
        local k, v = nil
        for m = 0, maxCnt do
            k = param_keys:getItem(m)
            v = param_values[m]
            if type(v) ~= "userdata" or getmetatable2(v).__typename ~= "List`1" then
                param[k] = v
            else
                local list2table = {}
                for i = 1, v.Count do
                    local item = v:getItem(i - 1)
                    if type(item) == "userdata" then
                        local data = {}
                        data.key = item.key
                        data.value = tonumber(item.value) or item.value
                        list2table[i] = data
                    else
                        list2table[i] = item
                    end
                end
                param[k] = list2table
            end
        end
    end
    local refParam = {}
    if not reference_param then
        param._refParam = refParam
        return param
    end
    do
        local refCnt = reference_param.Count - 1
        for m = 0, refCnt do
            TableUtility.ArrayPushBack(refParam, reference_param:getItem(m))
        end
        param._refParam = refParam
    end
    return param
end

function PlotStoryTimeLineWrapper.ProcessStartCMD(pqtl_id, timeline_param_keys,
    timeline_param_values)
    local param = PlotStoryTimeLineWrapper.parse(timeline_param_keys, timeline_param_values)
    if param then
        Game.PlotStoryManager:CSNotify_PQTLP_Start(pqtl_id, param)
    end
end

function PlotStoryTimeLineWrapper.ProcessCMD(pqtl_id, caster, trigger_type, action_type, param_keys,
    param_values, need_result, reference_param, simple_blend_info, ff_pct, ff_time)
    local pstls = Game.PlotStoryManager:Get_PQTLP(pqtl_id)
    if not pstls then
        return
    end
    local param = PlotStoryTimeLineWrapper.parse(param_keys, param_values, reference_param)
    if param then
        pstls:AddStep(caster, trigger_type, action_type, param, need_result, simple_blend_info,
            ff_pct, ff_time)
    end
end

function PlotStoryTimeLineWrapper.ProcessPreloadCMD(pqtl_id, caster, trigger_type, action_type,
    param_keys, param_values, reference_param)
    local pstls = Game.PlotStoryManager:Get_PQTLP(pqtl_id)
    if not pstls then
        return
    end
    local param = PlotStoryTimeLineWrapper.parse(param_keys, param_values, reference_param)
    if param then
        pstls:ProcessPreload(caster, trigger_type, action_type, param)
    end
end

function PlotStoryTimeLineWrapper.ProcessCurveCMD(pqtl_id, caster, curvePos, targetType)
    local pstls = Game.PlotStoryManager:Get_PQTLP(pqtl_id)
    if pstls then
        pstls:UpdateCurvePos(caster, curvePos, targetType)
        return
    else
        return
    end
end

function PlotStoryTimeLineWrapper.ProcessGetExtraParamCMD(pqtl_id, caster, key)
    local pstls = Game.PlotStoryManager:Get_PQTLP(pqtl_id)
    if pstls then
        return pstls:GetExtraParam(key)
    else
        return
    end
end

function PlotStoryTimeLineWrapper.QuickFinishCMD(pqtl_id, cmds)
    local pstls = Game.PlotStoryManager:Get_PQTLP(pqtl_id)
    if pstls then
        return
    else
        return
    end
end

function PlotStoryTimeLineWrapper.ResetLocalEditorGame()

end

return PlotStoryTimeLineWrapper
