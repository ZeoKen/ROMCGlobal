-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/ReturnInviteContainerView.txt

ReturnInviteContainerView = class("ReturnInviteContainerView", SubView)

function ReturnInviteContainerView:AddListenEvt(evtname, func)
    self:AddPageListenEvt(self, evtname, func)
end

function ReturnInviteContainerView:AddPageListenEvt(page, evtname, func)
    self.pageEvts = self.pageEvts or {}
    local evts = self.pageEvts[evtname]
    if not evts then
        evts = {}
        self.pageEvts[evtname] = evts
    end
    evts[page] = func
    self.container:AddPageListenEvt(self, evtname, self.HandlePageEvt)
end

function ReturnInviteContainerView:HandlePageEvt(note)
    local evts = self.pageEvts and self.pageEvts[note.name]
    if not evts then
        return
    end
    for page, func in pairs(evts) do
        if func then
            func(page, note)
        end
    end
end
