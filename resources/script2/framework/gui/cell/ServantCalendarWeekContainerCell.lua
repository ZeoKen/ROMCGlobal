-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/ServantCalendarWeekContainerCell.txt

autoImport("ServantWeekIntervalCell")
ServantCalendarWeekContainerCell = class("ServantCalendarWeekContainerCell", ItemCell)

function ServantCalendarWeekContainerCell:Init()
    self:InitView()
end

function ServantCalendarWeekContainerCell:InitView()
    local grid = self.gameObject:GetComponent(UIGrid)
    self.weekIntervalCtl = UIGridListCtrl.new(grid, ServantWeekIntervalCell,
        "ServantWeekIntervalCell")
end

function ServantCalendarWeekContainerCell:SetData(data)
    self.data = data
    if not data then
        self:Hide(self.gameObject)
        return
    end
    self:Show(self.gameObject)
    local displayData = data:GetWeekDisplayData()
    if displayData then
        self.weekIntervalCtl:ResetDatas(displayData)
        return
    else
        return
    end
end

function ServantCalendarWeekContainerCell:UpdatePic(url, bytes)
    local cells = self.weekIntervalCtl:GetCells()
    for i = 1, #cells do
        cells[i]:UpdatePic(url, bytes)
    end
end

function ServantCalendarWeekContainerCell:OnCellDestroy()
    self.weekIntervalCtl:Destroy()
end
