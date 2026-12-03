-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/BaseTip.txt

BaseTip = class("BaseTip", CoreView)

function BaseTip:ctor(prefab, parent)
    self.resID = nil
    if prefab == nil or type(prefab) ~= "string" then
        self.gameObject = prefab
    else
        self.resID = ResourcePathHelper.UITip(prefab)
        local go = Game.AssetManager_UI:CreateAsset(self.resID, parent)
        if go == nil then
            error("can not find tipPrefab " .. prefab)
        end
        self.gameObject = go
    end
    self:Init()
end

function BaseTip:Init()

end

function BaseTip:OnEnter()

end

function BaseTip:SetContentPivot(pivot)

end

function BaseTip:OnExit()
    return true
end

function BaseTip:DestroySelf()
    if self.resID == nil then
        GameObject.Destroy(self.gameObject)
    else
        Game.GOLuaPoolManager:AddToUIPool(self.resID, self.gameObject)
    end
end

function BaseTip:SetPos(pos)
    if self.gameObject == nil then
        self.pos = pos
    else
        local posX, posY, posZ = LuaGameObject.GetPosition(self.gameObject.transform)
        pos.z = posZ
        self.gameObject.transform.position = pos
        self.pos = self.gameObject.transform.localPosition
    end
end

function BaseTip:SetData(data)

end
