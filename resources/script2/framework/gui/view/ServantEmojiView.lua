-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ServantEmojiView.txt

ServantEmojiView = class("ServantEmojiView", ContainerView)
ServantEmojiView.ViewType = UIViewType.ChatLayer
autoImport("UIEmojiCell")

function ServantEmojiView:Init()
    self:InitView()
    self:MapViewInterest()
    self:MapEvts()
end

function ServantEmojiView:InitView()
    self.bord = self:FindGO("Bord")
    local emojiGrid = self:FindComponent("EmojiGrid", UIGrid)
    self.emojiCtl = UIGridListCtrl.new(emojiGrid, UIEmojiCell, "UIEmojiCell")
    self.emojiCtl:AddEventListener(MouseEvent.MouseClick, self.ClickCell, self)
    self.curChooseEmojiCell = nil
end

function ServantEmojiView:ClickCell(cellctl)
    self.curChooseEmojiCell = cellctl
    if cellctl.type == UIEmojiType.Action then
        local sdata = Table_ActionAnime[cellctl.id]
        local handFollowerId = Game.Myself:Client_GetHandInHandFollower()
        if nil == handFollowerId or handFollowerId ~= 0 then
            ServiceNUserProxy.Instance:CallServantService(SceneUser2_pb.ESERVANT_SERVICE_BREAK_HAND)
        else
            self:PlayAction(sdata.Name)
        end
    elseif cellctl.type == UIEmojiType.Emoji then
        local roleid = self.servantId
        self:sendNotification(EmojiEvent.PlayEmoji, { roleid = roleid, emoji = cellctl.id })
    end
end

function ServantEmojiView:MapEvts()
    self:AddListenEvt(ServiceEvent.NUserHandStatusUserCmd, self.DoServantAction)
end

function ServantEmojiView:DoServantAction()
    local sdata = Table_ActionAnime[self.curChooseEmojiCell.id]
    self:PlayAction(sdata.Name)
end

function ServantEmojiView:OnEnter()
    ServantEmojiView.super.OnEnter(self)
    self:UpdateData()
end

function ServantEmojiView:UpdateData()
    if self.data then
        TableUtility.ArrayClear(self.data)
    else
        self.data = {}
    end
    local actionList = GameConfig.Servant.ActionAnimeList
    for i = 1, #actionList do
        local actionData = Table_ActionAnime[ actionList[i] ]
        if actionData then
            local actionCellData = {}
            actionCellData.type = UIEmojiType.Action
            actionCellData.id = actionData.id
            actionCellData.name = actionData.Name
            table.insert(self.data, actionCellData)
        end
    end
    local emojiMap = GameConfig.Servant.ExpressionList
    if not emojiMap then
        table.sort(self.data,
            function(a, b)
                if a.type == b.type then
                    return a.id < b.id
                else
                    return a.type < b.type
                end
            end)
        self.emojiCtl:ResetDatas(self.data)
        self.servant = self.viewdata.npc
        self.servantId = self.viewdata.npcId
        return
    end
    for _, expressData in pairs(Table_Expression) do
        local emojiCellData
        if expressData.Type == "1" then
            emojiCellData = {}
            emojiCellData.type = UIEmojiType.Emoji
            emojiCellData.id = expressData.id
            emojiCellData.name = expressData.NameEn
            table.insert(self.data, emojiCellData)
        elseif expressData.Type == "2" and emojiMap[expressData.id] then
            emojiCellData = {}
            emojiCellData.type = UIEmojiType.Emoji
            emojiCellData.id = expressData.id
            emojiCellData.name = expressData.NameEn
            table.insert(self.data, emojiCellData)
        end
    end
    table.sort(self.data,
        function(a, b)
            if a.type == b.type then
                return a.id < b.id
            else
                return a.type < b.type
            end
        end)
    self.emojiCtl:ResetDatas(self.data)
    self.servant = self.viewdata.npc
    self.servantId = self.viewdata.npcId
end

function ServantEmojiView:MapViewInterest()

end

function ServantEmojiView:OnExit()
    local cells = self.emojiCtl:GetCells()
    for i = 1, #cells do
        cells[i]:OnCellDestroy()
    end
    ServantEmojiView.super.OnExit(self)
end

function ServantEmojiView:PlayAction(actionName)
    local animParams = Asset_Role.GetPlayActionParams(actionName, nil, 1)
    animParams[5] = true
    animParams[6] = true
    if self.servant then
        self.servant:PlayActionRaw(animParams, true)
    end
end
