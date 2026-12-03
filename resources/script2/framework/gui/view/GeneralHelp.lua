-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/GeneralHelp.txt

autoImport("BaseTip")
GeneralHelp = class("GeneralHelp", BaseTip)

function GeneralHelp:IsExternalUrl(url)
    if type(url) ~= "string" then
        return false
    end
    return string.sub(url, 1, 7) == "http://"
        or string.sub(url, 1, 8) == "https://"
        or string.sub(url, 1, 7) == "sysurl:"
end

function GeneralHelp:ctor(prefab, parent, independent, closecallback, closecallbackArg)
    GeneralHelp.super.ctor(self, prefab, parent)
    self.parent = parent
    self.independent = independent
    if independent then
        self:AdjustPanelDepth()
    end
    self.closecallback = closecallback
    self.closecallbackArg = closecallbackArg
end

function GeneralHelp:AdjustPanelDepth()
    local panel = self.gameObject:GetComponent(UIPanel)
    if nil == panel then
        self.gameObject:AddComponent(UIPanel)
    end
    local upPanel = Game.GameObjectUtil:FindCompInParents(self.parent, UIPanel)
    local panels = self:FindComponents(UIPanel)
    for i = 1, #panels do
        panels[i].depth = upPanel.depth + panels[i].depth + 20
    end
end

function GeneralHelp:Init()
    self:FindObjs()
    self.spritelabel = SpriteLabel.new(self.introduceLabel, nil, nil, nil, true)
    local closeBtn = self:FindGO("CloseButton")
    self:AddClickEvent(closeBtn,
        function()
            self:CloseSelf()
        end)
end

function GeneralHelp:FindObjs()
    self.scrollView = self:FindGO("IntroduceScrollView"):GetComponent(UIScrollView)
    self.title = self:FindGO("Title"):GetComponent(UILabel)
    self.introduceLabel = self:FindGO("IntroduceLabel"):GetComponent(UIRichLabel)
    self.boundHelper = self:FindGO("BoundsCalulateHelper"):GetComponent(UIWidget)
    self.urlLable = self:FindGO("IntroduceLabel"):GetComponent(UILabelClickUrl)
    if self.urlLable == nil then
        self.urlLable = self:FindGO("IntroduceLabel").gameObject:AddComponent(UILabelClickUrl)
        self.introduceLabel.autoResizeBoxCollider = true
    end
    local boxCollider = self:FindGO("IntroduceLabel"):GetComponent(BoxCollider)
    if boxCollider == nil then
        self:FindGO("IntroduceLabel").gameObject:AddComponent(BoxCollider)
    end

    function self.urlLable.callback(url)
        if self:IsExternalUrl(url) then
            ApplicationInfo.OpenUrl(url)
            return
        end
        local tb = Table_ShortcutPower[tonumber(url)]
        if tb == nil then
            return
        end
        self:CloseSelf()
        local curID = Game.MapManager:GetRaidID() or 0
        if curID == 0 then
            UIManagerProxy.Instance:ReturenToMainView()
            FuncShortCutFunc.Me():CallByID(tb.id)
            return
        end
        MsgManager.ShowMsgByIDTable(27002)
    end
end

function GeneralHelp:SetData(data)
    self.data = data
    if not data then
        return
    end
    do
        local text = OverSea.LangManager.Instance():GetLangByKey(data)
        if text then
            text = text:gsub("^([ \t]*%d+%.)[ \t]+", "%1")
            text = text:gsub([[(
[ 	]*%d+%.)[ 	]+]],
                "%1")
        end
        self.spritelabel:SetText(text)
        self.boundHelper:UpdateAnchors()
        self.scrollView:ResetPosition()
    end
end

function GeneralHelp:SetTitle(title)
    self.title.text = StringUtil.IsEmpty(title) and ZhString.Help_Title or title
end

function GeneralHelp:CloseSelf()
    if self.closecallback then
        self.closecallback(self.closecallbackArg)
    else
        ((TipsView.Me())):HideCurrent()
        EventManager.Me():DispatchEvent(UICloseEvent.GeneralHelpClose)
    end
end

function GeneralHelp:DestroySelf()
    self.urlLable.callback = nil
    GameObject.Destroy(self.gameObject)
end
