-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/SignIn21UnlockMenuCell.txt

local baseCell = autoImport("BaseCell")
SignIn21UnlockMenuCell = class("SignIn21UnlockMenuCell", baseCell)

function SignIn21UnlockMenuCell:Init()
    self.icon = self:FindComponent("Icon", UISprite)
    self.label = self:FindComponent("Label", UILabel)
    self:AddButtonEvent("GotoBtn",
        function()
            if self.data then
                self:PassEvent(ServantRaidStatEvent.GoToBtnClick, self.data)
                return
            else
                return
            end
        end)
end

function SignIn21UnlockMenuCell:SetData(data)
    self.data = data
    if data then
        self.label.text = data.Title
        IconManager:SetUIIcon(data.Icon, self.icon)
        return
    else
        return
    end
end
