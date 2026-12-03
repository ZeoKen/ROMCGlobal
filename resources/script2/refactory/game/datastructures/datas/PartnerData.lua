-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/DataStructures/Datas/PartnerData.txt

PartnerData = reusableClass("PartnerData", CreatureDataWithPropUserdata)
PartnerData.PoolSize = 10
PartnerData.FollowType = { FlyFollow = 1, CloseFollow = 2, On = 3, WalkFollow = 4 }

function PartnerData:DoConstruct(asArray, npcID)
    PartnerData.super.DoConstruct(self, asArray, npcID)
    self.staticData = Table_NPCFollow[npcID]
    if self.staticData == nil then
        LogUtility.ErrorFormat("partner 在npcfollow表里找不到,id:{0}", npcID)
    end
end

function PartnerData:DoDeconstruct(asArray)
    PartnerData.super.DoDeconstruct(self, asArray)
end

function PartnerData:ResetID(npcID)
    self.staticData = Table_NPCFollow[npcID]
end

function PartnerData:CanGetOnCarrier()
    local RideVehicle = self.staticData.RideVehicle
    if not RideVehicle then
        return RideVehicle
    end
    return self.staticData.RideVehicle == 1
end

function PartnerData:GetFollowEP()
    return self.staticData.FollowEP
end

function PartnerData:GetFollowType()
    return self.staticData.FollowType
end

function PartnerData:GetInnerRange()
    return self.staticData.FollowDistance_Stop
end

function PartnerData:GetOutterRange()
    return self.staticData.FollowDistance_Start
end

function PartnerData:GetOutterHeight()
    return self.staticData.FollowHighly
end

function PartnerData:GetDampDuration()
    return self.staticData.FollowEasingTime
end

function PartnerData:GetFeature_IgnoreEffectCulling()
    return false
end
