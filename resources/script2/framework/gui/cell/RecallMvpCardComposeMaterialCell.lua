-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallMvpCardComposeMaterialCell.txt

autoImport("MvpCardComposeMaterialCell")
RecallMvpCardComposeMaterialCell = class("RecallMvpCardComposeMaterialCell",
    MvpCardComposeMaterialCell)

function RecallMvpCardComposeMaterialCell:Init()
    local obj = self:LoadPreferb("cell/ActivityBattlePassItemCell", self.gameObject)
    obj.transform.localPosition = LuaGeometry.GetTempVector3()
    CardMakeMaterialCell.super.Init(self)
    self:FindObjs()
    self:AddEvts()
    self:SetDefaultBgSprite(RO.AtlasMap.GetAtlas("UI_Lottery"), "mall_twistedegg_bg_09")
end
