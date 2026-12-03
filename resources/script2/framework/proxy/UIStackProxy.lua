-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Proxy/UIStackProxy.txt

UIStackProxy = class("UIStackProxy", pm.Proxy)
UIStackProxy.Instance = nil
UIStackProxy.NAME = "UIStackProxy"

function UIStackProxy:ctor(proxyName, data)
    self.proxyName = proxyName or UIStackProxy.NAME
    if UIStackProxy.Instance == nil then
        UIStackProxy.Instance = self
    end
    if data ~= nil then
        self:setData(data)
    end
    self.uiStack = {}
end

function UIStackProxy:Peek(layerType)
    if not layerType then
        return
    end
    local layerStack = self.uiStack[layerType]
    if not layerStack or type(layerStack) ~= "table" then
        return
    else
        return layerStack[#layerStack]
    end
end

function UIStackProxy:Pop(layerType)
    if not layerType then
        return
    end
    local layerStack = self.uiStack[layerType]
    if not layerStack or type(layerStack) ~= "table" then
        return
    else
        return table.remove(layerStack, #layerStack)
    end
end

function UIStackProxy:Push(layerType, viewData)
    if not layerType then
        return
    end
    if not self.uiStack[layerType] then
        self.uiStack[layerType] = {}
    end
    table.insert(self.uiStack[layerType], viewData)
end

function UIStackProxy:Clear(layerType)

end
