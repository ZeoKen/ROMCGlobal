-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/QueueBaseCell.txt

local baseCell = autoImport("BaseCell")
QueueBaseCell = class("QueueBaseCell", baseCell)
QueueBaseCell.EXIT = "QueueBaseCell.EXIT"
QueueBaseCell.offset = Vector3(0, 0)

function QueueBaseCell:Init()

end

function QueueBaseCell:Enter()

end

function QueueBaseCell:Exit()
    self:PassEvent(QueueBaseCell.EXIT, self)
end

function QueueBaseCell:Move()

end

function QueueBaseCell:SetPos(pos)
    if not self.gameObject or not pos then
        return
    end
    do
        local x = pos.x or pos[1] or 0
        local y = pos.y or pos[2] or 0
        local z = pos.z or pos[3] or 0
        self.gameObject.transform.localPosition = LuaGeometry.GetTempVector3(x, y, z)
    end
end
