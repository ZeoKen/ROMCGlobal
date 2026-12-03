-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/Tips/PetAdventureEffTip.txt

autoImport("BaseTip")
PetAdventureEffTip = class("PetAdventureEffTip", BaseTip)
local funDesc = "(宠物等级+好感度)*地图适应"

function PetAdventureEffTip:Init()
    self:FindObj()
    self:InitData()
end

function PetAdventureEffTip:InitData()
    self.contextDatas = {}
    self.funcDesc.text = GameConfig.PetAdventureMinLimit.funDesc or funDesc
end

function PetAdventureEffTip:FindObj()
    self.closecomp = self.gameObject:GetComponent(CloseWhenClickOtherPlace)
    local table = self:FindComponent("Table", UITable)
    self.funcDesc = self:FindComponent("funcDesc", UILabel)
    self.attriCtl = UIGridListCtrl.new(table, TipLabelCell, "TipLabelCell")

    function self.closecomp.callBack(go)
        self:CloseSelf()
    end

    PetAdventureEffTip.super.Init(self)
end

local args = {}
local maxFlag = "(Max)"

function PetAdventureEffTip:SetData(data)
    local data2 = data.itemdata
    local maxEffConfig = data2.maxEffConfig
    self.data = data2
    if not self.data then
        return
    end
    local strFormat = string.format
    local mathFloor = math.floor
    TableUtility.TableClear(self.contextDatas)
    for i = 1, #self.data do
        local petTip = {}
        local cellData = self.data[i]
        args[7] = mathFloor(cellData.lv * 1000) * 0.1
        local value = maxEffConfig[7] and args[7] .. "%" .. maxFlag or args[7] .. "%"
        args[7] = value
        args[8] = mathFloor(cellData.flv * 1000) * 0.1
        local value2 = maxEffConfig[8] and args[8] .. "%" .. maxFlag or args[8] .. "%"
        args[8] = value2
        args[9] = mathFloor(cellData.area * 1000) * 0.1
        local value3 = maxEffConfig[9] and args[9] .. "%" .. maxFlag or args[9] .. "%"
        args[9] = value3
        local lab = strFormat(ZhString.PetAdventure_PetEffTips, cellData.name, args[7], args[8],
            args[9])
        petTip.label = strFormat(ZhString.PetAdventure_TipColor, lab)
        petTip.hideline = true
        self.contextDatas[#self.contextDatas + 1] = petTip
    end
    if not self.data.role then
        self.attriCtl:ResetDatas(self.contextDatas)
        return
    end
    do
        local roletip = {}
        local data3 = self.data.role
        args[1] = mathFloor(data3.refineEff * 1000) * 0.1
        local value = maxEffConfig[1] and args[1] .. "%" .. maxFlag or args[1] .. "%"
        args[1] = value
        args[2] = mathFloor(data3.enchantEff * 1000) * 0.1
        local value2 = maxEffConfig[2] and args[2] .. "%" .. maxFlag or args[2] .. "%"
        args[2] = value2
        args[3] = mathFloor(data3.AstrolabeEff * 1000) * 0.1
        local value3 = maxEffConfig[3] and args[3] .. "%" .. maxFlag or args[3] .. "%"
        args[3] = value3
        args[4] = mathFloor(data3.adventureTitleEff * 1000) * 0.1
        local value4 = maxEffConfig[4] and args[4] .. "%" .. maxFlag or args[4] .. "%"
        args[4] = value4
        args[5] = mathFloor(data3.cardEff * 1000) * 0.1
        local value5 = maxEffConfig[5] and args[5] .. "%" .. maxFlag or args[5] .. "%"
        args[5] = value5
        args[6] = mathFloor(data3.headwearEff * 1000) * 0.1
        local value6 = maxEffConfig[6] and args[6] .. "%" .. maxFlag or args[6] .. "%"
        args[6] = value6
        local lab = strFormat(ZhString.PetAdventure_RoleTip, args[1], args[2], args[3], args[4],
            args[5], args[6])
        roletip.label = strFormat(ZhString.PetAdventure_TipColor, lab)
        roletip.hideline = true
        self.contextDatas[#self.contextDatas + 1] = roletip
        self.attriCtl:ResetDatas(self.contextDatas)
    end
end

function PetAdventureEffTip:AddIgnoreBounds(obj)
    if self.gameObject and self.closecomp then
        self.closecomp:AddTarget(obj.transform)
    end
end

function PetAdventureEffTip:CloseSelf()
    if self.callback then
        self.callback(self.callbackParam)
    end
    ((TipsView.Me())):HideCurrent()
end

function PetAdventureEffTip:DestroySelf()
    if not Slua.IsNull(self.gameObject) then
        GameObject.Destroy(self.gameObject)
    end
end
