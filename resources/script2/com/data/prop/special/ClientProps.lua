-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Prop/Special/ClientProps.txt

autoImport("Props")
ClientProps = class("ClientProps", Props)

function ClientProps:InitProp(propVO)
    local p = Prop.new(propVO)
    self.mProps[propVO.name] = p
    p.value = 0
    return p
end
