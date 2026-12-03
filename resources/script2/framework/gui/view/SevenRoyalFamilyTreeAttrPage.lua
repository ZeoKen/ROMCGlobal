-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/SevenRoyalFamilyTreeAttrPage.txt

autoImport("SevenRoyalFamilyTreeAttrCell")
SevenRoyalFamilyTreeAttrPage = class("SevenRoyalFamilyTreeAttrPage", SubView)
local ArrayPushBack = TableUtility.ArrayPushBack
local Instance = OverSea.LangManager.Instance()
local isEmpty = StringUtil.IsEmpty

function SevenRoyalFamilyTreeAttrPage:Init()
    self:ReLoadPerferb("view/SevenRoyalFamilyTreeAttrPage")
    self.trans:SetParent(self.container.pageContainer.transform, false)
    self.noneTip = self:FindGO("NoneTip")
    self.listCtrl = ListCtrl.new(self:FindComponent("Table", UITable), SevenRoyalFamilyTreeAttrCell,
        "SevenRoyalFamilyTreeAttrCell")
    self:AddEvents()
end

function SevenRoyalFamilyTreeAttrPage:AddEvents()
    self:AddListenEvt(ServiceEvent.FamilyCmdClueDataNtfFamilyCmd, self.UpdatePage)
    self:AddListenEvt(ServiceEvent.FamilyCmdClueUnlockFamilyCmd, self.UpdatePage)
    self:AddListenEvt(ServiceEvent.FamilyCmdClueRewardFamilyCmd, self.UpdatePage)
end

function SevenRoyalFamilyTreeAttrPage:OnActivate()
    self:UpdatePage()
end

function SevenRoyalFamilyTreeAttrPage:UpdatePage()
    local array = ReusableTable.CreateArray()
    local tmp = ReusableTable.CreateTable()
    local effects, data = ServiceFamilyCmdProxy.Instance:GetUnlockedMapEffectIds()
    for i = 1, #effects do
        data = Table_AssetEffect[ effects[i] ]
        if data then
            self:SplitAndAggregate(data.Desc, tmp)
        end
    end
    for prop, vData in pairs(tmp) do
        data = ReusableTable.CreateTable()
        data.desc, data.value = prop, table.concat(vData)
        ArrayPushBack(array, data)
    end
    self.listCtrl:ResetDatas(array)
    self.noneTip:SetActive(#array == 0)
    for i = 1, #array do
        ReusableTable.DestroyAndClearTable(array[i])
    end
    ReusableTable.DestroyAndClearArray(array)
    for _, list in pairs(tmp) do
        ReusableTable.DestroyAndClearArray(list)
    end
    ReusableTable.DestroyAndClearTable(tmp)
end

function SevenRoyalFamilyTreeAttrPage:SplitAndAggregate(str, tmp)
    if isEmpty(str) or not tmp then
        return
    end
    if not BranchMgr.IsChina() then
        str = Instance:GetLangByKey(str):gsub("＋", "+"):gsub("－", "-")
    end
    for prop, oper, v, percent in string.gmatch(str, "(.+)([+-])(%w+)(%%?)") do
        if not isEmpty(prop) then
            local result = tonumber(v)
            local v2 = result or 0
            if tmp[prop] then
                tmp[prop][2] = tmp[prop][2] + v2
            else
                local list = ReusableTable.CreateArray()
                ArrayPushBack(list, oper or "")
                ArrayPushBack(list, v2)
                ArrayPushBack(list, percent)
                tmp[prop] = list
            end
        end
    end
end
