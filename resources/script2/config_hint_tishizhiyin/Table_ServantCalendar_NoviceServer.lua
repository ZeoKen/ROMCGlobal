-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Hint_TiShiZhiYin/Table_ServantCalendar_NoviceServer.txt

Table_ServantCalendar = {
    [4] = {
        id = 4,
        Icon = "teamfight",
        Name = "组队竞技赛赛季",
        TextureName = {
            { texture = "teamfight1", desc = "每周六定时开启" },
            { texture = "teamfight2", desc = "击杀夺球获取积分" },
            { texture = "teamfight3", desc = "规定时间积分达到4000获胜" }
        },
        TimeUnit = 2,
        StartTime = "21:00",
        EndTime = "24:00",
        Wday = "Sat",
        GotoMode = { 2005 },
        Location = "主界面更多-竞技赛",
        Reward = "荣誉之证、赛季积分等",
        Desc = "冒险的道路上怎么少得了对战练习！带上你的最好的伙伴一起去竞技场里切磋成长吧！",
        FuncState = 7,
        frequency = _EmptyTable
    },
    [6] = {
        id = 6,
        Icon = "GVG10",
        Name = "公会战",
        TextureName = {
            { texture = "gvg1", desc = "每周四定时开启" },
            { texture = "gvg2", desc = "击破华丽水晶占领城池" },
            { texture = "gvg3", desc = "倒计时内保护华丽水晶免受攻击" }
        },
        TimeUnit = 2,
        StartTime = "21:00",
        EndTime = "22:00",
        Wday = "Thu",
        GotoMode = { 5039 },
        Location = "主界面更多-公会-公会战状态",
        Reward = "荣誉之证、祈祷晶片包等",
        Desc = "哪个公会才是最强大的，扛起大旗对战一番就知晓！",
        FuncState = 4,
        frequency = _EmptyTable
    },
    [7] = {
        id = 7,
        Icon = "GVG10",
        Name = "公会战",
        TextureName = {
            { texture = "gvg1", desc = "周四周日定时开启" },
            { texture = "gvg2", desc = "击破华丽水晶占领城池" },
            { texture = "gvg3", desc = "倒计时内保护华丽水晶免受攻击" }
        },
        TimeUnit = 2,
        StartTime = "21:00",
        EndTime = "22:00",
        Wday = "Sun",
        GotoMode = { 5039 },
        Location = "主界面更多-公会-公会战状态",
        Reward = "荣誉之证、祈祷晶片包等",
        Desc = "哪个公会才是最强大的，扛起大旗对战一番就知晓！",
        FuncState = 4,
        frequency = _EmptyTable,
        InValid = 1
    },
    [8] = {
        id = 8,
        Icon = "GVGfight",
        Name = "公会战决战",
        TextureName = {
            { texture = "gvgbattle1", desc = "每周完美防守后定时开启" },
            { texture = "gvgbattle2", desc = "击杀魔物占领枢纽获得水晶" },
            { texture = "gvgbattle3", desc = "集齐5颗水晶获取胜利" }
        },
        TimeUnit = 2,
        StartTime = "21:00",
        EndTime = "21:30",
        Wday = "Sun",
        GotoMode = { 5039 },
        Location = "公会领地决战引路人处",
        Reward = "荣誉之证、神器头饰制作材料等",
        Desc = "经历过筛选的精英公会们，在大陆上所有冒险者的见证下，为了那最终的胜利而战吧！",
        FuncState = 6,
        frequency = _EmptyTable
    },
    [11] = {
        id = 11,
        Icon = "catIntrusion",
        Name = "B格猫入侵",
        TextureName = {
            { texture = "bcat1", desc = "周三西门定时开启" },
            { texture = "bcat2", desc = "击杀B格猫先遣队迫使飞碟降落" },
            { texture = "bcat3", desc = "击杀飞碟猫获得稀有奖励" }
        },
        TimeUnit = 2,
        StartTime = "20:00",
        EndTime = "20:30",
        Wday = "Wed",
        GotoMode = { 5005 },
        Location = "普隆德拉西门",
        Reward = "稀有材料、黑猫雷蒙盖顿、珍稀时装等",
        Desc = "“注意，注意，B格猫星人入侵！”“救命啊！那是B格猫星人的飞船”，冒险者！为了守护我们的大陆，战斗吧！",
        FuncState = 3,
        frequency = _EmptyTable
    },
    [111] = {
        id = 111,
        Icon = "catIntrusion",
        Name = "B格猫入侵",
        TextureName = {
            { texture = "bcat1", desc = "周三西门定时开启" },
            { texture = "bcat2", desc = "击杀B格猫先遣队迫使飞碟降落" },
            { texture = "bcat3", desc = "击杀飞碟猫获得稀有奖励" }
        },
        TimeUnit = 2,
        StartTime = "12:00",
        EndTime = "12:30",
        Wday = "Wed",
        GotoMode = { 5005 },
        Location = "普隆德拉西门",
        Reward = "稀有材料、黑猫雷蒙盖顿、珍稀时装等",
        Desc = "“注意，注意，B格猫星人入侵！”“救命啊！那是B格猫星人的飞船”，冒险者！为了守护我们的大陆，战斗吧！",
        FuncState = 3,
        frequency = _EmptyTable
    },
    [14] = {
        id = 14,
        Icon = "teamfight",
        Name = "组队竞技赛杯赛",
        TextureName = {
            { texture = "teamfight1", desc = "每周六定时开启" },
            { texture = "teamfight2", desc = "击杀夺球获取积分" },
            { texture = "teamfight3", desc = "规定时间积分达到4000获胜" }
        },
        TimeUnit = 2,
        StartTime = "20:00",
        EndTime = "23:00",
        Wday = "Sat",
        GotoMode = { 2005 },
        Location = "主界面更多-竞技赛",
        Reward = "荣誉之证、赛季积分等",
        Desc = "冒险的道路上怎么少得了对战练习！带上你的最好的伙伴一起去竞技场里切磋成长吧！",
        FuncState = 7,
        frequency = _EmptyTable
    },
    [16] = {
        id = 16,
        Icon = "abyssdragon",
        Name = "龙毁世界",
        TextureName = {
            { texture = "AbyssDragon2", desc = "周日定时开启" },
            { texture = "AbyssDragon1", desc = "参与战斗获取奖励" }
        },
        TimeUnit = 2,
        StartTime = "14:00",
        EndTime = "24:00",
        Wday = "Sun",
        GotoMode = { 8360 },
        Location = "深渊之湖",
        Reward = "秘传龙脊契刻、龙脊残片等",
        Desc = "龙毁世界计划已经启动，请组成最强的冒险团前来迎战！",
        frequency = _EmptyTable
    }
}
Table_ServantCalendar_fields = {
    "id", "Icon", "Name", "TextureName", "TimeUnit", "StartTime", "EndTime", "Wday", "GotoMode",
    "Location", "Reward", "Desc", "FuncState", "frequency", "InValid"
}
return Table_ServantCalendar
