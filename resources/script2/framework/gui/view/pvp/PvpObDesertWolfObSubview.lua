-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Pvp/PvpObDesertWolfObSubview.txt

autoImport("PvpObSubview")
autoImport("PvpObDesertWolfBord")
PvpObDesertWolfObSubview = class("PvpObDesertWolfObSubview", PvpObSubview)

function PvpObDesertWolfObSubview:Init()
    PvpObDesertWolfObSubview.super.Init(self)
    self.infoPanel = PvpObDesertWolfBord.new(self.infoPanelContainerGO)
end

function PvpObDesertWolfObSubview:InitListenEvents()
    PvpObDesertWolfObSubview.super.InitListenEvents(self)
    self:AddDispatcherEvt(ServiceEvent.MatchCCmdNtfFightStatCCmd, self.UpdateBordInfo)
end

function PvpObDesertWolfObSubview:UpdateBordInfo()
    if self.infoPanel then
        self.infoPanel:UpdateView()
        self.infoPanel:StartCountDown()
        return
    else
        return
    end
end

function PvpObDesertWolfObSubview:OnExit()
    PvpObDesertWolfObSubview.super.OnExit(self)
    if self.infoPanel then
        self.infoPanel:Hide()
        return
    else
        return
    end
end
