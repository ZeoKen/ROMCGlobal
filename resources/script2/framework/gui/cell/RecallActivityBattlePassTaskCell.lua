-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/RecallActivityBattlePassTaskCell.txt

autoImport("ActivityBattlePassTaskCell")
RecallActivityBattlePassTaskCell = class("RecallActivityBattlePassTaskCell",
    ActivityBattlePassTaskCell)

function RecallActivityBattlePassTaskCell:SetData(data)
    self.data = data
    if not data then
        return
    end
    do
        local staticData = data.staticData
        if not staticData then
            return
        end
        self.descLabel.text = staticData.Desc
        self.extraDescLabel.text = staticData.Title
        local targetNum = staticData.TargetNum
        local progress = data.process
        self.progressLabel.text = progress .. "/" .. targetNum
        local datas = ReusableTable.CreateArray()
        if staticData.Exp then
            local expItem = 10000351
            local curConfigIndex = RecallActivityBattlePassProxy.Instance:GetCurConfigIndex() or 1
            local gameConfig = GameConfig.RecallActivityBattlePass[curConfigIndex]
            if gameConfig and gameConfig.ExpItem then
                expItem = gameConfig.ExpItem
            end
            local itemData = ItemData.new("Reward", expItem)
            if itemData then
                itemData:SetItemNum(staticData.Exp)
            end
            datas[#datas + 1] = itemData
        end
        self.rewardList:ResetDatas(datas)
        ReusableTable.DestroyAndClearArray(datas)
        local gotoBtn = self.gotoBtn
        local SetActive = gotoBtn.SetActive
        local ok
        if state == RecallActivityBattlePassTaskData.TaskState.PROCESS then
            ok = staticData.Goto and 0 < #staticData.Goto
        else
            ok = false
        end
        SetActive(gotoBtn, ok)
        self.receivedCheck:SetActive(data.state == RecallActivityBattlePassTaskData.TaskState.FINISH)
        self.locker:SetActive(false)
    end
end
