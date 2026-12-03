-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Pvp/DesertWolfJoinView.txt

DesertWolfJoinView = class("DesertWolfJoinView", ContainerView)
DesertWolfJoinView.ViewType = UIViewType.PopUpLayer

function DesertWolfJoinView:Init()
    self:FindObjs()
    self:AddEvts()
    self:AddViewEvts()
    self:InitShow()
end

function DesertWolfJoinView:FindObjs()
    self.nameInput = self:FindGO("NameInput"):GetComponent(UIInput)
    UIUtil.LimitInputCharacter(self.nameInput, 12)
end

function DesertWolfJoinView:AddEvts()
    local joinButton = self:FindGO("JoinButton", self.desertWolfView)
    self:AddClickEvent(joinButton,
        function()
            self:ClickJoin()
        end)
end

function DesertWolfJoinView:AddViewEvts()

end

function DesertWolfJoinView:InitShow()
    self.defaultName = string.format(OverSea.LangManager.Instance():GetLangByKey(ZhString.Pvp_DesertWolfJoinName),
        Game.Myself.data:GetName())
    self.nameInput.value = self.defaultName
end

function DesertWolfJoinView:ClickJoin()
    if not TeamProxy.Instance:CheckDiffServerValidByPvpType(PvpProxy.Type.DesertWolf) then
        MsgManager.ShowMsgByID(42042)
        return
    end
    local resultStr = string.gsub(self.nameInput.value, " ", "")
    if 2 <= StringUtil.ChLength(resultStr) then
        if FunctionMaskWord.Me():CheckMaskWord(resultStr, GameConfig.MaskWord.PvpName) then
            MsgManager.ShowMsgByIDTable(958)
        else
            ServiceMatchCCmdProxy.Instance:CallJoinRoomCCmd(PvpProxy.Type.DesertWolf, 0, resultStr)
            self:CloseSelf()
        end
    else
        MsgManager.ShowMsgByIDTable(883)
    end
end
