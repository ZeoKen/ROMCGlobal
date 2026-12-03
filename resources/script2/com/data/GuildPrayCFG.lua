-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/GuildPrayCFG.txt

GuildPrayCFG = class("GuildPrayCFG")

function GuildPrayCFG:ctor(data)
    self.id = serviceData.prayid
    self.staticData = Table_Guild_Faith[self.id]
    self.lv = serviceData.praylv
    self.type = serviceData.type
    local serviceAttr = serviceData.attrs
    if not serviceAttr or not (0 < #serviceAttr) then
        self.attrValue = 0
    else
        local attrId = serviceAttr[1].type
        self.attrStaticData = Table_RoleData[attrId]
        self.attrValue = serviceAttr[1].value
    end
    local itemInfo = serviceData.costs
    if itemInfo and 0 < #itemInfo then
        local item = ItemData.new(itemInfo[1].guid, itemInfo[1].id)
        item.num = itemInfo[1].count
        self.itemCost = item
    end
end
