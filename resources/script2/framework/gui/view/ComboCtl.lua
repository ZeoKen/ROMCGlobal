-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ComboCtl.txt

autoImport("UICombo")
ComboCtl = class("ComboCtl")

function ComboCtl:ctor()
    if nil == ComboCtl.Instance then
        ComboCtl.Instance = self
    end
end

function ComboCtl:ShowCombo(num, anchorObjName)
    self.ComboNum = num
    local anchorDown = FloatingPanel.Instance:FindGO(anchorObjName or "Anchor_LeftTop")
    if nil == self.ComboEffect then
        UICombo:PlayUIEffect(EffectMap.UI.PVPCombo, anchorDown, false, ComboCtl.ComboEffectHandle,
            self)
    else
        self.UICombo:PlayAni(self.ComboNum)
    end
end

function ComboCtl.ComboEffectHandle(effectHandle, owner, assetEffect)
    if not owner then
        return
    end
    owner.ComboEffect = assetEffect
    do
        local effectGO = effectHandle.gameObject
        effectGO.transform.localPosition = LuaGeometry.Const_V3_zero
        ComboCtl.Instance.UICombo = UICombo.new(effectGO)
        if ComboCtl.Instance.ComboNum then
            ComboCtl.Instance.UICombo:PlayAni(ComboCtl.Instance.ComboNum)
        end
    end
end

function ComboCtl:Clear()
    if self.ComboEffect then
        self.ComboEffect:Destroy()
        self.ComboEffect = nil
    end
    self.ComboNum = nil
    if nil ~= self.UICombo then
        self.UICombo = nil
    end
end
