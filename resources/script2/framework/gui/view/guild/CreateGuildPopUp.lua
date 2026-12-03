-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Guild/CreateGuildPopUp.txt

CreateGuildPopUp = class("CreateGuildPopUp", ContainerView)
CreateGuildPopUp.ViewType = UIViewType.PopUpLayer

function CreateGuildPopUp:Init()
    self:InitUI()
    self:MapViewEvent()
end

function CreateGuildPopUp:InitUI()
    self.nameInput = self:FindComponent("Input", UIInput)
    self.filterType = GameConfig.MaskWord.GuildName
    UIUtil.LimitInputCharacter(self.nameInput, GameConfig.System.guildname_max)
    self:AddButtonEvent("ConfirmButton",
        function(go)
            self:CreateGuild()
        end)
end

function CreateGuildPopUp:CreateGuild()
    local needItems = GameConfig.Guild.createitem
    for i = 1, #needItems do
        local needItem = needItems[i]
        if not (not needItem[1] or not needItem[2]) then
            local sIData = Table_Item[ needItem[1] ]
            local hasNum = nil
            if needItem[1] == 100 then
                hasNum = MyselfProxy.Instance:GetROB()
            elseif needItem[1] == 105 then
                hasNum = MyselfProxy.Instance:GetGold()
            elseif needItem[1] == 110 then
                hasNum = MyselfProxy.Instance:GetGarden()
            else
                hasNum = BagProxy.Instance:GetItemNumByStaticID(needItem[1])
                if hasNum < needItem[2] then
                    MsgManager.ShowMsgByIDTable(2601)
                    return
                end
            end
            if hasNum < needItem[2] then
                MsgManager.ShowMsgByIDTable(2602)
                return
            end
        end
    end
    local name = self.nameInput.value
    if name == "" then
        MsgManager.ShowMsgByIDTable(2603)
        return
    end
    if FunctionMaskWord.Me():CheckMaskWord(name, self.filterType)
        or not StringUtil.CheckTextValidForDisplay(name) then
        MsgManager.ShowMsgByIDTable(2604)
    else
        ServiceGuildCmdProxy.Instance:CallCreateGuildGuildCmd(name)
    end
end

function CreateGuildPopUp:MapViewEvent()
    self:AddListenEvt(ServiceEvent.GuildCmdEnterGuildGuildCmd, self.CloseSelf)
end
