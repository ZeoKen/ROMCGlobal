-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/AstrolabeAskForConvertPopUp.txt

AstrolabeAskForConvertPopUp = class("AstrolabeAskForConvertPopUp", BaseView)
AstrolabeAskForConvertPopUp.ViewType = UIViewType.PopUpLayer

function AstrolabeAskForConvertPopUp:Init()
    self:AddButtonEvent("ConfirmBtn",
        function()
            if self.confirmFunc then
                self.confirmFunc()
            end
            self:CloseSelf()
        end)
    local grid = self:FindComponent("ConvertGrid", UIGrid)
    self.ctl = UIGridListCtrl.new(grid, AstrolabeMaterilaCell, "AstrolabeMaterilaCell")
end

function AstrolabeAskForConvertPopUp:OnEnter()
    AstrolabeAskForConvertPopUp.super.OnEnter(self)
    local viewData = self.viewdata.viewdata
    if not viewData or not viewData.convert then
        self:CloseSelf()
        return
    end
    self.confirmFunc = viewData.confirmFunc
    self:UpdateConvert(viewData.convert)
end

local data = {}

local function addReusableDataElement(id, num)
    if not num then
        num = 0
    end
    local t = ReusableTable.CreateArray()
    TableUtility.ArrayPushBack(t, id)
    TableUtility.ArrayPushBack(t, num)
    TableUtility.ArrayPushBack(data, t)
end

local function clearData()
    for _, t in pairs(data) do
        ReusableTable.DestroyAndClearArray(t)
    end
    TableUtility.TableClear(data)
end

function AstrolabeAskForConvertPopUp:UpdateConvert(convertData)
    local item = convertData[AstrolabeProxy.ContributeItemId]
    local goldMedal = convertData[AstrolabeProxy.GoldMedalItemId]
    if item and 0 < item then
        addReusableDataElement(AstrolabeProxy.ContributeItemId, item)
        addReusableDataElement(AstrolabeProxy.BindedContributeItemId, item)
    end
    if goldMedal and 0 < goldMedal then
        addReusableDataElement(AstrolabeProxy.GoldMedalItemId, goldMedal)
        addReusableDataElement(AstrolabeProxy.BindedGoldMedalItemId, goldMedal)
    end
    self.ctl:ResetDatas(data)
    clearData()
    local cells = self.ctl:GetCells()
    for _, cell in pairs(cells) do
        cell:SetLabelColor(ColorUtil.NGUIDeepGray)
        cell:SetIconSize(48)
    end
end
