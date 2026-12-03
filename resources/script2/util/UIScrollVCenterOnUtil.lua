-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Util/UIScrollVCenterOnUtil.txt

UIScrollVCenterOnUtil = class("UIScrollVCenterOnUtil")

function UIScrollVCenterOnUtil:ctor(mScrollView)
    if mScrollView then
        self.mScrollView = mScrollView
        self.mTrans = mScrollView.transform
        self:Init()
    end
end

function UIScrollVCenterOnUtil:Init()

end

function UIScrollVCenterOnUtil:Center(target)
    if self:ObjIsNil(target) or self:ObjIsNil(self.mScrollView) then
        return
    end
    if not self.mPanel then
        self.mPanel = self.mScrollView.panel
    end
    if not self.mPanel then
        return false
    end
    if self.mBound ~= self.mScrollView.bounds then
        self.mBound = self.mScrollView.bounds
        local boundSize = self.mBound.size
        local ps = self.mPanel:GetViewSize()
        if boundSize.x > ps.x then
            self.checkBound = Bounds(self.mBound.center,
                Vector3(boundSize.x - ps.x, boundSize.y - ps.y))
        else
            self.checkBound = Bounds(self.mBound.center, Vector3.zero)
        end
    end
    if not self.checkBound then
        return false
    end
    local cp = self.mTrans:InverseTransformPoint(target.position)
    if not self.checkBound:Contains(cp) then
        cp = self.checkBound:ClosestPoint(cp)
    end
    local corners = self.mPanel.worldCorners
    local panelCenter = (corners[3] + corners[1]) * 0.5
    local cc = self.mTrans:InverseTransformPoint(panelCenter)
    local localOffset = cp - cc
    self.mTrans.localPosition = self.mTrans.localPosition - localOffset
    local co = self.mPanel.clipOffset
    self.mScrollView.panel.clipOffset = Vector2(co.x + localOffset.x, co.y + localOffset.y)
    return true
end

function UIScrollVCenterOnUtil:ObjIsNil(obj)
    return Game.GameObjectUtil:ObjectIsNULL(obj)
end
