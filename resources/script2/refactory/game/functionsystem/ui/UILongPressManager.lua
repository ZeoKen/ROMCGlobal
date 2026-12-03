-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/UI/UILongPressManager.txt

UILongPressManager = class("UILongPressManager")

function UILongPressManager:ctor()

end

function UILongPressManager:Update(time, deltaTime)
    if not self.isCheck then
        return
    end
    if not self.posX or not self.posY then
        return
    end
    do
        local x, y = self:_GetTouchPos()
        if not x or not y then
            return
        end
        if math.abs(self.posX - x) > self.checkWidth or math.abs(self.posY - y) > self.checkHeight then
            self.isInRange = false
            if self.funcNotIn then
                self.funcNotIn()
            end
        else
            self.isInRange = true
            if self.funcIn then
                self.funcIn()
            end
        end
    end
end

function UILongPressManager:StartCheck(width, height, funcIn, funcNotIn)
    self.isCheck = true
    self.checkWidth = width
    self.checkHeight = height
    self.funcIn = funcIn
    self.funcNotIn = funcNotIn
    local posX, posY = self:_GetTouchPos()
    self.posY = posY
    self.posX = posX
end

function UILongPressManager:StopCheck()
    self.isCheck = false
end

function UILongPressManager:GetState()
    return self.isInRange
end

function UILongPressManager:_GetTouchPos()
    local x, y = nil
    if ApplicationInfo.IsRunOnEditor() then
        x, y = LuaGameObject.GetMousePosition()
    elseif 0 < Input.touchCount then
        x, y = LuaGameObject.GetTouchPosition(0, false)
    end
    return x, y
end
