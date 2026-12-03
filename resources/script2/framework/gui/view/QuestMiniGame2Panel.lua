-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/QuestMiniGame2Panel.txt

autoImport("TimeTickManager")
QuestMiniGame2Panel = class("QuestMiniGame2Panel", BaseView)
QuestMiniGame2Panel.ViewType = UIViewType.Popup10Layer
QuestMiniGame2Panel.stat = { wait1 = 0, step1 = 1, wait2 = 2, step2 = 3, result = 4 }
local num = 1000
local interval = 50
local num2 = 1
local posx2 = 0
local num3 = 20
local num4 = 80
local len, tickInstance = nil
local str = "WorldMissionIight_jindongtiao"
local step2eff = "WorldMissionIight_xuetiao"

function QuestMiniGame2Panel:Init()
    tickInstance = TimeTickManager.Me()
    self:FindObjs()
end

function QuestMiniGame2Panel:FindObjs()
    self.bar = self:FindGO("Bar")
    self.title = self:FindComponent("title", UILabel)
    self.step2 = self:FindGO("step2")
    self.step2Bg = self.step2:GetComponent(UISprite)
    self.step2Center = self:FindComponent("center", UISprite, self.step2)
    self.arrow = self:FindGO("arrow")
    self.step1Slider = self:FindComponent("progressBar", UISlider)
    self:AddClickEvent(self:FindGO("click"),
        function()
            self:ClickOp()
        end)
end

function QuestMiniGame2Panel:ClickOp()
    if self.st == QuestMiniGame2Panel.stat.wait1 then
        self.tick = tickInstance:CreateTick(0, interval, self.TweenStep1, self)
        self:PlayTweenEffect(true, str)
        self:PlaySEOn("Skill/Tnts_heart_wait")
        self.st = QuestMiniGame2Panel.stat.step1
    elseif self.st == QuestMiniGame2Panel.stat.step1 then
        tickInstance:ClearTick(self)
        self:PlayTweenEffect(false)
        self:StopSEOn()
        self.st = QuestMiniGame2Panel.stat.wait2
    elseif self.st == QuestMiniGame2Panel.stat.wait2 then
        self.tick = tickInstance:CreateTick(0, interval, self.TweenStep2, self)
        self:PlayTweenEffect(true, step2eff)
        self:PlaySEOn("Skill/Tnts_heart_fast")
        self.st = QuestMiniGame2Panel.stat.step2
    elseif self.st == QuestMiniGame2Panel.stat.step2 then
        tickInstance:ClearTick(self)
        self:PlayTweenEffect(false)
        self:StopSEOn()
        self.st = QuestMiniGame2Panel.stat.result
    elseif self.st == QuestMiniGame2Panel.stat.result then
        self:SubmitAndClose()
    end
    self:ShowUI()
end

function QuestMiniGame2Panel:ShowUI()
    if self.st == QuestMiniGame2Panel.stat.wait1 then
        self.title.text = ZhString.QuestMiniGame2_wait1
        self:ShowStep1()
    elseif self.st == QuestMiniGame2Panel.stat.step1 then
        self.title.text = ZhString.QuestMiniGame2_step1
    elseif self.st == QuestMiniGame2Panel.stat.wait2 then
        self.title.text = ZhString.QuestMiniGame2_wait2
        self:ShowStep2()
    elseif self.st == QuestMiniGame2Panel.stat.step2 then
        self.title.text = ZhString.QuestMiniGame2_step2
    elseif self.st == QuestMiniGame2Panel.stat.result then
        self:ShowResult()
    end
end

function QuestMiniGame2Panel:OnEnter()
    QuestMiniGame2Panel.super.OnEnter(self)
    self.questData = self.viewdata.viewdata
    self.step1Cycle = self.questData and self.questData.params and self.questData.params.step1cycle
        or num
    self.step2Cycle = self.questData and self.questData.params and self.questData.params.step2cycle
        or num
    self.transrate = self.questData and self.questData.params and self.questData.params.transrate
        or 100
    self.st = QuestMiniGame2Panel.stat.wait1
    self.result = false
    len = self.step2Bg.width
    posx2 = len - num2
    self:ShowUI()
end

function QuestMiniGame2Panel:OnExit()
    if self.result then

    end
    QuestMiniGame2Panel.super.OnExit(self)
    tickInstance:ClearTick(self)
    self.tick = nil
    self:StopSEOn()
