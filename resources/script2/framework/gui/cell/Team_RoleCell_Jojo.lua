-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Team_RoleCell_Jojo.txt

Team_RoleCell_Jojo = class("Team_RoleCell_Jojo", BaseCell)

function Team_RoleCell_Jojo:Init()
    self:FindObjs()
end

function Team_RoleCell_Jojo:FindObjs()
    self.role = self:FindGO("role")
end

function Team_RoleCell_Jojo:SetData(data)
    self.data = data
    self.role:SetActive(not not (data and data ~= "Empty"))
end
