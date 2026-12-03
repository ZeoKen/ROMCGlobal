-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteSharePreviewView.txt

autoImport("ReturnInviteShareView")
ReturnInviteSharePreviewView = class("ReturnInviteSharePreviewView", BaseView)
ReturnInviteSharePreviewView.ViewType = UIViewType.NormalLayer

function ReturnInviteSharePreviewView:Init()
    self:FindObjs()
    self:AddEvts()
    self:InitShow()
end

function ReturnInviteSharePreviewView:FindObjs()
    self.block = self:FindGO("Block")
    self.cardRoot = self:FindGO("CardRoot")
    self.hintLabel = self:FindGO("HintLabel"):GetComponent(UILabel)
    self.copyBtn = self:FindGO("CopyBtn", self.cardRoot)
    local inviteCode = self.viewdata
    if not inviteCode then
        self.inviteCode = inviteCode
        return
    end
    self.inviteCode = self.viewdata.viewdata and self.viewdata.viewdata.InviteCode
end

function ReturnInviteSharePreviewView:AddEvts()
    self:AddClickEvent(self.block,
        function()
            self:CloseSelf()
        end)
    if self.copyBtn then
        self:AddClickEvent(self.copyBtn,
            function()
                if self.inviteCode and self.inviteCode ~= "" then
                    ApplicationInfo.CopyToSystemClipboard(self.inviteCode)
                    MsgManager.ShowMsgByID(40580)
                end
            end)
    end
end

function ReturnInviteSharePreviewView:InitShow()
    self.hintLabel.text = ZhString.ReturnInvite_SharePreviewClose
    local shareConfig = ReturnActivityProxy.Instance:GetInviteShareConfig()
    local bg = self:FindGO("Bg", self.cardRoot)
    if bg then
        PictureManager.Instance:SetReturnInviteTexture(ReturnInviteShareView.GetBgTextureName(shareConfig),
            bg:GetComponent(UITexture))
    end
    ReturnInviteShareView.FillCard(self, self.cardRoot, self.inviteCode, shareConfig)
end
