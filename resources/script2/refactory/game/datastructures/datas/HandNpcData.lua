-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/DataStructures/Datas/HandNpcData.txt

HandNpcData = reusableClass("HandNpcData", CreatureDataWithPropUserdata)
HandNpcData.PoolSize = 10

function HandNpcData:DoConstruct(asArray, serverData)
    HandNpcData.super.DoConstruct(self, asArray, serverData)
    self:SetData(serverData)
end

function HandNpcData:DoDeconstruct(asArray)
    HandNpcData.super.DoDeconstruct(self, asArray)
end

function HandNpcData:GetDressParts()
    local parts = Asset_Role.CreatePartArray()
    local Body = Asset_Role.PartIndex.Body
    parts[Body] = self.body or 0
    local Hair = Asset_Role.PartIndex.Hair
    parts[Hair] = self.hair or 0
    parts[Asset_Role.PartIndex.LeftWeapon] = 0
    parts[Asset_Role.PartIndex.RightWeapon] = 0
    local Head = Asset_Role.PartIndex.Head
    parts[Head] = self.head or 0
    parts[Asset_Role.PartIndex.Wing] = 0
    parts[Asset_Role.PartIndex.Face] = 0
    parts[Asset_Role.PartIndex.Tail] = 0
    local Eye = Asset_Role.PartIndex.Eye
    parts[Eye] = self.eye or 0
    parts[Asset_Role.PartIndex.Mouth] = 0
    parts[Asset_Role.PartIndex.Mount] = 0
    parts[Asset_Role.PartIndexEx.Gender] = 0
    local HairColorIndex = Asset_Role.PartIndexEx.HairColorIndex
    parts[HairColorIndex] = self.haircolor or 0
    parts[Asset_Role.PartIndexEx.EyeColorIndex] = 0
    return parts
end

local ID = 1

function HandNpcData:SetData(serverData)
    if serverData.guid == 0 then
        self.id = ID
        ID = ID + 1
    else
        self.id = serverData.guid
    end
    self.name = serverData.name or ""
    self.body = serverData.body
    self.head = serverData.head
    self.hair = serverData.hair
    self.haircolor = serverData.haircolor
    self.eye = serverData.eye
    self.speffect = serverData.speffect
end

function HandNpcData:GetName()
    return self.name
end

function HandNpcData:GetFeature_IgnoreEffectCulling()
    return false
end
