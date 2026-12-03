-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Item/SceneLItem.txt

SceneLItem = class("SceneLItem", ReusableObject)

function SceneLItem:ctor()
    SceneLItem.super.ctor(self)
end

function SceneLItem:ResetData(guid, staticData, equipStaticData, pos)
    self.id = guid
    self.staticData = staticData
    self.equipStaticData = equipStaticData
    self.pos = PosUtil.DevideVector3(pos.x, pos.y, pos.z)
end
