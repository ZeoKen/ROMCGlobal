-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Quest/TutorTaskItem.txt

TutorTaskItem = class("TutorTaskItem")

function TutorTaskItem:ctor(serverData)
    self:ResetData()
    self:UpdateData(serverData)
end

function TutorTaskItem:ResetData()
    self.progress = 0
    self.canReward = false
end

function TutorTaskItem:UpdateData(serverData)
    if serverData == nil then
        return
    end
    if serverData.id ~= nil then
        self.id = serverData.id
    end
    if serverData.progress ~= nil then
        self.progress = serverData.progress
    end
end

function TutorTaskItem:SetId(id, ownId)
    self.id = id
    self.ownId = ownId
end

function TutorTaskItem:SetCanReward(canReward)
    self.canReward = canReward
    if not self.canReward then
        return
    end
    do
        local staticData = Table_StudentAdventureQuest[self.id]
        if staticData and staticData.Target then
            self.progress = staticData.Target
        end
    end
end

function TutorTaskItem:GetStudentRewardLevel()
    local staticData = Table_StudentAdventureQuest[self.id]
    if staticData == nil then
        return nil
    end
    local temp = ReusableTable.CreateArray()
    for k, v in pairs(staticData.StudentReward) do
        TableUtility.ArrayPushBack(temp, k)
    end
    table.sort(temp, TutorTaskItem.Sort)
    local level = 1
    if self:IsMySelf() then
        level = MyselfProxy.Instance:RoleLevel()
    else
        local socialData = Game.SocialManager:Find(self.ownId)
        if socialData and socialData.level ~= 0 then
            level = socialData.level
        end
    end
    local rewardLevel = nil
    for i = 1, #temp do
        if level <= temp[i] then
            rewardLevel = temp[i]
            break
        end
    end
    ReusableTable.DestroyArray(temp)
    return rewardLevel
end

function TutorTaskItem.Sort(l, r)
    return l < r
end

function TutorTaskItem:CanTake()
    if self:IsMySelf() then
        return false
    end
    return self.canReward and true or false
end

function TutorTaskItem:IsComplete()
    local staticData = Table_StudentAdventureQuest[self.id]
    if not staticData or not staticData.Target or not self.progress then
        return
    end
    return self.progress >= staticData.Target
end

function TutorTaskItem:IsMySelf()
    return self.ownId == Game.Myself.data.id
end
