-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/CupModeForbiddenPro.txt

autoImport("CupModeForbiddenProCell")
CupModeForbiddenPro = class("CupModeForbiddenPro", CoreView)

function CupModeForbiddenPro:ctor(obj)
    CupModeForbiddenPro.super.ctor(self, obj)
    self:FindObjs()
end

function CupModeForbiddenPro:FindObjs()
    self.grid = self:FindGO("Grid"):GetComponent(UIGrid)
    self.listCtl = UIGridListCtrl.new(self.grid, CupModeForbiddenProCell, "CupModeForbiddenProCell")
end

function CupModeForbiddenPro:SetData(data)
    self.data = data
    if not data or not (0 < #data) then
        self.gameObject:SetActive(false)
    else
        self.gameObject:SetActive(true)
        self.listCtl:ResetDatas(data)
    end
end

function CupModeForbiddenPro:OnCellDestroy()
    self.listCtl:Destroy()
end