end

function QuestMiniGame2Panel:ShowStep1()
    self.step2:SetActive(false)
    self.step1Slider.value = 0
end

function QuestMiniGame2Panel:ShowStep2()
    self.step2:SetActive(true)
    self.arrow.transform.localPosition = LuaGeometry.GetTempVector3(num2, -15, 0)
    local step1val = self.step1Slider.value
    local width = math.clamp(step1val * self.transrate, num3 * len / 100, num4 * len / 100)
    self.step2Center.width = width
    math.randomseed(((tostring(os.time()))):reverse():sub(1, 6))
    local px = math.random(num2 + width / 2, posx2 - width / 2)
    self.step2Center.transform.localPosition = LuaGeometry.GetTempVector3(px, 0, 0)
    self.step1Slider.value = 0
end

function QuestMiniGame2Panel:ShowResult()
    local hwidth = self.step2Center.width / 2
    local posx = self.arrow.transform.localPosition.x
    local centerx = self.step2Center.transform.localPosition.x
    self.result = centerx - hwidth <= posx and posx <= centerx + hwidth
    if self.result then
        self.title.text = ZhString.QuestMiniGame2_result_win
    else
        self.title.text = ZhString.QuestMiniGame2_result_fail
    end
    local se = self.result and "Common/cook_get" or "Common/cook_fail"
    self:PlayUISound(se)
end

function QuestMiniGame2Panel:TweenStep1()
    local val = self.step1Slider.value
    if 1 <= val then
        self.add = -1
    elseif val <= 0 then
        self.add = 1
    end
    self.step1Slider.value = math.clamp(val + self.add * 2 * interval / self.step1Cycle, 0, 1)
end

function QuestMiniGame2Panel:TweenStep2()
    local posx = self.arrow.transform.localPosition.x
    if posx2 <= posx then
        self.add = -1
    elseif posx <= num2 then
        self.add = 1
    end
    self.arrow.transform.localPosition = LuaGeometry.GetTempVector3(posx + self.add * 2 * interval
            / self.step2Cycle * (posx2 - num2),
        -15, 0)
end

function QuestMiniGame2Panel:CloseSelf()
    self:SubmitAndClose()
end

function QuestMiniGame2Panel:SubmitAndClose()
    if self.result then
        if not self.questData
            or not self.questData.scope
            or not self.questData.id
            or not self.questData.staticData
            or not self.questData.staticData.FinishJump then
            redlog("钓鱼小游戏：任务数据有误")
        else
            QuestProxy.Instance:notifyQuestState(self.questData.scope, self.questData.id,
                self.questData.staticData.FinishJump)
        end
    elseif not self.questData
        or not self.questData.scope
        or not self.questData.id
        or not self.questData.staticData
        or not self.questData.staticData.FailJump then
        redlog("钓鱼小游戏：任务数据有误")
    else
        QuestProxy.Instance:notifyQuestState(self.questData.scope, self.questData.id,
            self.questData.staticData.FailJump)
    end
    self.super.CloseSelf(self)
end

function QuestMiniGame2Panel:PlayTweenEffect(show, effId)
    if self.uiEffect then
        self.uiEffect:SetActive(false)
    end
    if show then
        self:PlayUIEffect(effId, self.bar, false,
            function(go, args, assetEffect)
                self.uiEffect = assetEffect
                local childtrans = go.transform:GetChild(0)
                if childtrans then
                    childtrans.transform.localPosition = LuaGeometry.GetTempVector3(60, 5.5, 0)
                    childtrans.transform.localScale = LuaGeometry.GetTempVector3(151, 155, 0)
                end
            end)
    end
end

local tempV3 = LuaVector3.Zero

function QuestMiniGame2Panel:PlaySEOn(sePath)
    if self.audioSource == nil then
        local clip = AudioUtility.GetAudioClip(sePath)
        self.audioSource = AudioHelper.PlayLoop_At(clip, 0, 0, 0, 0, AudioSourceType.UI);
        ((FunctionBGMCmd.Me())):StartSolo()
    end
end

function QuestMiniGame2Panel:StopSEOn()
    if self.audioSource ~= nil then
        ((FunctionBGMCmd.Me())):EndSolo()
        self.audioSource:Stop()
        self.audioSource = nil
    end
end
