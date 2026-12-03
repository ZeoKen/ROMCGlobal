-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Game/GameLauncher.txt

require("Script.Refactory.Header")
LogUtility.Info("!!!!!!!!!!!gamelaunch!!!!!!!!!!!!!")
if nil == g_Game then
    g_Game = Game.Me()
    Debug_LuaMemotry.Start()
end
return Game
