-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Event_UserRecall/Table_UserRecall_NoviceServer.txt

Table_UserRecall = {
    [1001] = {
        id = 1001,
        Index = 1,
        Type = "SignIn",
        ContinueDay = 30,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [1002] = {
        id = 1002,
        Index = 2,
        Type = "SignIn",
        ContinueDay = 14,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [2001] = {
        id = 2001,
        Index = 1,
        Type = "BattlePass",
        ContinueDay = 30,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [2002] = {
        id = 2002,
        Index = 2,
        Type = "BattlePass",
        ContinueDay = 14,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [3001] = {
        id = 3001,
        Index = 1,
        Type = "WeeklyTask",
        ContinueDay = 30,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [3002] = {
        id = 3002,
        Index = 2,
        Type = "WeeklyTask",
        ContinueDay = 14,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [4001] = {
        id = 4001,
        Index = 1,
        Type = "Fund",
        ContinueDay = 30,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [4002] = {
        id = 4002,
        Index = 2,
        Type = "Fund",
        ContinueDay = 14,
        EndMethod = { "EndByDone", "EndByTime" }
    },
    [5001] = { id = 5001, Index = 1, Type = "Shop", ContinueDay = 14, EndMethod = { "EndByTime" } },
    [5002] = { id = 5002, Index = 2, Type = "Shop", ContinueDay = 7, EndMethod = { "EndByTime" } },
    [6001] = {
        id = 6001,
        Index = 1,
        Type = "CatchUp",
        ContinueDay = 14,
        EndMethod = { "EndByTime" }
    },
    [6002] = {
        id = 6002,
        Index = 2,
        Type = "CatchUp",
        ContinueDay = 7,
        EndMethod = { "EndByTime" }
    },
    [6003] = {
        id = 6003,
        Index = 3,
        Type = "CatchUp",
        ContinueDay = 7,
        EndMethod = { "EndByTime" }
    },
    [6004] = {
        id = 6004,
        Index = 4,
        Type = "CatchUp",
        ContinueDay = 7,
        EndMethod = { "EndByTime" }
    },
    [6005] = {
        id = 6005,
        Index = 5,
        Type = "CatchUp",
        ContinueDay = 7,
        EndMethod = { "EndByTime" }
    },
    [6006] = {
        id = 6006,
        Index = 6,
        Type = "CatchUp",
        ContinueDay = 7,
        EndMethod = { "EndByTime" }
    },
    [7001] = {
        id = 7001,
        Index = 1,
        Type = "MvpCard",
        ContinueDay = 14,
        EndMethod = { "EndByTime" }
    },
    [7002] = {
        id = 7002,
        Index = 2,
        Type = "MvpCard",
        ContinueDay = 7,
        EndMethod = { "EndByTime" }
    }
}
Table_UserRecall_fields = { "id", "Index", "Type", "ContinueDay", "EndMethod" }
return Table_UserRecall
