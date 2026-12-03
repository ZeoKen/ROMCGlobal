-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Creature/NFollowNpc.txt

NFollowNpc = reusableClass("NFollowNpc", NNpc)

function NFollowNpc:DoConstruct(asArray, data)
    redlog("NFollowNpc:DoConstruct")
    NFollowNpc.super.DoConstruct(self, asArray, data)
    if self.ai then
        self.ai:Deconstruct(self)
    end
    self.ai = AI_CreatureFollowNpc.new()
    self.ai:Construct(self)
end
