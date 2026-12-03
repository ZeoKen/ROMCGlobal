-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Event_ShiJian/Table_QuestPostcard_NoviceServer.txt

Table_QuestPostcard = {
    [18] = {
        id = 18,
        Sender = "普隆德拉促销员",
        Content = "你一袋，我一包，约上最好的闺蜜一起去购物吧~",
        TF_ImageUrl = "local_dir/postcard_2411",
        Release_ImageUrl = "local_dir/postcard_2411",
        PaperStyle = 3,
        Reward = { { 3010821, 1 }, { 12571, 10 }, { 12572, 10 } }
    },
    [19] = {
        id = 19,
        Sender = "圣诞老人",
        Content = "又到了欢乐时光！今年的愿望清单上都写了什么呢？铃儿响叮当的旋律在温暖的炉火旁回荡。愿你的心灵像雪花一样纯净，迎接每一个惊喜的到来！",
        TF_ImageUrl = "",
        Release_ImageUrl = "",
        PaperStyle = 2,
        Reward = { { 110, 2000 } },
        Emoji = 2
    },
    [20] = {
        id = 20,
        Sender = "当卡",
        Content = "这幅画记录了曾经的梦境与遗忘的故事，愿这些记忆中的光芒，也能在你的心中点亮一角，带给你温暖与希望~祝你每个圣诞，都能发现新的奇迹！",
        TF_ImageUrl = "local_dir/postcard_2412",
        Release_ImageUrl = "local_dir/postcard_2412",
        PaperStyle = 3,
        Reward = { { 12571, 10 }, { 12572, 10 }, { 52836, 50 } }
    },
    [21] = {
        id = 21,
        Sender = "布布",
        Content = "最甜的第一口给你，愿你从今往后，都甜甜蜜蜜~",
        TF_ImageUrl = "local_dir/postcard_2501",
        Release_ImageUrl = "local_dir/postcard_2501",
        PaperStyle = 1,
        Reward = { { 3012472, 1 } }
    },
    [22] = {
        id = 22,
        Sender = "燕妮",
        Content = "抛开犹豫和不安，拿起勇气与自信，和波利一起前往新的冒险吧！愿你永远被爱与力量环绕，女王节快乐~",
        TF_ImageUrl = "local_dir/postcard_2503",
        Release_ImageUrl = "local_dir/postcard_2503",
        PaperStyle = 1,
        Reward = { { 52836, 88 } }
    }
}
Table_QuestPostcard_fields = {
    "id", "Sender", "Content", "TF_ImageUrl", "Release_ImageUrl", "PaperStyle", "Reward", "Emoji"
}
return Table_QuestPostcard
