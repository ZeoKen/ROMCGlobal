-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/MultiProfessionSave/AstrolabeSaveData.txt

AstrolabeSaveData = class("AstrolabeSaveData")

function AstrolabeSaveData:ctor(serverdata)
    self.pids = {}
    local length = #serverdata.stars
    for i = 1, length do
        local single = serverdata.stars[i]
        table.insert(self.pids, single)
    end
end

function AstrolabeSaveData:GetActiveStars()
    return self.pids
end
