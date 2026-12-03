-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Skill/InheritSkillDragCell.txt

autoImport("DragDropCell")
InheritSkillDragCell = class("InheritSkillDragCell", BaseCell)
InheritSkillDragCell.Empty = "InheritSkillDragCell_Empty"

function InheritSkillDragCell:Init()
    self:FindObjs()
end

function InheritSkillDragCell:FindObjs()
    self.icon = self:FindComponent("Icon", UISprite)
    self.skillLevel = self:FindComponent("SkillLevel", UILabel)
    self.bg = self:FindGO("Bg")
    self.costBg = self:FindGO("CostBg")
    self.costLabel = self:FindComponent("Cost", UILabel)
    local dragItem = self.gameObject:GetComponent(UIDragItem)
    self.dragDrop = DragDropCell.new(dragItem, 1)
    self.dragDrop.dragDropComponent.data = self

    function self.dragDrop.dragDropComponent.OnReplace(obj)
        if obj ~= nil then
            self:PlayUISound(AudioMap.UI.SkillBookPlace)
            self:DispatchEvent(DragDropEvent.SwapObj, { source = obj, target = self })
        end
    end

    function self.dragDrop.dragDropComponent.OnDropEmpty(obj)
        if obj.type == UIDragItem.DragDropType.Target or obj.type == UIDragItem.DragDropType.Both then
            self:DispatchEvent(DragDropEvent.DropEmpty, self)
        end
    end

    function self.dragDrop.dragDropComponent.GetObserved()
        return self
    end

    self:AddClickEvent(self.gameObject,
        function()
            self:OnCellClick()
        end)
    self.selectSp = self:FindComponent("Select", UIMultiSprite)
end

function InheritSkillDragCell:SetData(data)
    self.data = data
    if not data or data == InheritSkillDragCell.Empty then
        self.icon.spriteName = nil
        self:SetLevel()
        self.bg:SetActive(true)
        self:SetCost()
        self:UpdateDragable(false)
    else
        IconManager:SetSkillIconByProfess(data.staticData.Icon, self.icon,
            MyselfProxy.Instance:GetMyProfessionType(), true)
        self:SetLevel(data.level)
        self.bg:SetActive(false)
        self:SetCost(data:GetCostPoint())
        self:UpdateDragable(true)
    end
end

function InheritSkillDragCell:SetLevel(level)
    self.skillLevel.text = level and 0 < level and string.format("Lv.%s", level) or ""
end

function InheritSkillDragCell:SetCost(cost)
    if cost then
        self.costBg:SetActive(true)
        self.costLabel.text = cost
    else
        self.costBg:SetActive(false)
    end
end

function InheritSkillDragCell:UpdateDragable(dragable)
    self.dragDrop:SetDragEnable(dragable)
end

function InheritSkillDragCell:OnCellDestroy()
    if self.dragDrop then
        self.dragDrop:OnDestroy()
        TableUtility.TableClear(self.dragDrop)
        self.dragDrop = nil
    end
end

function InheritSkillDragCell:OnCellClick()
    if self.data and self.data ~= InheritSkillDragCell.Empty then
        self:PassEvent(MouseEvent.MouseClick, self)
    end
end

function InheritSkillDragCell:SetSelect(select)
    self.selectSp.gameObject:SetActive(select)
    if not select then
        return
    end
    do
        local isPassive = GameConfig.SkillType[self.data.staticData.SkillType].isPassive
        self.selectSp.CurrentState = isPassive and 1 or 0
        self.selectSp.width = isPassive and 70 or 75
        self.selectSp.height = isPassive and 70 or 75
    end
end
