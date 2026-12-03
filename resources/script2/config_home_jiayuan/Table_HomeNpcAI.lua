-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Home_JiaYuan/Table_HomeNpcAI.txt

Table_HomeNpcAI = {
    [1] = {
        id = 1,
        Content = {
            { patrolType = 1, times = 1, animTime = 4, talkId = 322268, walkAnimName = "roam" },
            { patrolType = 1, times = 3, animTime = 3, walkAnimName = "roam" },
            {
                patrolType = 1,
                times = 1,
                animTime = 4,
                animName = "functional_action3",
                talkId = 322278,
                walkAnimName = "roam"
            },
            { patrolType = 5, times = 1, animTime = 10, animName = "state1001", talkId = 322276 },
            {
                patrolType = 1,
                times = 10,
                animTime = 15,
                animName = "state1001",
                walkAnimName = "roam"
            },
            { patrolType = 5, times = 1, animTime = 3, talkId = 322277 },
            { patrolType = 1, times = 3, animTime = 3, walkAnimName = "roam" },
            {
                patrolType = 2,
                times = 1,
                animTime = 30,
                fromType = 931,
                toType = 901,
                animName = "wait",
                walkAnimName = "roam",
                interactid = 30002,
                offTime = 29
            },
            { patrolType = 1, times = 1, animTime = 1, emoji = 9, walkAnimName = "roam" },
            {
                patrolType = 2,
                times = 1,
                animTime = 36,
                fromType = 905,
                toType = 945,
                animName = "wait",
                walkAnimName = "roam",
                interactid = 30015,
                offTime = 35
            },
            { patrolType = 1, times = 1, animTime = 1, walkAnimName = "roam" },
            {
                patrolType = 2,
                times = 1,
                animTime = 30,
                fromType = 905,
                toType = 906,
                animName = "wait",
                walkAnimName = "roam",
                interactid = 30007,
                offTime = 29
            },
            {
                patrolType = 1,
                times = 1,
                animTime = 1,
                jumpTo = 7,
                jumpCount = 3,
                walkAnimName = "roam"
            }
        },
        FollowAI = {
            { patrolType = 4, followTime = 4, emoji = 2, talkId = 322271, walkAnimName = "roam" }
        },
        IsLoop = 1
    },
    [2] = {
        id = 2,
        Content = {
            { patrolType = 1, times = 1, animTime = 4, talkId = 322268, walkAnimName = "roam" },
            { patrolType = 1, times = 10, animTime = 1, walkAnimName = "roam" },
            { patrolType = 5, times = 1, animTime = 3, talkId = 322273 },
            {
                patrolType = 2,
                times = 1,
                animTime = 61,
                fromType = 901,
                toType = 905,
                animName = "wait",
                emoji = 36,
                jumpTo = 1,
                jumpCount = 2,
                walkAnimName = "roam",
                interactid = 30011,
                offTime = 60
            },
            { patrolType = 1, times = 3, animTime = 1, walkAnimName = "roam" },
            {
                patrolType = 2,
                times = 1,
                animTime = 61,
                fromType = 901,
                toType = 938,
                animName = "functional_action2",
                emoji = 19,
                walkAnimName = "roam",
                offTime = 60
            },
            { patrolType = 5, times = 1, animTime = 3, animName = "wait", emoji = 11 },
            {
                patrolType = 1,
                times = 10,
                animTime = 5,
                animName = "state1001",
                emoji = 9,
                walkAnimName = "roam"
            },
            {
                patrolType = 2,
                times = 1,
                animTime = 61,
                fromType = 902,
                toType = 901,
                emoji = 2,
                walkAnimName = "roam",
                interactid = 30002,
                offTime = 60
            },
            { patrolType = 1, times = 10, animTime = 1, walkAnimName = "roam" },
            {
                patrolType = 2,
                times = 1,
                animTime = 61,
                fromType = 902,
                toType = 945,
                walkAnimName = "roam"
            }
        },
        FollowAI = _EmptyTable,
        IsLoop = 1
    },
    [3] = {
        id = 3,
        Content = {
            { patrolType = 1, times = 1, animTime = 4, talkId = 322268, walkAnimName = "roam" },
            { patrolType = 1, times = 1, animTime = 1, walkAnimName = "roam" },
            {
                patrolType = 5,
                times = 1,
                animTime = 3,
                animName = "functional_action3",
                talkId = 322274
            },
            {
                patrolType = 2,
                times = 1,
                animTime = 61,
                fromType = 902,
                toType = 901,
                walkAnimName = "roam",
                interactid = 30002,
                offTime = 60
            },
            { patrolType = 1, times = 10, animTime = 1, walkAnimName = "roam" },
            {
                patrolType = 1,
                times = 10,
                animTime = 6,
                animName = "state1001",
                emoji = 9,
                walkAnimName = "roam"
            },
            {
                patrolType = 5,
                times = 1,
                animTime = 3,
                animName = "functional_action3",
                talkId = 322273
            },
            {
                patrolType = 2,
                times = 1,
                animTime = 61,
                fromType = 901,
                toType = 905,
                walkAnimName = "roam",
                interactid = 30011,
                offTime = 60
            },
            {
                patrolType = 1,
                times = 10,
                animTime = 10,
                animName = "state1001",
                emoji = 9,
                walkAnimName = "roam"
            }
        },
        FollowAI = {
            { patrolType = 4, followTime = 4, emoji = 2, talkId = 322264, walkAnimName = "roam" }
        },
        IsLoop = 1
    },
    [4] = {
        id = 4,
        Content = {
            { patrolType = 1, times = 1, animTime = 3, emoji = 21, walkAnimName = "walk" },
            { patrolType = 1, times = 3, animTime = 3, walkAnimName = "walk" },
            { patrolType = 1, times = 1, animTime = 5, animName = "happy", walkAnimName = "walk" },
            { patrolType = 1, times = 3, animTime = 2, walkAnimName = "walk" },
            {
                patrolType = 1,
                times = 1,
                animTime = 5,
                animName = "be_touch",
                talkId = 322525,
                walkAnimName = "walk"
            },
            { patrolType = 1, times = 3, animTime = 1, walkAnimName = "walk" },
            {
                patrolType = 2,
                times = 1,
                animTime = 65,
                fromType = 931,
                toType = 901,
                animName = "wait",
                emoji = 36,
                walkAnimName = "walk"
            },
            { patrolType = 1, times = 3, animTime = 3, talkId = 322526, walkAnimName = "walk" }
        },
        FollowAI = { { patrolType = 4, followTime = 5, emoji = 2, walkAnimName = "happy" } },
        IsLoop = 1
    },
    [5] = {
        id = 5,
        Content = {
            { patrolType = 1, times = 10, animTime = 1, walkAnimName = "walk" },
            { patrolType = 1, times = 1, animTime = 2, animName = "happy", walkAnimName = "walk" }
        },
        FollowAI = _EmptyTable,
        IsLoop = 1
    },
    [6] = {
        id = 6,
        Content = {
            { patrolType = 5, times = 1, animTime = 4, animName = "wait", talkId = 322527 },
            { patrolType = 1, times = 3, animTime = 1, walkAnimName = "walk" },
            {
                patrolType = 1,
                times = 1,
                animTime = 3,
                emoji = 25,
                jumpTo = 2,
                jumpCount = 3,
                walkAnimName = "walk"
            },
            {
                patrolType = 2,
                times = 1,
                animTime = 30,
                fromType = 931,
                toType = 901,
                animName = "wait",
                walkAnimName = "walk"
            },
            { patrolType = 1, times = 10, animTime = 3, emoji = 9, walkAnimName = "walk" }
        },
        FollowAI = _EmptyTable,
        IsLoop = 1
    }
}
Table_HomeNpcAI_fields = { "id", "Content", "FollowAI", "IsLoop" }
return Table_HomeNpcAI
