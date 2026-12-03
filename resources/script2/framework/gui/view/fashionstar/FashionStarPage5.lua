-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/FrameWork/GUI/view/FashionStar/FashionStarPage5.txt

FashionStarPage5 = class("FashionStarPage5", SubView)

function FashionStarPage5:OnShow()
    local gender = Game.Myself.data.userdata:Get(UDEnum.SEX)
    local param = self.container.currentStaticData and self.container.currentStaticData.Param
    local fashionId = param and param.FashionId and param.FashionId[gender]
    if not fashionId then
        return
    end
    local headId = param and param.HeadEquipId and param.HeadEquipId[gender]
    self.container:ChangeBodyPart(fashionId, headId)
end
