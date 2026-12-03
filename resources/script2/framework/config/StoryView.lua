-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/Config/StoryView.txt

autoImport("PlotStoryView")
autoImport("NormalButtonCell")
StoryView = class("StoryView", PlotStoryView)

function StoryView:Init()
    self.collider = self:FindGO("Collider")
    self.collider:SetActive(false)
    self:FindObj_Subtitle()
    self:FindObj_Narrator()
    self.buttonMap = {}
    self:MapEvent()
end
