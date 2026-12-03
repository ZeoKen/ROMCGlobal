-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Mediator/UIMediator.txt

UIMediator = class("UIMediator", pm.Mediator)

function UIMediator:ctor(mediatorName, viewComponent)
    self.mediatorName = mediatorName
    self.viewComponent = viewComponent
    self:initializeNotifier(GameFacade.Instance.multitonKey)
end

function UIMediator:SetView(viewComponent)
    self.viewComponent = viewComponent
end

function UIMediator:listNotificationInterests()
    if self.viewComponent == nil then
        return {}
    else
        return self.viewComponent:listNotificationInterests()
    end
end

function UIMediator:handleNotification(notification)
    if self.viewComponent == nil then
        return
    else
        return self.viewComponent:handleNotification(notification)
    end
end

function UIMediator:onRegister()

end

function UIMediator:onRemove()

end

function UIMediator:Dispose()
    self.facade:removeMediator(self.mediatorName)
end
