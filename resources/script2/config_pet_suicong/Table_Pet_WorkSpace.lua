-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Pet_SuiCong/Table_Pet_WorkSpace.txt

Table_Pet_WorkSpace = {
    [1] = {
        id = 1,
        Name = "##148990",
        Gate = "Cookroom",
        UnlockMenu = { type = "menu", params = { 1908 } },
        Level = 70,
        Frequency = 30,
        Max_reward = 95,
        Reward = { 3649 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 150 },
        Desc = "##148997",
        Reward_desc = _EmptyTable
    },
    [2] = {
        id = 2,
        Name = "##148998",
        Gate = "Shoproom",
        UnlockMenu = _EmptyTable,
        Level = 45,
        Frequency = 50,
        Max_reward = 55,
        Reward = { 3659 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 30 },
        Desc = "##148987",
        Reward_desc = { [3659] = "##3501281" }
    },
    [3] = {
        id = 3,
        Name = "##142741",
        Gate = "Capraroom",
        UnlockMenu = { type = "menu", params = { 1902 } },
        Level = 45,
        Frequency = 60,
        Max_reward = 60,
        Reward = { 3669 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 15 },
        Desc = "##148985",
        Reward_desc = { [3669] = "##3501282" }
    },
    [4] = {
        id = 4,
        Name = "##145374",
        Gate = "Petroom",
        UnlockMenu = { type = "menu", params = { 1905 } },
        Level = 50,
        Frequency = 60,
        Max_reward = 50,
        Reward = { 3679 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 30 },
        Desc = "##148992",
        Reward_desc = { [3679] = "##296944" }
    },
    [5] = {
        id = 5,
        Name = "##103269",
        Gate = "Foodroom",
        UnlockMenu = { type = "menu", params = { 1906 } },
        Level = 55,
        Frequency = 35,
        Max_reward = 60,
        Reward = { 3689 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 30 },
        Desc = "##148984",
        Reward_desc = { [3689] = "##296941" }
    },
    [6] = {
        id = 6,
        Name = "##117296",
        Gate = "Missroom",
        UnlockMenu = { type = "menu", params = { 9510 } },
        Level = 55,
        Frequency = 25,
        Max_reward = 100,
        Reward = { 3699 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 150 },
        Desc = "##148996",
        Reward_desc = _EmptyTable
    },
    [7] = {
        id = 7,
        Name = "##104450",
        Gate = "Guildroom",
        UnlockMenu = { type = "menu", params = { 1903 } },
        Level = 60,
        Frequency = 45,
        Max_reward = 70,
        Reward = { 3709 },
        Work_limit = { 500010, 500110, 500030 },
        PlayTimeRewardRatio = { 600, 50 },
        Desc = "##148982",
        Reward_desc = { [3709] = "##296943" }
    },
    [8] = {
        id = 8,
        Name = "##148989",
        Gate = "Arenaroom",
        UnlockMenu = { type = "menu", params = { 1904 } },
        Level = 70,
        Frequency = 35,
        Max_reward = 50,
        Reward = { 3719 },
        Work_limit = { 500010, 500110 },
        PlayTimeRewardRatio = { 600, 50 },
        Desc = "##148983",
        Reward_desc = _EmptyTable
    },
    [9] = {
        id = 9,
        Name = "##148986",
        Gate = "Pet_paradise",
        UnlockMenu = _EmptyTable,
        Level = 50,
        Frequency = 3,
        Max_reward = 50,
        Reward = { 3699 },
        Work_limit = _EmptyTable,
        PlayTimeRewardRatio = { 600, 50 },
        Desc = "##148991",
        Reward_desc = _EmptyTable,
        ActID = 25
    }
}
Table_Pet_WorkSpace_fields = {
    "id", "Name", "Gate", "UnlockMenu", "Level", "Frequency", "Max_reward", "Reward", "Work_limit",
    "PlayTimeRewardRatio", "Desc", "Reward_desc", "ActID"
}
return Table_Pet_WorkSpace
