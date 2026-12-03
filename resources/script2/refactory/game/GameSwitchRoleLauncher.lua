-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameSwitchRoleLauncher.txt

require("Script.Refactory.Header")
if nil == g_Game then
    g_Game = Game.Me(Game.Param_SwitchRole)
    Debug_LuaMemotry.Start()
end
return Game
