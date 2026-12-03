-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/UI/FunctionTextureScale.txt

autoImport("TextureScale2")
FunctionTextureScale = class("FunctionTextureScale")
FunctionTextureScale.ins = nil

function FunctionTextureScale:ctor()
    self.idGenerator = 0
    self.queueWillScale = {}
    self.nextFlag = true
    FunctionTextureScale.ins = self
end

function FunctionTextureScale:Scale(texture2D, coefficient, complete_callback)
    local id = self.idGenerator + 1
    local scaleParams = {
        id = id,
        texture2D = texture2D,
        coefficient = coefficient,
        completeCallback = complete_callback
    }
    table.insert(self.queueWillScale, scaleParams)
    return id
end

function FunctionTextureScale:CancelScale(id)
    for i = 1, #self.queueWillScale do
        local scaleParam = self.queueWillScale[i]
        if scaleParam.id == id then
            self.queueWillScale[i] = nil
            break
        end
    end
end

function FunctionTextureScale:Update()
    if self.nextFlag and 0 < #self.queueWillScale then
        local scaleParam = self.queueWillScale[1]
        self:DoScale(scaleParam.texture2D, scaleParam.coefficient, scaleParam.completeCallback)
        self.nextFlag = false
    end
end

local _goTextureScale, _camera, _uiTexture, _screenShotHelper = nil

function FunctionTextureScale:DoScale(texture2D, coefficient, complete_callback)
    local texWidth, texHeight, newTexWidth, newTexHeight, ratio, size
    if _goTextureScale ~= nil then
        texWidth = texture2D.width
        texHeight = texture2D.height
        newTexWidth = texWidth * coefficient
        newTexHeight = texHeight * coefficient
        ratio = newTexWidth / newTexHeight
        _camera.aspect = ratio
        _uiTexture.mainTexture = texture2D
        size = UIManagerProxy.Instance:GetUIRootSize()
        _uiTexture.width = size[1]
        _uiTexture.height = size[2]
        PpLua:SetEnable(false)
        _screenShotHelper:Setting(newTexWidth, newTexHeight, TextureFormat.RGB24, 24,
            ScreenShot.AntiAliasing.None)
        _screenShotHelper:GetScreenShot(function(x)
                _uiTexture.mainTexture = nil
                if complete_callback ~= nil then
                    complete_callback(x)
                end
                table.remove(self.queueWillScale, 1)
                self.nextFlag = true
                PpLua:SetEnable(true)
            end,
            _camera)
        return
    end
    _goTextureScale = Game.AssetManager_UI:CreateAsset(ResourcePathHelper.UIView("TextureScale"),
        UIManagerProxy.Instance.UIRoot.transform)
    _screenShotHelper = _goTextureScale:GetComponent(ScreenShotHelper)
    local transCamera = _goTextureScale.transform:Find("Camera")
    _camera = transCamera:GetComponent(Camera)
    _camera.hideFlags = HideFlags.HideAndDontSave
    _camera.enabled = false
    local Panel = _goTextureScale.transform:Find("Panel")
    local transUITexture = Panel:Find("Texture")
    if transUITexture then
        _uiTexture = transUITexture:GetComponent(UITexture)
        texWidth = texture2D.width
        texHeight = texture2D.height
        newTexWidth = texWidth * coefficient
        newTexHeight = texHeight * coefficient
        ratio = newTexWidth / newTexHeight
        _camera.aspect = ratio
        _uiTexture.mainTexture = texture2D
        size = UIManagerProxy.Instance:GetUIRootSize()
        _uiTexture.width = size[1]
        _uiTexture.height = size[2]
        PpLua:SetEnable(false)
        _screenShotHelper:Setting(newTexWidth, newTexHeight, TextureFormat.RGB24, 24,
            ScreenShot.AntiAliasing.None)
        _screenShotHelper:GetScreenShot(function(x)
                _uiTexture.mainTexture = nil
                if complete_callback ~= nil then
                    complete_callback(x)
                end
                table.remove(self.queueWillScale, 1)
                self.nextFlag = true
                PpLua:SetEnable(true)
            end,
            _camera)
        return
    end
    helplog("if transUITexture then == nil")
end
