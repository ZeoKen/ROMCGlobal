-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/HairStyleCell.txt

local baseCell = autoImport("BaseCell")
HairStyleCell = class("HairStyleCell", baseCell)
local recycleTable = {}
E_Gender = { None = 0, Male = 1, Female = 2 }

function HairStyleCell:Init()
    self.goIcon = self:FindGO("Icon")
    self.spSelected = self:FindGO("Selected"):GetComponent(UISprite)
    self:CancelSelected()
    self.isSelected = false
    self:AddClickEvent(self.gameObject,
        function()
            self:OnClick()
        end)
    if self.headIconCell ~= nil then
        return
    end
    self.headIconCell = HeadIconCell.new()
    self.headIconCell:CreateSelf(self.goIcon)
    do
        local bc = self.headIconCell.gameObject:GetComponent(BoxCollider)
        if bc ~= nil then
            GameObject.Destroy(bc)
        end
        self.headIconCell:SetMinDepth(0)
        self.headIconCell:SetScale(0.66)
    end
end

function HairStyleCell:SetData(data)
    if not data.hairStyleID then
        local hairStyleID = 0
    end
    if not data.hairColorID then
        local hairColorID = 0
    end
    if not data.gender then
        local gender = 0
    end
    if not data.bodyID then
        local bodyID = 0
    end
    self.data = data
    recycleTable.hairID = data.hairStyleID
    recycleTable.haircolor = data.hairColorID
    if data.gender == E_Gender.Male then
        recycleTable.gender = RoleConfig.Gender.Male
    else
        recycleTable.gender = RoleConfig.Gender.Female
    end
    local classConf = Table_Class[data.classID]
    if classConf ~= nil then
        if data.gender == E_Gender.Male then
            recycleTable.bodyID = classConf.MaleBody
        else
            recycleTable.bodyID = classConf.FemaleBody
        end
    end
    if data.gender == E_Gender.Male then
        recycleTable.eyeID = 1
    elseif data.gender == E_Gender.Female then
        recycleTable.eyeID = 2
    end
    self.headIconCell:SetData(recycleTable)
    TableUtility.TableClear(recycleTable)
end

function HairStyleCell:OnClick()
    self:Notify(CreateRoleViewEvent.HairStyleClick,
        { isSelected = not self.isSelected, id = self.data.hairStyleID })
    if self.isSelected then
        self:CancelSelected()
    else
        self:Selected()
    end
end

function HairStyleCell:Selected()
    self.isSelected = true
    self.spSelected.enabled = true
end

function HairStyleCell:CancelSelected()
    self.isSelected = false
    self.spSelected.enabled = false
end
