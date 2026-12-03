-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/ZenyShop/UIModelMiyinStrengthen.txt

UIModelMiyinStrengthen = class("UIModelMiyinStrengthen")

function UIModelMiyinStrengthen:Ins()
    if UIModelMiyinStrengthen.ins == nil then
        UIModelMiyinStrengthen.ins = UIModelMiyinStrengthen.new()
    end
    return UIModelMiyinStrengthen.ins
end

local miyinConfID = 5030

function UIModelMiyinStrengthen:GetOwnMiyinCount()
    return BagProxy.Instance:GetItemNumByStaticID(miyinConfID)
end
