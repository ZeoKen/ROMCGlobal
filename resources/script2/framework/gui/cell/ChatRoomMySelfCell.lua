-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ChatRoomMySelfCell.txt

autoImport("ChatRoomCell")
ChatRoomMySelfCell = reusableClass("ChatRoomMySelfCell", ChatRoomCell)
ChatRoomMySelfCell.rid = ResourcePathHelper.UICell("ChatRoomMySelfCell")
local pos = LuaVector3.Zero()

function ChatRoomMySelfCell:CreateSelf(parent)
    if parent then
        self.gameObject = self:CreateObj(ChatRoomMySelfCell.rid, parent)
    end
    self.chatframeId = nil
end

function ChatRoomMySelfCell:SetData(data)
    ChatRoomMySelfCell.super.SetData(self, data)
    if not self.returnSymbol.activeSelf or not data:IsReturnUser() then
        LuaVector3.Better_Set(pos, LuaGameObject.GetLocalPosition(self.adventureTrans))
        pos[1] = pos.x - self.adventure.printedSize.x - 5
        self.nameTrans.localPosition = pos
    else
        LuaVector3.Better_Set(pos, LuaGameObject.GetLocalPosition(self.adventureTrans))
        pos[1] = pos.x - self.adventure.printedSize.x - 30
        self.nameTrans.localPosition = pos
    end
    local chatframeId = data:GetChatframeId()
    if not chatframeId or chatframeId == 0 then
        for i = 1, 4 do
            self["bgDecorate" .. i .. "_Icon"].gameObject:SetActive(false)
        end
        self.contentSpriteBg.flip = 1
        PictureManager.Instance:SetChatRoomTexture("new-chatroom_bg_2", self.contentSpriteBg)
        self.chatContent.color = LuaColor.black
        self.chatframeId = nil
    else
        if self.chatframeId ~= chatframeId then
            local config = Table_UserChatFrame[chatframeId]
            if config then
                self.contentSpriteBg.flip = 1
                PictureManager.Instance:SetChatRoomTexture(config.BubbleName, self.contentSpriteBg)
                local decorateNameRoot = config.IconName
                for i = 1, 4 do
                    self["bgDecorate" .. i .. "_Icon"].gameObject:SetActive(true)
                    PictureManager.Instance:SetChatRoomTexture(decorateNameRoot .. "_" .. i,
                        self["bgDecorate" .. i .. "_Icon"])
                    self["bgDecorate" .. i .. "_Icon"]:MakePixelPerfect()
                end
                self.chatframeId = chatframeId
                if not config.TextColor or config.TextColor == "" then
                    self.chatContent.color = LuaColor.black
                else
                    local _, color = ColorUtil.TryParseHtmlString(config.TextColor)
                    self.chatContent.color = color
                end
            end
        end
        LuaVector3.Better_Set(pos, -self.contentSpriteBg.width - 27, -15, 0)
        self.bgDecorate1_Icon.transform.localPosition = pos
        LuaVector3.Better_Set(pos, -self.contentSpriteBg.width - 25,
            -self.contentSpriteBg.height - 14, 0)
        self.bgDecorate2_Icon.transform.localPosition = pos
        LuaVector3.Better_Set(pos, 23, -self.contentSpriteBg.height - 10, 0)
        self.bgDecorate3_Icon.transform.localPosition = pos
    end
end
