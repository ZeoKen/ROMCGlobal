-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/DisneySongCell.txt

local BaseCell = autoImport("BaseCell")
DisneySongCell = class("DisneySongCell", BaseCell)
local _SongStateSP = { "Disney_stage_icon_song2", "Disney_stage_icon_song1" }

function DisneySongCell:Init()
    self.songLab = self:FindComponent("SongLab", UILabel)
    self.selected = self:FindGO("Selected")
    self.songStateSp = self:FindComponent("State", UISprite)
    self.bg = self:FindGO("Bg")
    self:SetEvent(self.bg,
        function()
            self:PassEvent(MouseEvent.MouseClick, self)
        end)
end

function DisneySongCell:SetData(data)
    self.data = data
    if data then
        self.gameObject:SetActive(true)
        self.songLab.text = data.Name
        self:UpdateChoose()
        return
    end
    self.gameObject:SetActive(false)
end

function DisneySongCell:SetChooseId(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function DisneySongCell:UpdateChoose()
    if nil == self.selected then
        return
    end
    if not self.chooseId or not self.data or self.data.id ~= self.chooseId then
        self.selected:SetActive(false)
        self.songStateSp.spriteName = _SongStateSP[2]
    else
        self.selected:SetActive(true)
        self.songStateSp.spriteName = _SongStateSP[1]
    end
end
