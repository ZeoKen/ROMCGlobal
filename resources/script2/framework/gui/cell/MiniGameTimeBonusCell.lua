-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/MiniGameTimeBonusCell.txt

local BaseCell = autoImport("BaseCell")
MiniGameTimeBonusCell = class("MiniGameTimeBonusCell", BaseCell)
local New = LuaColor.New(0.6470588235294118, 0.9607843137254902, 0.39215686274509803, 1)
local color2 = LuaColor.New(0.8862745098039215, 0.2627450980392157, 0.13725490196078433, 1)

function MiniGameTimeBonusCell:Init()
    self:FindObjs()
end

function MiniGameTimeBonusCell:FindObjs()
    self.number = self:FindComponent("text", UILabel)
end

function MiniGameTimeBonusCell:SetData(data)
    if type(data) ~= "number" or data == 0 then
        self.gameObject:SetActive(false)
    else
        if 0 < data then
            self.number.color = New
            self.number.text = "+" .. math.ceil(math.abs(data)) .. "s"
        else
            self.number.color = color2
            self.number.text = "-" .. math.ceil(math.abs(data)) .. "s"
        end
        self.gameObject:SetActive(true)
        self.timeTick = TimeTickManager.Me():CreateOnceDelayTick(2500,
            function(owner, deltaTime)
                self.gameObject:SetActive(false)
            end,
            self)
    end
end

function MiniGameTimeBonusCell:OnCellDestroy()
    if self.timeTick ~= nil then
        tickMgr:ClearTick(self)
        self.timeTick = nil
    end
end
