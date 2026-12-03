-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/FunctionSystem/Logic/Creature/NCreatureWithPropUserdata_Client.txt

function NCreatureWithPropUserdata:Client_NoMove(v)
    local p = self.data:AddClientProp("NoMove", v and 1 or -1)
    self.data.noMove = self.data:PlusClientProp(p)
    redlog("Client_NoMove", v, p, self.data.noMove)
end

function NCreatureWithPropUserdata:Client_NoAttack(v)
    local p = self.data:AddClientProp("NoAttack", v and 1 or -1)
    self.data.noAttack = self.data:PlusClientProp(p)
end

function NCreatureWithPropUserdata:Client_NoAttacked(v)
    local p = self.data:AddClientProp("NoAttacked", v and 1 or -1)
    self.data.noAttacked = self.data:PlusClientProp(p)
end

function NCreatureWithPropUserdata:Client_NoRelive(noRelive)
    self.data.noRelive = self.data.noRelive + noRelive
end

function NCreatureWithPropUserdata:Client_NoAction(v)
    local data = self.data
    local noAction = self.data.noAction
    data.noAction = noAction + (v and 1 or -1)
    if self.data:NoAction() then
        self.assetRole:MoveActionStopped()
    end
end

function NCreatureWithPropUserdata:Client_NoMoveAction(v)
    local data = self.data
    local noMoveAction = self.data.noMoveAction
    data.noMoveAction = noMoveAction + (v and 1 or -1)
    if self.data:NoMoveAction() then
        self.assetRole:MoveActionStopped()
    end
end

function NCreatureWithPropUserdata:Client_NoRotate(v)
    self.data.noRotate = (self.data.noRotate or 0) + (v and 1 or -1)
end
