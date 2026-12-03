-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/cell/Guild/GFaithTypeCell.txt

local BaseCell = autoImport("BaseCell")
GFaithTypeCell = class("GFaithTypeCell", BaseCell)

function GFaithTypeCell:Init()
    self.name = self:FindComponent("NameLabel", UILabel)
    self.attriAdd = self:FindComponent("AttriAdd", UILabel)
end

function GFaithTypeCell:SetData(data)
    if not data then
        return
    end
    do
        local sData = data.staticData
        if OverSea.LangManager.Instance().CurSysLang == "Thai" then
            self.name.text = string.format("%s%s", ZhString.GFaithTypeCell_Pray, sData.Name)
        else
            self.name.text = string.format("%s%s", sData.Name, ZhString.GFaithTypeCell_Pray)
        end
        if not sData.AttrIds or not sData.AttrName then
            self.attriAdd.text = ""
        else
            local nowValueMap = GuildFun.calcGuildPrayAttr(sData.id, data.level)
            local attrStrList = {}
            local attrNames = string.split(sData.AttrName, ",")
            for i, attriID in ipairs(sData.AttrIds) do
                local nowValue = nowValueMap[attriID] or 0
                local floorValue = math.floor(nowValue)
                local format, str2, value, str
                if floorValue < nowValue then
                    str = string.format("%s +%.1f", attrNames[i] or "", nowValue)
                    if not str then
                        format = string.format
                        str2 = "%s +%s"
                        value = attrNames[i] or ""
                        str = format(str2, value, floorValue)
                    end
                else
                    format = string.format
                    str2 = "%s +%s"
                    value = attrNames[i] or ""
                    str = format(str2, value, floorValue)
                end
                table.insert(attrStrList, str)
            end
            self.attriAdd.text = table.concat(attrStrList, "\n")
        end
    end
end
