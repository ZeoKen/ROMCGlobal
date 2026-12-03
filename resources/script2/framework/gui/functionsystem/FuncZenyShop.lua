-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/FunctionSystem/FuncZenyShop.txt

FuncZenyShop = class("FuncZenyShop")

function FuncZenyShop.Instance()
    if FuncZenyShop.instance == nil then
        FuncZenyShop.instance = FuncZenyShop.new()
    end
    return FuncZenyShop.instance
end

function FuncZenyShop:OpenUI(panel_config)
    if FuncZenyShop.isWindowsZenyShopForbid() then
        MsgManager.ShowMsgByID(28004)
    else
        GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
            { view = panel_config, viewdata = nil })
    end
end

function FuncZenyShop.isWindowsZenyShopForbid()
    local IsWindows = ApplicationInfo.IsWindows()
    if not IsWindows then
        return IsWindows
    end
    return GameConfig.System.openWindowsZenyShop == 0
end

function FuncZenyShop:AddProductPurchase(product_id, purchase_function)
    if self.productPurchase == nil then
        self.productPurchase = {}
    end
    self.productPurchase[product_id] = purchase_function
end

function FuncZenyShop:ClearProductPurchase()
    if self.productPurchase ~= nil then
        TableUtility.TableClear(self.productPurchase)
    end
end

function FuncZenyShop:TryPurchaseProduct(product_id)
    local purchaseFunction = self.productPurchase[product_id]
    if purchaseFunction == nil then
        return false
    end
    purchaseFunction()
    return true
end

function FuncZenyShop:GetMonthlyVIPController()
    return UIViewControllerZenyShop.instance.monthlyVIPController
end

function FuncZenyShop.FormatMilComma(int_number)
    if not int_number then
        return nil
    end
    local isMinus = int_number < 0
    if isMinus then
        int_number = int_number * -1
    end
    local str = tostring(int_number)
    local tab = {}
    local count = 0
    for i = #str, 1, -1 do
        local char = string.sub(str, i, i)
        if char == "." then
            count = 10086
        end
        table.insert(tab, char)
        count = count + 1
        if count == 3 and 1 < i then
            table.insert(tab, ",")
            count = 0
        end
    end
    local result = ""
    for j = #tab, 1, -1 do
        local char = tab[j]
        result = result .. char
    end
    if isMinus then
        result = "-" .. result
    end
    return result
end
