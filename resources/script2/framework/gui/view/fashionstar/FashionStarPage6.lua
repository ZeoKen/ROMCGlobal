-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/FashionStar/FashionStarPage6.txt

FashionStarPage6 = class("FashionStarPage6", SubView)

function FashionStarPage6:Init()

end

function FashionStarPage6:OnShow()
    local gender = Game.Myself.data.userdata:Get(UDEnum.SEX)
    local param = self.container.currentStaticData and self.container.currentStaticData.Param
    local fashionId = param and param.FashionId and param.FashionId[gender]
    if not fashionId then
        return
    end
    local headId = param and param.HeadEquipId and param.HeadEquipId[gender]
    self.container:ChangeBodyPart(fashionId, headId)
end
