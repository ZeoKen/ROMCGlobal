-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/QuestManualLabelCell.txt

local baseCell = autoImport("BaseCell")
QuestManualLabelCell = class("QuestManualLabelCell", baseCell)

function QuestManualLabelCell:Init()
    self:FindObjs()
end

function QuestManualLabelCell:FindObjs()
    self.subTitle = self:FindGO("SubTitle"):GetComponent(UILabel)
    self.desc = self:FindGO("Desc"):GetComponent(UILabel)
    self.table = self.gameObject:GetComponent(UITable)
end

function QuestManualLabelCell:SetData(data)
    self.data = data
    self.subTitle.text = self.data.QuestName
    local storyDesc = ""
    local dialogData = DialogUtil.GetDialogData(self.data.Mstory[1])
    local indent = UIUtil.GetIndentString()
    storyDesc = storyDesc .. indent .. OverSea.LangManager.Instance():GetLangByKey(dialogData.Text)
    if data.SubTitle ~= nil then
        storyDesc = storyDesc .. "\n"
    end
    self.desc.text = storyDesc
    UIUtil.FitLableSpaceChangeLine(self.desc)
    local gameObject = self.subTitle.gameObject
    gameObject:SetActive(data.SubTitle ~= nil)
    self.table:Reposition()
end
