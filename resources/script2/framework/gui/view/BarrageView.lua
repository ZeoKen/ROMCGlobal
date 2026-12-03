-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/BarrageView.txt

autoImport("CoreView")
BarrageView = class("BarrageView", CoreView)
BarrageView.yScale = 8
BarrageView.activeWidth = 1280
BarrageView.cellPath = ResourcePathHelper.UICell("MessageFlyer2D")

function BarrageView:ctor(go)
    BarrageView.super.ctor(self, go)
    self:Init()
end

function BarrageView:Init()
    self.objSysMsgText = nil
    self.cacheLabel = {}
    self.panel = self.gameObject:GetComponentInChildren(UIPanel)
end

function BarrageView:AddText(data)
    local go = Game.AssetManager_UI:CreateAsset(BarrageView.cellPath, self.panel.gameObject)
    local label = go:GetComponentInChildren(UILabel)
    label.text = data.text
    label.color = data.color
    if not data.frame or data.frame == 0 or data.frame == 1 then
        if data.userid == Game.Myself.data.id then

        end
    else
        FunctionBarrage.Me():CreateFrame(go, data.frame)
    end
    local bounds = NGUIMath.CalculateRelativeWidgetBounds(go.transform, false)
    local panelWidthPer = data.percent
    local maxWidth = BarrageView.activeWidth / 2
    local maxX = maxWidth - bounds.size.x
    local minX = -maxWidth - math.min(bounds.min.x, 0)
    local x = math.clamp((panelWidthPer - 0.5) * BarrageView.activeWidth, minX, maxX)
    local height = self:GetActiveHeight()
    local minY = -height / 2 + height * GameConfig.Barrage.HeightMin + bounds.size.y
        * BarrageView.yScale / 2
    local maxY = height / 2 - height * (1 - GameConfig.Barrage.HeightMax) - bounds.size.y
        * BarrageView.yScale / 2
    local y = math.random(minY, maxY)
    go.transform.localPosition = LuaGeometry.GetTempVector3(x, y, 0)
    self.cacheLabel[data] = go
    return go
end

function BarrageView:CreateSystemMsgText()
    local sysBrgID = BarrageProxy.Instance:GetSysBarrageID()
    local brgConfig = sysBrgID and GameConfig.Barrage.SystemBarrage[sysBrgID]
    if not brgConfig then
        self:RemoveSysMsg()
        LogUtility.Error(string.format("没有找到系统弹幕：%s 的配置", tostring(sysBrgID)))
        return
    end
    if not self.objSysMsg then
        self.objSysMsg = Game.AssetManager_UI:CreateAsset(BarrageView.cellPath,
            self.panel.gameObject)
    end
    local label = self.objSysMsg:GetComponentInChildren(UILabel)
    label.text = Table_Sysmsg[brgConfig.msgid].Text
    label.fontSize = GameConfig.Barrage.SysBrgFontSize
    label.color = FunctionBarrage.Me():GetColorByName(brgConfig.color)
    local vec = self.objSysMsg.transform.localPosition
    local height = self:GetActiveHeight()
    vec.y = -height / 2 + height * brgConfig.height - label.fontSize * label.transform.localScale.y
        * BarrageView.yScale / 2
    self.objSysMsg.transform.localPosition = vec
    self.objSysMsg.transform.localScale = LuaGeometry.GetTempVector3(1, BarrageView.yScale, 1)
end

function BarrageView:RemoveText(data)
    local go = self.cacheLabel[data]
    FunctionBarrage.Me():RemoveFrame(go)
    Game.GOLuaPoolManager:AddToUIPool(BarrageView.cellPath, go)
    self.cacheLabel[data] = nil
    return go
end

function BarrageView:RemoveSysMsg()
    if self.objSysMsg then
        GameObject.DestroyImmediate(self.objSysMsg)
        self.objSysMsg = nil
    end
end

function BarrageView:GetActiveHeight()
    local uiRoot = Game.GameObjectUtil:FindCompInParents(self.gameObject, UIRoot)
    return uiRoot == nil and 0 or uiRoot.activeHeight
end
