-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/GMTool/GMCommand.txt

local GMCommand = {}

function GMCommand.Execute(cmd)
    ServiceGMProxy.Instance:Call(cmd)
end

function GMCommand.ClickSkillIndex(index)
    if not (0 < index) then
        return
    end
    do
        local skills = SkillProxy.Instance:GetCurrentEquipedSkillData(true)
        if not (index <= #skills) then
            return
        end
        local skill = skills[index]
        if skill.staticData ~= nil then
            FunctionSkill.Me():TryUseSkill(skill.id)
        end
    end
end

return GMCommand
