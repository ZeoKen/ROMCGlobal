-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/AstrolabeProxy.txt

AstrolabeProxy = class("AstrolabeProxy", pm.Proxy)
AstrolabeProxy.Instance = nil
AstrolabeProxy.NAME = "AstrolabeProxy"
AstrolabeProxy.ContributeItemId = 140
AstrolabeProxy.GoldMedalItemId = 5261
autoImport("Astrolabe_BordData")

function AstrolabeProxy:ctor(proxyName, data)
    self.proxyName = proxyName or AstrolabeProxy.NAME
    if AstrolabeProxy.Instance == nil then
        AstrolabeProxy.Instance = self
    end
    self:Init()
end

function AstrolabeProxy:Init()
    self:TryPreprocessTableAstrolabe()
    self.curBord = Astrolabe_BordData.new()
    if not AstrolabeProxy.BindedContributeItemId then
        AstrolabeProxy.BindedContributeItemId = GameConfig.BindItem[AstrolabeProxy.ContributeItemId]
    end
    if not AstrolabeProxy.BindedGoldMedalItemId then
        AstrolabeProxy.BindedGoldMedalItemId = GameConfig.BindItem[AstrolabeProxy.GoldMedalItemId]
    end
end

function AstrolabeProxy:TryPreprocessTableAstrolabe()
    if GameConfig.Astrolabe.UseWebConnect ~= 1 then
        return
    end
    local t = Table_Astrolabe
    for _, data in pairs(t) do
        local stars = data.stars
        for id, v in pairs(stars) do
            v[3] = v[1]
        end
        for id, v in pairs(stars) do
            local innerConnect = {}
            v[1] = innerConnect
            local pos_Width = 0
            local dir_index = 0
            if 0 < id then
                pos_Width = math.floor((id - 1) / 6) + 1
                dir_index = id % 6
                if dir_index == 0 then
                    dir_index = 6
                end
            end
            local num = 0
            local max = 3
            if id == 0 then
                for i = 1, 6 do
                    for j = pos_Width + 1, max do
                        local k = i + 6 * (j - 1)
                        if stars[k] then
                            innerConnect[#innerConnect + 1] = k
                            break
                        end
                    end
                end
            else
                local i = dir_index
                for j = pos_Width - 1, num, -1 do
                    local k = math.max(i + 6 * (j - 1), 0)
                    if stars[k] then
                        innerConnect[#innerConnect + 1] = k
                        break
                    end
                end
                for j = pos_Width + 1, max do
                    local k = i + 6 * (j - 1)
                    if stars[k] then
                        innerConnect[#innerConnect + 1] = k
                        break
                    end
                end
            end
            if id ~= 0 then
                local max2 = pos_Width * 6
                local min = max2 - 5
                local k = id
                repeat
                    k = k + 1
                    if max2 < k then
                        k = min
                    end
                    if k == id or 0 < TableUtility.ArrayFindIndex(innerConnect, k) then
                        goto L0
                    end
                until stars[k]
                innerConnect[#innerConnect + 1] = k
                ::L0::
                k = id
                repeat
                    k = k - 1
                    if k < min then
                        k = max2
                    end
                    if k == id or 0 < TableUtility.ArrayFindIndex(innerConnect, k) then
                        goto L1
                    end
                until stars[k]
                innerConnect[#innerConnect + 1] = k
            end
            ::L1::
        end
    end
end

function AstrolabeProxy:GetActiveStarPoints()
    local total = 0
    for k, pointData in pairs(self:GetActivePointsMap()) do
        total = total + 1
    end
    return total
end

function AstrolabeProxy:GetActivePointsMap()
    return self.curBord:GetActivePointsMap()
end

function AstrolabeProxy:GetPlanIdsMap()
    return self.curBord:GetPlanIdsMap()
end

function AstrolabeProxy:GetTotalPointCount(rolelv, profession)
    if rolelv == nil then
        rolelv = MyselfProxy.Instance:RoleLevel()
    end
    if profession == nil then
        profession = MyselfProxy.Instance:GetMyProfession()
    end
    return self.curBord:GetTotalPointCount(rolelv, profession)
end

function AstrolabeProxy:InitProfessionPlate_PropData(profession)
    self.curBord:InitPlates_Prop(profession)
end

function AstrolabeProxy:UnlockPlateByMenuId(menuid)
    self.curBord:UnlockPlateByMenuId(menuid)
end

function AstrolabeProxy:GetCurBordData()
    return self.curBord
end

function AstrolabeProxy:Server_SetActivePoints(pids, actType)
    self.curBord:Server_SetActivePoints(pids, actType)
end

function AstrolabeProxy:Server_ResetPoints(server_stars, noReset)
    self.curBord:Server_ResetPoints(server_stars)
end

function AstrolabeProxy:ResetPlate()
    self.curBord:Reset()
end

function AstrolabeProxy:GetEffectMap(plate)
    return self.curBord:GetAdd_EffectMap()
end

function AstrolabeProxy:GetSkill_SpecialEffect(skillid)
    return self.curBord:GetSkill_SpecialEffect(skillid)
end

function AstrolabeProxy:GetSpecialEffectCount(specialEffectId)
    return self.curBord:GetSpecialEffectCount(specialEffectId)
end

function AstrolabeProxy:SkillSetSpecialEnable(specialEffectId, enabled)
    self.curBord:SkillSetSpecialEnable(specialEffectId, enabled)
end

function AstrolabeProxy:CheckNeed_DoServer_InitPlate()
    self.curBord:CheckNeed_DoServer_InitPlate()
end

function AstrolabeProxy:CheckCanActive_AnyAstrolabePoint()
    local offMap = self.curBord:GetOffPointsIDMap()
    local hasOff = false
    local pointData, cost = nil
    local rob = MyselfProxy.Instance:GetROB()
    local contributeNum = AstrolabeProxy.GetContributeNum()
    local bindedContribute = AstrolabeProxy.GetBindedContributeNum()
    local goldMedalNum = AstrolabeProxy.GetGoldMedalNum()
    local bindedGoldMedal = AstrolabeProxy.GetBindedGoldMedalNum()
    for guid, _ in pairs(offMap) do
        hasOff = true
        pointData = self:GetPoint(nil, guid)
        cost = pointData:GetCost()
        for j = 1, #cost do
            if cost[j][1] == 100 then
                if rob < cost[j][2] then
                    return false
                end
            elseif cost[j][1] == AstrolabeProxy.ContributeItemId then
                if contributeNum + bindedContribute < cost[j][2] then
                    return false
                end
            elseif cost[j][1] == AstrolabeProxy.GoldMedalItemId
                and goldMedalNum + bindedGoldMedal < cost[j][2] then
                return false
            end
        end
    end
    return hasOff
end

function AstrolabeProxy:CheckPlateIsUnlock(plateid, bordData)
    if not bordData then
        bordData = self.curBord
    end
    return bordData:CheckPlateIsUnlock(plateid)
end

function AstrolabeProxy.GetContributeNum()
    return Game.Myself and Game.Myself.data.userdata:Get(UDEnum.CONTRIBUTE) or 0
end

function AstrolabeProxy.GetBindedContributeNum()
    return Game.Myself and Game.Myself.data.userdata:Get(UDEnum.BIND_CONTRIBUTE) or 0
end

function AstrolabeProxy.GetGoldMedalNum()
    return BagProxy.Instance:GetItemNumByStaticID(AstrolabeProxy.GoldMedalItemId,
        GameConfig.PackageMaterialCheck.default)
end

function AstrolabeProxy.GetBindedGoldMedalNum()
    return BagProxy.Instance:GetItemNumByStaticID(AstrolabeProxy.BindedGoldMedalItemId,
        GameConfig.PackageMaterialCheck.default)
end

function AstrolabeProxy.TryConvertBindedCostMap(costMap)
    if type(costMap) ~= "table" then
        return false
    end
    local item = costMap[AstrolabeProxy.ContributeItemId]
    local goldMedalCost = costMap[AstrolabeProxy.GoldMedalItemId]
    if item then
        costMap[AstrolabeProxy.BindedContributeItemId] = math.min(item,
            AstrolabeProxy.GetBindedContributeNum())
        costMap[AstrolabeProxy.ContributeItemId] = item
            - costMap[AstrolabeProxy.BindedContributeItemId]
        if costMap[AstrolabeProxy.ContributeItemId] <= 0 then
            costMap[AstrolabeProxy.ContributeItemId] = nil
        end
    end
    if not goldMedalCost then
        return
    end
    costMap[AstrolabeProxy.BindedGoldMedalItemId] = math.min(goldMedalCost,
        AstrolabeProxy.GetBindedGoldMedalNum())
    costMap[AstrolabeProxy.GoldMedalItemId] = goldMedalCost
        - costMap[AstrolabeProxy.BindedGoldMedalItemId]
    if costMap[AstrolabeProxy.GoldMedalItemId] <= 0 then
        costMap[AstrolabeProxy.GoldMedalItemId] = nil
    end
end

function AstrolabeProxy:GetBordData_BySaveInfo(saveInfoData, useBranch)
    if saveInfoData == nil then
        return
    end
    local bordData = Astrolabe_BordData.new()
    local professionId = nil
    if useBranch then
        professionId = saveInfoData:GetProfession()
    else
        professionId = saveInfoData:GetProfession()
    end
    bordData:InitPlates_Prop(professionId)
    bordData:InitUnlockParam(saveInfoData:GetProfession(), 200)
    local astrolabeSaveData = saveInfoData:GetAstroble()
    if astrolabeSaveData == nil then
        return bordData
    end
    local server_stars = astrolabeSaveData:GetActiveStars()
    local temp = {}
    TableUtility.ArrayShallowCopy(temp, server_stars)
    if #temp == 0 then
        table.insert(temp, Astrolabe_Origin_PointID)
    end
    bordData:Server_SetActivePoints(temp)
    return bordData
end

function AstrolabeProxy:GetStorageActivePointsCost(storageId)
    local server_stars = MultiProfessionSaveProxy.Instance:GetActiveStars(storageId)
    return self:GetPoints_ActiveCosts(server_stars)
end

function AstrolabeProxy:GetStorageActivePointsCost_BySaveInfo(saveInfoData)
    local server_stars = saveInfoData:GetActiveStars()
    return self:GetPoints_ActiveCosts(server_stars)
end

function AstrolabeProxy:GetPoints_ActiveCosts(active_stars)
    local resultCost = {}
    for i = 1, #active_stars do
        local cost = Astrolabe_GetPointCost(active_stars[i])
        if cost then
            for k, v in pairs(cost) do
                local item = v[1]
                local num = v[2]
                if resultCost[item] == nil then
                    resultCost[item] = num
                else
                    resultCost[item] = resultCost[item] + num
                end
            end
        end
    end
    return resultCost
end

function AstrolabeProxy:GetStorageActivePointsCost_ByPlate()
    local activePointsMap = self:GetActivePointsMap()
    local resultCost = {}
    for k, pointData in pairs(activePointsMap) do
        local cost = pointData:GetCost()
        for k2, v in pairs(cost) do
            local item = v[1]
            local num = v[2]
            if resultCost[item] == nil then
                resultCost[item] = num
            else
                resultCost[item] = resultCost[item] + num
            end
        end
    end
    return resultCost
end

function AstrolabeProxy:GetPoints_CostGoldMedalCount(saveInfoData)
    local server_stars = saveInfoData:GetActiveStars()
    local count = 0
    for i = 1, #server_stars do
        local cost = Astrolabe_GetPointCost(server_stars[i])
        if cost then
            for k, v in pairs(cost) do
                if v[1] == AstrolabeProxy.GoldMedalItemId then
                    count = count + 1
                end
            end
        end
    end
    return count
end

function AstrolabeProxy:GetPoints_CostGoldMedalCount_ByPlate()
    local activePointsMap = self:GetActivePointsMap()
    local count = 0
    for k, pointData in pairs(activePointsMap) do
        local cost = pointData:GetCost()
        for k2, v in pairs(cost) do
            local item = v[1]
            local num = v[2]
            if item == AstrolabeProxy.GoldMedalItemId then
                count = count + 1
            end
        end
    end
    return count
end

local confirmConvertPopUpData = { convert = {} }

function AstrolabeProxy.ConfirmAstrolMaterialOnChange(targetContribute, targetGoldMedal,
    confirmHandler, bypass)
    if not targetContribute then
        targetContribute = 0
    end
    if not targetGoldMedal then
        targetGoldMedal = 0
    end
    if bypass == nil then
        bypass = true
    end
    local myCost = AstrolabeProxy.Instance:GetStorageActivePointsCost_ByPlate()
    local bindedContributeNum = AstrolabeProxy.GetBindedContributeNum()
    bindedContributeNum = bindedContributeNum + (myCost[AstrolabeProxy.ContributeItemId] or 0)
    local bindedGoldMedal = AstrolabeProxy.GetBindedGoldMedalNum()
    bindedGoldMedal = bindedGoldMedal + (myCost[AstrolabeProxy.GoldMedalItemId] or 0)
    local num = AstrolabeProxy.GetContributeNum() + bindedContributeNum
    local totalGoldMedal = AstrolabeProxy.GetGoldMedalNum() + bindedGoldMedal
    if not (num < targetContribute) or not (totalGoldMedal < targetGoldMedal) then
        if num < targetContribute then
            MsgManager.ConfirmMsgByID(41121, confirmHandler, nil, nil, targetContribute)
        elseif totalGoldMedal < targetGoldMedal then
            MsgManager.ConfirmMsgByID(41120, confirmHandler, nil, nil, targetGoldMedal)
        elseif bindedContributeNum < targetContribute or bindedGoldMedal < targetGoldMedal then
            confirmConvertPopUpData.convert[AstrolabeProxy.ContributeItemId] = math.max(targetContribute
                    - bindedContributeNum,
                0)
            confirmConvertPopUpData.convert[AstrolabeProxy.GoldMedalItemId] = math.max(targetGoldMedal
                    - bindedGoldMedal,
                0)
            confirmConvertPopUpData.confirmFunc = confirmHandler
            GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
                {
                    view = PanelConfig.AstrolabeAskForConvertPopUp,
                    viewdata = confirmConvertPopUpData
                })
        elseif bypass then
            confirmHandler()
        end
    else
        MsgManager.ConfirmMsgByID(25411, confirmHandler, nil, nil, targetGoldMedal, targetContribute)
    end
end
