-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Event_ShiJian/Table_AnniversaryLive.txt

Table_AnniversaryLive = {
    [105501] = {
        id = 105501,
        ActivityIcon = "tab_icon_140",
        ActivityName = "##1283838",
        MenuID = 100062,
        SignInDuration = { "2023-01-12 05:00:00", "2023-01-19 05:00:00" },
        TfSignInDuration = { "2023-01-05 05:00:00", "2023-01-12 05:00:00" },
        LiveDuration = { "2023-01-19 19:00:00", "2023-01-19 20:00:00" },
        TFLiveDuration = { "2023-01-12 19:00:00", "2023-01-12 20:00:00" },
        SignInRewards = {
            [1] = { { 100, 150000 }, { 3666, 1 } },
            [2] = { { 52836, 50 }, { 52835, 50 } },
            [3] = { { 380030, 1 }, { 3720, 5 } },
            [4] = { { 135, 20 }, { 5503, 200 } },
            [5] = { { 380050, 1 }, { 700131, 3 } },
            [6] = { { 12308, 1 }, { 6755, 5 } },
            [7] = { { 162, 1 }, { 110, 200 } }
        },
        ShareReward = { { 7300, 5 } },
        Params = {
            SubTitle_1 = "##1287475",
            SubTitle_2_1 = "##1283840",
            SubTitle_2_2 = "##1283841",
            SubTitle_2_3 = "##1283842",
            MyLuckyNumDesc = "##1283843",
            MyLuckyNumDelimiter = "、",
            MyLuckyNumPattern = "「%s」",
            NoLuckyNumDesc = "##1283844",
            AppLiveUrl = {
                wx = "https://www.taptap.cn/topic/22101601",
                dy = "https://www.iesdouyin.com/share/user/MS4wLjABAAAAT6twitI4hKkbmh6Uswgx6YGEm8--RdXSSa1uYN_IxXo"
            }
        },
        ActivityUrl = "https://www.taptap.cn/topic/22101601"
    }
}
Table_AnniversaryLive_fields = {
    "id", "ActivityIcon", "ActivityName", "MenuID", "SignInDuration", "TfSignInDuration",
    "LiveDuration", "TFLiveDuration", "SignInRewards", "ShareReward", "Params", "ActivityUrl"
}
return Table_AnniversaryLive
