-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Hint_TiShiZhiYin/Table_SpeedUp_NoviceServer.txt

Table_SpeedUp = {
    [1002] = {
        id = 1002,
        Title = "多职业Job加速",
        Type = 1,
        Icon = "item_400",
        IconScale = 1,
        Desc = "不处于角色内最高Job等级的冒险职业时，从击杀野外普通魔物、通关裂隙副本、使用Job药水、委托看板、辛格拉万事箱中获取Job经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "当前职业不符合条件",
        AdvancedExtraTip = "开通月卡即可加速[c][ff6b1b]%s[-][/c]",
        Param = _EmptyTable
    },
    [4001] = {
        id = 4001,
        Title = "月卡Base加速I",
        Type = 4,
        Icon = "item_300",
        IconScale = 1,
        Desc = "战斗次数耗尽前，击杀野外普通魔物获取Base经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "战斗次数已耗尽",
        AdvancedExtraTip = "",
        Param = _EmptyTable
    },
    [4002] = {
        id = 4002,
        Title = "月卡Job加速I",
        Type = 4,
        Icon = "item_400",
        IconScale = 1,
        Desc = "战斗次数耗尽前，击杀野外普通魔物获取Job经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "战斗次数已耗尽",
        AdvancedExtraTip = "",
        Param = _EmptyTable
    },
    [5001] = {
        id = 5001,
        Title = "月卡Base加速II",
        Type = 5,
        Icon = "item_300",
        IconScale = 1,
        Desc = "月卡生效期间，通过战斗获取Base经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "",
        AdvancedExtraTip = "",
        Param = _EmptyTable
    },
    [5002] = {
        id = 5002,
        Title = "月卡Job加速II",
        Type = 5,
        Icon = "item_400",
        IconScale = 1,
        Desc = "月卡生效期间，通过战斗获取Job经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "",
        AdvancedExtraTip = "",
        Param = _EmptyTable
    },
    [6001] = {
        id = 6001,
        Title = "月卡Base加速III",
        Type = 6,
        Icon = "item_300",
        IconScale = 1,
        Desc = "玩法时长耗尽前，通关裂隙副本获取Base经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "玩法时长已耗尽",
        AdvancedExtraTip = "",
        Param = _EmptyTable
    },
    [6002] = {
        id = 6002,
        Title = "月卡Job加速III",
        Type = 6,
        Icon = "item_400",
        IconScale = 1,
        Desc = "玩法时长耗尽前，通关裂隙副本获取Job经验速度增加【%s】",
        WorkedDesc = "",
        NoAdvancedTip = "未激活月卡",
        AdvancedWorkedTip = "月卡生效中",
        IneligibleTip = "玩法时长已耗尽",
        AdvancedExtraTip = "",
        Param = _EmptyTable
    }
}
Table_SpeedUp_fields = {
    "id", "Title", "Type", "Icon", "IconScale", "Desc", "WorkedDesc", "NoAdvancedTip",
    "AdvancedWorkedTip", "IneligibleTip", "AdvancedExtraTip", "Param"
}
return Table_SpeedUp
