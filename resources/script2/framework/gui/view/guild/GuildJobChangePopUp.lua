-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Guild/GuildJobChangePopUp.txt

GuildJobChangePopUp = class("GuildJobChangePopUp", ContainerView)
GuildJobChangePopUp.ViewType = UIViewType.PopUpLayer
autoImport("GuildJobChangeCell")

function GuildJobChangePopUp:Init()
    local viewdata = self.viewdata and self.viewdata.viewdata
    self.guildMember = viewdata and viewdata.guildMember
    self:InitUI()
end

function GuildJobChangePopUp:InitUI()
    local grid = self:FindComponent("JobGrid", UIGrid)
    self.jobCtl = UIGridListCtrl.new(grid, GuildJobChangeCell, "GuildJobChangeCell")
    self.jobCtl:AddEventListener(MouseEvent.MouseClick, self.ClickJob, self)
    self:UpdateJobs()
end

function GuildJobChangePopUp:ClickJob(cellCtl)
    if not self.guildMember then
        self:CloseSelf()
        return
    end
    do
        local job = cellCtl.data and cellCtl.data.id
        local _guildProxy = GuildProxy.Instance
        if GvgProxy.Instance:CheckInSettleTime()
            and _guildProxy:CanJobDoAuthority(job, GuildAuthorityMap.GvgCity) then
            MsgManager.ShowMsgByID(2682)
            return
        end
        if job == self.guildMember.job then
            self:CloseSelf()
            return
        end
        local myGuildMemberData = _guildProxy:GetMyGuildMemberData()
        if job == GuildJobType.Chairman then
            local canDo = _guildProxy:CanJobDoAuthority(myGuildMemberData.job,
                GuildAuthorityMap.ChangePresident)
            if canDo then
                local id = self.guildMember.id
                local baselevel = self.guildMember.baselevel
                local name = self.guildMember.name
                MsgManager.ConfirmMsgByID(2801,
                    function()
                        ServiceGuildCmdProxy.Instance:CallExchangeChairGuildCmd(id)
                    end,
                    nil, self, baselevel, name)
            end
        elseif myGuildMemberData.job < job then
            if job == GuildJobType.ViceChairman then
                local nowNum = #_guildProxy.myGuildData:GetViceChairmanList()
                local maxNum = _guildProxy.myGuildData:GetGuildConfig().Management
                if nowNum < maxNum then
                    ServiceGuildCmdProxy.Instance:CallChangeJobGuildCmd(self.guildMember.id, job)
                else
                    printRed("副会长人数已满。。")
                end
            else
                ServiceGuildCmdProxy.Instance:CallChangeJobGuildCmd(self.guildMember.id, job)
            end
        end
        self:CloseSelf()
    end
end

function GuildJobChangePopUp:UpdateJobs()
    if self.datas == nil then
        self.datas = {}
    else
        TableUtility.ArrayClear(self.datas)
    end
    local myGuildData = GuildProxy.Instance.myGuildData
    local myGuilMemberdData = myGuildData:GetMemberByGuid(Game.Myself.data.id)
    local myJobInfo = myGuildData:GetJobMap()
    for _, jobdata in pairs(myJobInfo) do
        if jobdata.id >= myGuilMemberdData.job and myGuildData.level >= jobdata.limitlv then
            table.insert(self.datas, jobdata)
        end
    end
    table.sort(self.datas, GuildJobChangePopUp.SortJobInfo)
    self.jobCtl:ResetDatas(self.datas)
end

function GuildJobChangePopUp.SortJobInfo(a, b)
    return a.id < b.id
end
