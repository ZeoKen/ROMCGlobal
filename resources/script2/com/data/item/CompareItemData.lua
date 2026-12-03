-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Item/CompareItemData.txt

autoImport("ItemData")
CompareItemData = class("CompareItemData", ItemData)

function CompareItemData:ctor(id, staticId)
    CompareItemData.super.ctor(self, id, staticId)
end

function CompareItemData:SetComparedSite(site)
    self.site = site
end
