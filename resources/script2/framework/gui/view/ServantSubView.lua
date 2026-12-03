-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ServantSubView.txt

ServantSubView = class("ServantSubView", SubMediatorView)
local ServantNpcId = { [7] = GameConfig.Servant.female, [8] = GameConfig.Servant.male }

function ServantSubView:OnEnter(subId)
    ServantSubView.super.OnEnter(self)
    self.npcid = ServantNpcId[subId]
    self:ShowNpcModel()
end

function ServantSubView:Init()
    self:InitView()
end

function ServantSubView:InitView()
    self.gameObject = self:LoadPreferb("view/ServantSubView", nil, true)
    self.modeltexture = self:FindComponent("ModelTexture", UITexture)
    local modelBg = self:FindGO("ModelBg")
    self:AddDragEvent(modelBg,
        function(go, delta)
            if self.model then
                self.model:RotateDelta(-delta.x)
            end
        end)
end

function ServantSubView:ShowNpcModel()
    local sdata = self.npcid
    if sdata then
        sdata = Table_Npc[self.npcid]
    end
    if not sdata then
        return
    end
    do
        local otherScale = 1
        if sdata.Shape then
            local UIModelScale = GameConfig.UIModelScale[sdata.Shape]
            otherScale = UIModelScale or 1
        else
            helplog(string.format("Npc:%s Not have Shape", sdata.id))
        end
        if sdata.Scale then
            otherScale = sdata.Scale
        end
        UIModelUtil.Instance:SetNpcModelTexture(self.modeltexture, sdata.id, nil,
            function(obj)
                self.model = obj
                local showPos = sdata.LoadShowPose
                if showPos and #showPos == 3 then
                    tempVector3:Set(showPos[1] or 0, showPos[2] or 0, showPos[3] or 0)
                    self.model:SetPosition(tempVector3)
                end
                if sdata.LoadShowRotate then
                    self.model:SetEulerAngleY(sdata.LoadShowRotate)
                end
                if sdata.LoadShowSize then
                    otherScale = sdata.LoadShowSize
                end
                self.model:SetScale(otherScale)
            end)
    end
end
