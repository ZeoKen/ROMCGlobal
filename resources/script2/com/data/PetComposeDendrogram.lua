-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/PetComposeDendrogram.txt

local COMPOSE_MAX_PET = 3
MaterialItemPart = class("MaterialItemPart")

function MaterialItemPart:ctor(entry, uiIndex, materialIdx, needRecursive)
    self.entry = entry
    self.itemid = entry.id or entry[1]
    local needCount = entry.count
    if needCount then
        self.needCount = needCount
        self.index = uiIndex
        self.materialIdx = materialIdx
        self.__cname = "MaterialItemPart"
        self.needRecursive = needRecursive
        return
    end
    self.needCount = entry[2] or 1
    self.index = uiIndex
    self.materialIdx = materialIdx
    self.__cname = "MaterialItemPart"
    self.needRecursive = needRecursive
end

DendrogramPart = class("DendrogramPart")

function DendrogramPart:ctor(csv, index, needRecursive)
    self.rootCsv = csv
    self.root = csv.id
    self.index = index
    self.needRecursive = needRecursive
end

function DendrogramPart:SetIndex(var)
    self.index = var
end

PetComposeDendrogram = class("PetComposeDendrogram")

function PetComposeDendrogram:ctor(rootId, recursiveFlag)
    self.rootId = rootId
    self.csv = Table_PetCompose[rootId]
    self.interval = nil
    self.uiData = {}
    self.needRecursive = recursiveFlag
    if self.csv then
        self.node = {}
        self:RecursiveNode(rootId)
    else
        self.node = nil
    end
end

function PetComposeDendrogram:RecursiveNode(rootid)
    local csv = self.csv
    if csv.MaterialItem then
        for mi = 1, #csv.MaterialItem do
            local entry = csv.MaterialItem[mi]
            if entry then
                if entry.id or entry[1] then
                    local index = #self.uiData + 1
                    self.uiData[index] = MaterialItemPart.new(entry, index, mi, self.needRecursive)
                end
            end
        end
    end
    for i = 1, COMPOSE_MAX_PET do
        local materialPet = csv["MaterialPet" .. i]
        local childId = materialPet and materialPet.id
        if childId then
            local index = #self.uiData + 1
            if not self.needRecursive or not Table_PetCompose[childId] then
                self.node[childId] = DendrogramPart.new(materialPet, i, self.needRecursive)
                self.uiData[index] = DendrogramPart.new(materialPet, i, self.needRecursive)
            else
                self.node[childId] = self:Clone(childId)
                self.uiData[index] = self:Clone(childId)
            end
        end
    end
end

function PetComposeDendrogram:GetUIData()
    return self.uiData
end

function PetComposeDendrogram:GetNode(id)
    if nil == self.node then
        return nil
    else
        return self.node[id]
    end
end

function PetComposeDendrogram:SetIndex(var)
    self.index = var
end

function PetComposeDendrogram:GetNodeCount()
    if not self.node then
        return 0
    end
    local c = 0
    for childID, value in pairs(self.node) do
        c = c + 1
    end
    return c
end

function PetComposeDendrogram:GetChildNodeCount(id)
    local nodeData = self:GetNode(id)
    if not nodeData then
        return 0
    end
    if nodeData.__cname == "PetComposeDendrogram" then
        return nodeData:GetNodeCount()
    else
        return 0
    end
end

function PetComposeDendrogram:GetNodeLevel()
    if not self.node then
        return 0
    end
    local level = 1
    for id, value in pairs(self.node) do
        if value.__cname == "PetComposeDendrogram" then
            level = level + 1
        end
    end
    return level
end

function PetComposeDendrogram:Clone(rootid)
    return PetComposeDendrogram.new(rootid, self.needRecursive)
end

function PetComposeDendrogram:SetInterval(...)

end
