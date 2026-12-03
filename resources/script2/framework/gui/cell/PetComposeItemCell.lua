-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/PetComposeItemCell.txt

local BaseCell = autoImport("BaseCell")
PetComposeItemCell = class("PetComposeItemCell", BaseCell)

local function IsContractPet(petid)
    local petData = petid and Table_Pet and Table_Pet[petid]
    return petData ~= nil
        and petData.ContractSkill ~= nil
        and petData.ContractSkill[1] ~= nil
        and petData.ContractSkill[2] ~= nil
end

function PetComposeItemCell:Init()
    self:InitView()
    self:AddCellClickEvent()
end

function PetComposeItemCell:InitView()
    self.pos = self:FindGO("Item")
    self.chooseFlag = self:FindGO("Choose")
    self.icon = self:FindComponent("Icon", UISprite)
    self.starGrid = self:FindComponent("StarGrid", UIGrid)
    self.starPrefab = self:FindGO("StarPrefab")
    self.contractIcon = self:FindComponent("ContractIcon", UISprite)
end

function PetComposeItemCell:SetData(data)
    self.data = data
    self.starObj = {}
    if data then
        self:Show(self.pos)
        IconManager:SetNpcMonsterIconByID(data, self.icon)
        self:SetContractIcon(data)
    else
        self:SetContractIcon()
        self:Hide(self.pos)
    end
end

function PetComposeItemCell:SetContractIcon(petid)
    if self.contractIcon == nil then
        return
    end
    self.contractIcon.gameObject:SetActive(IsContractPet(petid))
end

function PetComposeItemCell:SetStar()
    if not self.data then
        return
    end
    local star = self.data
    local childCount = self.starGrid.gameObject.transform.childCount
    for i = 1, childCount - 1 do
        local trans = self.starGrid.gameObject.transform:GetChild(i)
        self:Hide(trans.gameObject)
    end
    for i = 1, star do
        local obj = self.starObj[i]
        if obj then
            obj:SetActive(true)
        else
            local starObj = self:CopyGameObject(self.starPrefab)
            starObj:SetActive(true)
            starObj.transform:SetParent(self.starGrid.gameObject.transform)
            starObj.name = string.format("starSymbol%02d", star)
            self.starObj[i] = starObj
        end
    end
    self.starGrid:Reposition()
end

function PetComposeItemCell:SetChoose(chooseId)
    self.chooseId = chooseId
    self:UpdateChoose()
end

function PetComposeItemCell:UpdateChoose()
    if not self.data or not self.chooseId or self.data ~= self.chooseId then
        self.chooseFlag:SetActive(false)
    else
        self.chooseFlag:SetActive(true)
    end
end
