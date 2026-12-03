-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/BossSceneData.txt

BossSceneData = class("BossSceneData")

function BossSceneData:ctor(data)
    self.bossid = data.bossid
    self.isAlive = data.isalive
end

function BossSceneData:UpdataState(state)
    self.isAlive = state
end
