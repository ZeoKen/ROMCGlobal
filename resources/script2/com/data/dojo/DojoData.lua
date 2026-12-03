-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Dojo/DojoData.txt

DojoData = class("DojoData")

function DojoData:ctor(data)
    self:SetData(data)
end

function DojoData:SetData(data)
    self.id = data.id
    self.isCompleted = false
    self.isChoose = false
end

function DojoData:SetComplete(isCompleted)
    self.isCompleted = isCompleted
end

function DojoData:SetChoose(isChoose)
    self.isChoose = isChoose
end

function DojoData:SetLock(isLock)
    self.isLock = isLock
end

function DojoData:GetLock()
    if self.isLock == nil then
        return DojoProxy.Instance:IsLockById(self.id)
    else
        return self.isLock
    end
end
