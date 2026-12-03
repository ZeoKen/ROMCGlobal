-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config/Table_PlotQuest_159.txt

Table_PlotQuest_159 = {
    [1] = { id = 1, Type = "action", Params = { npcuid = 1, id = 21, loop = true } },
    [2] = {
        id = 2,
        Type = "play_effect_scene",
        Params = {
            id = 3,
            path = "Skill/Eff_chase_Puddle_atk",
            pos = { -3.07, -1.8, 0.93 },
            ignoreNavMesh = 1
        }
    },
    [3] = { id = 3, Type = "wait_time", Params = { time = 100 } }
}
Table_PlotQuest_159_fields = { "id", "Type", "Params" }
return Table_PlotQuest_159
