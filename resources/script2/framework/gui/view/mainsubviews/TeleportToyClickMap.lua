-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/MainSubviews/TeleportToyClickMap.txt

autoImport("WorldMapMiniMapWindow")
TeleportToyClickMap = class("TeleportToyClickMap", WorldMapMiniMapWindow)
local tempV3 = LuaVector3()

function TeleportToyClickMap:AddMapClick()
    local uiCamera = NGUIUtil:GetCameraByLayername("UI")
    self:AddClickEvent(self.mapTexture.gameObject,
        function(go)
            helplog("TeleportToyClickMap:MapClick")
            if self.lock then
                return
            end
            local inputWorldPos = uiCamera:ScreenToWorldPoint(Input.mousePosition)
            local InverseTransformPointByVector3, InverseTransformPointByVector32, InverseTransformPointByVector33 = LuaGameObject.InverseTransformPointByVector3(self.mapTexture.transform,
                inputWorldPos)
            tempV3[3] = InverseTransformPointByVector33
            tempV3[2] = InverseTransformPointByVector32
            tempV3[1] = InverseTransformPointByVector3
            local p = self:MapPosToScene(tempV3)
            if p then
                local pos = {}
                pos.x = p[1]
                pos.y = p[2]
                pos.z = p[3]
                self.choosePos = p
                self.savedPos = pos
                self:UpdateClickPosIcon(p)
            else
                redlog("p is nil")
            end
        end)
end

function TeleportToyClickMap:UpdateClickPosIcon(pos)
    if self.clickPos then
        helplog("刷新点击位置")
        self:HelpUpdatePos(self.clickPos, self.choosePos)
    else
        self:CreateClickPosIcon()
    end
end

function TeleportToyClickMap:CreateClickPosIcon()
    self.clickPos = self:GetMapSymbol("main_blue_02", 10)
    self:HelpUpdatePos(self.clickPos, self.choosePos)
end
