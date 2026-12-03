-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FunctionSystem/AD/FunctionADBuiltInTyrantdb.txt

FunctionADBuiltInTyrantdb = class("FunctionADBuiltInTyrantdb")
FunctionADBuiltInTyrantdb.instance = nil

function FunctionADBuiltInTyrantdb:Instance()
    if FunctionADBuiltInTyrantdb.instance == nil then
        FunctionADBuiltInTyrantdb.instance = FunctionADBuiltInTyrantdb.new()
    end
    return FunctionADBuiltInTyrantdb.instance
end

function FunctionADBuiltInTyrantdb:ChargeTo3rd(order_id, amounce)
    local currencyType = "RMB"
    local payment = "payment"
    FunctionTyrantdb.Instance:ChargeTo3rd(order_id, amounce, currencyType, payment)
end

function FunctionADBuiltInTyrantdb:OnCreateRole()

end

function FunctionADBuiltInTyrantdb:SendTrackEvent(eventName)
    FunctionTyrantdb.Instance:trackEvent(eventName, nil)
end

function FunctionADBuiltInTyrantdb:SendTrackEventWithProperties(eventName, propertiesTable)

end
