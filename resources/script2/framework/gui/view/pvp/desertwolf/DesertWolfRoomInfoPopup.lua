-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/Pvp/DesertWolf/DesertWolfRoomInfoPopup.txt

autoImport("TeamPwsCustomRoomInfoPopup")
DesertWolfRoomInfoPopup = class("DesertWolfRoomInfoPopup", TeamPwsCustomRoomInfoPopup)
DesertWolfRoomInfoPopup.ViewType = UIViewType.PopUpLayer

function DesertWolfRoomInfoPopup:OnSettingClicked()
    if not self:CheckSettingClickValid() then
        return
    end
    local roomData = PvpCustomRoomProxy.Instance:GetCurrentRoomData()
    local mode
    if roomData:IsHost(Game.Myself.data.id) then
        mode = false
    else
        mode = PvpCustomRoomProxy.CreateRoomMode.InRoomPreview
    end
    GameFacade.Instance:sendNotification(UIEvent.JumpPanel,
        {
            view = PanelConfig.DesertWolfCreateRoomPopup,
            viewdata = { roomdata = roomData, mode = mode }
        })
end
