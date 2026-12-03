-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameObjectManagers/GOManager_WeddingPhotoFrame.txt

autoImport("GOManager_ScenePhotoFrame")
GOManager_WeddingPhotoFrame = class("GOManager_WeddingPhotoFrame", GOManager_ScenePhotoFrame)

function GOManager_WeddingPhotoFrame:OnClick(obj)
    local renderer = self.renderers[obj.ID]
    helplog("OnClick")
    if nil == renderer then
        Game.WeddingWallPicManager:ClickFrame(obj.ID, obj)
    else
        Game.WeddingWallPicManager:ClickFrame(obj.ID, renderer)
    end
end
