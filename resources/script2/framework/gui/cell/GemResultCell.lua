-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/GemResultCell.txt

autoImport("GemCell")
GemResultCell = class("GemResultCell", GemCell)

function GemResultCell:Init()
    local obj = self:LoadPreferb("cell/GemCell", self.gameObject)
    obj.transform.localPosition = LuaVector3.Zero()
    GemResultCell.super.Init(self)
    self.effectContainer = self:FindGO("EffectContainer")
end

function GemResultCell:SetData(data)
    self.data = data
    if data then
        GemResultCell.super.SetData(self, data)
        self:HideNum()
        self:SetShowNewTag(false)
        self:PlayQualityEffect(data)
        return
    else
        return
    end
end

function GemResultCell:PlayQualityEffect(data)
    local quality = GemProxy.GetSkillQualityFromItemData(data) or 1
    local effectId = 3 <= quality and EffectMap.UI.Egg10BoomR
        or quality == 2 and EffectMap.UI.Egg10BoomB
        or nil
    self:PlayUIEffect(effectId, self.effectContainer, true)
    local Egg10DritB
    if 3 <= quality then
        local Egg10DritP = EffectMap.UI.Egg10DritP
        if Egg10DritP then
            effectId = Egg10DritP
        elseif quality == 2 then
            Egg10DritB = EffectMap.UI.Egg10DritB
            effectId = Egg10DritB or nil
        else
            effectId = nil
        end
    elseif quality == 2 then
        Egg10DritB = EffectMap.UI.Egg10DritB
        effectId = Egg10DritB or nil
    else
        effectId = nil
    end
    self:PlayUIEffect(effectId, self.effectContainer, false)
end

function GemResultCell:PlayUIEffect(id, container, once)
    if id and id ~= "" then
        GemResultCell.super.PlayUIEffect(self, id, container, once)
    end
end
