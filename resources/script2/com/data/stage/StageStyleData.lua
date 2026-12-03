-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Stage/StageStyleData.txt

StageStyleData = class("StageStyleData")

function StageStyleData:ctor(type, id)
    self.staticdata = Table_StageParts[id]
    self.stagePart = type
    self.partID = id
    if self.staticdata then
        self.name = self.staticdata.NameZh
        self.picPath = self.staticdata.picture
    else
        self.name = ""
        self.picPath = ""
    end
end

function StageStyleData:GetName()
    return self.name
end
