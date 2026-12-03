-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/WarbandWinsCell.txt

local BaseCell = autoImport("BaseCell")
WarbandWinsCell = class("WarbandWinsCell", BaseCell)

function WarbandWinsCell:Init()
    self:FindObj()
end

function WarbandWinsCell:FindObj()
    self.grid = self.gameObject:GetComponent(UIGrid)
    self.stars = {}
    self.stars[1] = self:FindGO("star1")
    self.stars[1]:SetActive(false)
    self.stars[2] = self:FindGO("star2")
    self.stars[2]:SetActive(false)
end

function WarbandWinsCell:SetData(data)
    self.data = data
    if not data or not (0 < data) then
        self.gameObject:SetActive(false)
    else
        self.stars[1]:SetActive(false)
        self.stars[2]:SetActive(false)
        for i = 1, data do
            if self.stars[i] then
                self.stars[i]:SetActive(true)
            end
        end
        self.grid:Reposition()
        self.gameObject:SetActive(true)
    end
end

function WarbandWinsCell:OnDestroy()

end
