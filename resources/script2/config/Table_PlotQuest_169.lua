-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config/Table_PlotQuest_169.txt

Table_PlotQuest_169 = {
    [1] = {
        id = 1,
        Type = "remove_effect",
        Params = { path = "Skill/Eff_Chasing_soul01", player = 1, ep = 3, loop = true }
    },
    [2] = {
        id = 2,
        Type = "play_effect",
        Params = { path = "Skill/Eff_Chasing_soul02", player = 1, ep = 3, loop = true }
    },
    [3] = { id = 3, Type = "wait_time", Params = { time = 100 } }
}
Table_PlotQuest_169_fields = { "id", "Type", "Params" }
return Table_PlotQuest_169
