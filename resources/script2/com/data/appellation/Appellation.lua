-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Appellation/Appellation.txt

Appellation = class("Appellation")

function Appellation:ctor(id, titleType, createTime)
    self:initData()
    self:ResetData(id, titleType, createTime)
end

function Appellation:initData()
    self.id = -1
    self.titleType = -1
    self.createTime = 0
end

function Appellation:ResetData(id, titleType, createTime)
    self.id = id
    self.staticData = Table_Appellation[id]
    if self.staticData then
        self.titleType = titleType
        self.createTime = createTime
        return
    end
    errorLog("Appellation:ResetData:can't find staticData in Table_Appellation by id:" .. (id or 0))
end
