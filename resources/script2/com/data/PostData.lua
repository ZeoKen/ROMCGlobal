-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PostData.txt

PostData = class("PostData")

function PostData:ctor(mailData)
    self:SetData(mailData)
end

function PostData:SetData(mailData)
    if not mailData then
        return
    end
    self.id = mailData.id
    self.sysid = mailData.sysid
    self.senderid = mailData.senderid
    self.receiveid = mailData.receiveid
    self.emailtype = mailData.type
    self.status = mailData.status
    self.title = mailData.title
    self.sendername = mailData.sender
    self.msg = mailData.msg
    self.time = mailData.time
    self.sendtime = mailData.sendtime
    self.expiretime = mailData.expiretime
    self:SetAttach(mailData.attach)
    self.unread = mailData.status == PostProxy.STATUS.NEW
    self.attachtime = mailData.attachtime
    self:SetFilterData()
    self:SetSortID()
end

function PostData:SetFilterData()
    if self:IsRealAttach() then
        self.FilterIndex = SessionMail_pb.EMAILSTATUS_ATTACH
    elseif not self.unread then
        self.FilterIndex = SessionMail_pb.EMAILSTATUS_READ
    end
end

function PostData:IsMultiChoosenPost()
    local posts = PostProxy.Instance:GetMultiChoosePost()
    return TableUtility.ArrayFindIndex(posts, self.id) ~= 0
end

function PostData:HasPostItems()
    return 0 < #self.postItems
end

function PostData:CheckAttachValid()
    return self:HasPostItems() and not self:IsAttachStatus()
end

function PostData:CheckNoPostAttachValid()
    local ok
    if self:HasPostItems() then
        ok = false
    else
        ok = not self:IsAttachStatus()
    end
    return ok
end

function PostData:IsAttachStatus()
    return SessionMail_pb.EMAILSTATUS_ATTACH == self.status
end

function PostData:IsRealAttach()
    return self:IsAttachStatus() and self:HasPostItems()
end

function PostData:IsVirtualAttach()
    return self:IsAttachStatus() and not self:HasPostItems()
end

function PostData:SetSortID()
    if not self.unread or not self:HasPostItems() then
        if not self.unread or self:HasPostItems() then
            if self:CheckAttachValid() then
                self.sortID = 3
            elseif self:CheckNoPostAttachValid() then
                self.sortID = 4
            elseif self:IsRealAttach() then
                self.sortID = 5
            elseif self:IsVirtualAttach() then
                self.sortID = 6
            else
                self.sortID = 7
            end
        else
            self.sortID = 2
        end
    else
        self.sortID = 1
    end
end

function PostData:SetAttach(blobAttach)
    self.postItems = {}
    if not blobAttach then
        return
    end
    for i = 1, #blobAttach.attachs do
        local mailattach = blobAttach.attachs[i]
        if mailattach.mailid and 0 < mailattach.mailid then
            self.mailid = mailattach.mailid
        end
        if mailattach.type == SessionMail_pb.EMAILATTACHTYPE_REWARD then
            if mailattach.id then
                local postTeamids = ItemUtil.GetRewardItemIdsByTeamId(mailattach.id)
                if postTeamids then
                    for tk, tv in pairs(postTeamids) do
                        local tempItem = ItemData.new("Post", tv.id)
                        tempItem.num = tv.num
                        tempItem.attach = self:IsAttachStatus()
                        if tv.refinelv and tempItem:IsEquip() then
                            tempItem.equipInfo:SetRefine(tv.refinelv)
                        end
                        table.insert(self.postItems, tempItem)
                    end
                end
            end
        elseif mailattach.type == SessionMail_pb.EMAILATTACHTYPE_ITEM then
            for i2 = 1, #mailattach.items do
                local itemInfo = mailattach.items[i2]
                local tempItem = ItemData.new("Post", itemInfo.id)
                tempItem.num = itemInfo.count
                tempItem.attach = self:IsAttachStatus()
                if tempItem:IsCard() then
                    tempItem:SetCardLevel(itemInfo.card_info and itemInfo.card_info.lv or 0)
                end
                table.insert(self.postItems, tempItem)
            end
            for i2 = 1, #mailattach.itemdatas do
                local tempItem = ItemData.new()
                tempItem:ParseFromServerData(mailattach.itemdatas[i2])
                tempItem.attach = self:IsAttachStatus()
                table.insert(self.postItems, tempItem)
            end
        end
    end
end
