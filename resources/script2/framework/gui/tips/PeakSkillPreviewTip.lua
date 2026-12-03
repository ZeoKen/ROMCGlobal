-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/PeakSkillPreviewTip.txt

autoImport("BaseTip")
PeakSkillPreviewTip = class("PeakSkillPreviewTip", BaseTip)

function PeakSkillPreviewTip:Init()
    self.calPropAffect = true
    self:FindObjs()
    self:InitList()
    self.closecomp = self.gameObject:GetComponent(CustomTouchUpCall)

    function self.closecomp.call(go)
        self:CloseSelf()
    end
end

function PeakSkillPreviewTip:CloseSelf()
    ((TipsView.Me())):HideCurrent()
end

function PeakSkillPreviewTip:SetCheckClick(func)
    if self.closecomp then
        function self.closecomp.check()
            return func ~= nil and func() or false
        end
    end
end

function PeakSkillPreviewTip:GetCreature()
    return Game.Myself
end

function PeakSkillPreviewTip:AddToUpdateAnchors(uirect)
    if self.anchors == nil then
        self.anchors = {}
    end
    self.anchors[#self.anchors + 1] = uirect
end

function PeakSkillPreviewTip:UpdateAnchors()
    if not self.anchors then
        return
    end
    for i = 1, #self.anchors do
        self.anchors[i]:ResetAndUpdateAnchors()
    end
end

function PeakSkillPreviewTip:FindObjs()
    self.centerBg = self:FindGO("CenterBg"):GetComponent(UIWidget)
    self.scrollView = self:FindGO("ScrollView"):GetComponent(UIPanel)
    self.scroll = self:FindGO("ScrollView"):GetComponent(UIScrollView)
    self.previewTable = self:FindGO("Labels"):GetComponent(UITable)
    self.icon = self:FindGO("SkillIcon"):GetComponent(UISprite)
    self.skillName = self:FindGO("SkillName"):GetComponent(UILabel)
    self.skillInfo = self:FindGO("SkillInfo"):GetComponent(UILabel)
    self.skillInfo.text = ZhString.PealSkillTip_Info
    self:AddToUpdateAnchors(self.centerBg)
    self:AddToUpdateAnchors(self.scrollView)
end

function PeakSkillPreviewTip:InitList()
    self.list = ListCtrl.new(self.previewTable, PeakSkillPreviewCell, "PeakSkillPreviewCell")
end

function PeakSkillPreviewTip:SetList(data)
    local datas = {}
    local d = data
    local count = 1
    while true do
        repeat
            if not d.NextBreakID or not (count <= 50) then
                goto L0
            end
            count = count + 1
            d = Table_Skill[d.NextBreakID]
        until d and d.PeakLevel
        datas[#datas + 1] = d
    end
    ::L0::
    self.list:ResetDatas(datas)
    self.scroll:ResetPosition()
end

function PeakSkillPreviewTip:SetData(data)
    local staticData = data.data.staticData
    IconManager:SetSkillIconByProfess(staticData.Icon, self.icon,
        MyselfProxy.Instance:GetMyProfessionType(), true)
    self.skillName.text = staticData.NameZh
    self:SetList(staticData)
end

function PeakSkillPreviewTip:OnExit()
    self.list:RemoveAll()
    return true
end

PeakSkillPreviewCell = class("PeakSkillPreviewCell", SkillTip)

function PeakSkillPreviewCell:Init()
    self.calPropAffect = true
    self:FindObjs()
end

function PeakSkillPreviewCell:FindObjs()
    self.skillName = self.gameObject:GetComponent(UILabel)
    self.label = self:FindGO("PeakInfo"):GetComponent(UILabel)
end

local sb = LuaStringBuilder.new()

function PeakSkillPreviewCell:SetData(data)
    sb:Append(data.NameZh)
    sb:Append("  LV.")
    sb:Append(data.Level)
    self.skillName.text = sb:ToString()
    sb:Clear()
    local other = self:GetCD(data)
    if other == nil or other == "" then
        sb:Append(self:GetDesc(data))
    else
        sb:AppendLine(self:GetDesc(data))
        sb:AppendLine("")
    end
    sb:Append(other)
    self.label.text = sb:ToString()
    sb:Clear()
end
