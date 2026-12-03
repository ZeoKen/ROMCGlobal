-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Event_ShiJian/Table_WantedQuest_NoviceServer.txt

Table_WantedQuest_t = {
    HideReward = { { 4725 }, { 4726 }, { 4728 }, { 4724 }, { 4727 } },
    LevelRange = {
        { 28, 35 }, { 52, 60 }, { 61, 66 }, { 1, 27 }, { 77, 119 }, { 36, 51 }, { 67, 76 }
    },
    Params = {
        { item = { { id = 52101, num = 5 } } }, { monster = 10038, num = 25 },
        { monster = 10049, num = 20, reward = 81411 }, { monster = 10034, num = 25 },
        { monster = 10013, num = 25 }, { monster = 10038, num = 20, reward = 81571 },
        { monster = 10010, num = 25 }, { item = { { id = 52203, num = 10 } } },
        { monster = 10025, num = 25 }, { monster = 10052, num = 25 }, { monster = 10024, num = 25 },
        { monster = 10049, num = 25 }, { item = { { id = 52403, num = 2 } } },
        { monster = 10011, num = 25 }, { monster = 10037, num = 25 },
        { monster = 10101, num = 20, reward = 81401 }, { monster = 10035, num = 25 },
        { monster = 10002, num = 25 }, { monster = 10039, num = 20, reward = 81561 },
        { item = { { id = 52152, num = 10 } } }, { monster = 10003, num = 25 },
        { monster = 10053, num = 25 }, { item = { { id = 52404, num = 5 } } },
        { monster = 10101, num = 25 }, { monster = 10143, num = 25 }, { monster = 10142, num = 25 },
        { monster = 10051, num = 20, reward = 81431 }, { monster = 10036, num = 25 },
        { item = { { id = 52157, num = 8 } } }, { monster = 10012, num = 25 },
        { monster = 10023, num = 25 }, { monster = 10001, num = 25 },
        { item = { { id = 52151, num = 15 } } }, { monster = 10051, num = 25 },
        { monster = 10046, num = 25 }, { monster = 10140, num = 25 },
        { monster = 10145, num = 20, reward = 84041 }, { monster = 10141, num = 20, reward = 84051 },
        { monster = 10039, num = 25 }, { monster = 10053, num = 20, reward = 81421 },
        { monster = 10140, num = 20, reward = 84031 }, { monster = 10029, num = 30 },
        { monster = 10144, num = 25 }, { monster = 10142, num = 20, reward = 84021 },
        { item = { { id = 52203, num = 15 } } }, { monster = 10029, num = 25 },
        { item = { { id = 52203, num = 5 } } }, { item = { { id = 52404, num = 2 } } },
        { item = { { id = 52403, num = 3 } } }, { item = { { id = 52151, num = 10 } } },
        { monster = 10048, num = 25 }, { item = { { id = 52204, num = 15 } } },
        { monster = 10047, num = 25 }, { item = { { id = 52102, num = 15 } } },
        { item = { { id = 52103, num = 5 } } }, { item = { { id = 52101, num = 15 } } }
    }
}
Table_WantedQuest = {
    [50040001] = {
        id = 50040001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        NpcId = 1513,
        Name = "嚣张的螃蟹",
        Describe = [[竟然有一种魔物敢在我的面前横着走，简直不可饶恕！你们谁去给它点颜色。
推荐区域：海底洞穴]],
        Params = Table_WantedQuest_t.Params[31],
        MapId = 11,
        Rob = 4357,
        Reward = 251020,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [50050001] = {
        id = 50050001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        NpcId = 1098,
        Name = "驱赶水母",
        Describe = [[那些滑溜溜的水母弄坏了我捕鱼的渔网！太可恶了！我恨它们！
推荐区域：海底洞穴]],
        Params = Table_WantedQuest_t.Params[9],
        MapId = 11,
        Rob = 4357,
        Reward = 251020,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [50080001] = {
        id = 50080001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1084,
        Name = "活动的树精",
        Describe = [[从西门经过时，边上的树突然动了起来，袭击了我和我的货物，真希望有人能管管。
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[5],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [50100001] = {
        id = 50100001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        NpcId = 1513,
        Name = "净化水源",
        Describe = [[听说海底的毒蛙污染了我们这里的水源，很多人都生病了。谁去消灭它们！
推荐区域：海底洞穴]],
        Params = Table_WantedQuest_t.Params[11],
        MapId = 11,
        Rob = 4357,
        Reward = 251020,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [50140001] = {
        id = 50140001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        NpcId = 1009,
        Name = "水深勿进",
        Describe = [[橡胶般自由伸缩的水母好像出现了些异常的反应，导致海底工作不断出现物品损毁事件……快让他们醒醒吧！
推荐区域：海底洞穴]],
        Params = Table_WantedQuest_t.Params[9],
        MapId = 11,
        Rob = 4357,
        Reward = 251020,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [50150001] = {
        id = 50150001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1111,
        Name = "哥布灵破坏团！",
        Describe = [[哥布灵又成群结队出来洗劫商团了，这些财迷一定要让它们受点教训！。
推荐区域：哥布灵森林]],
        Params = Table_WantedQuest_t.Params[46],
        Target = "消灭25只哥布灵",
        MapId = 33,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50160001] = {
        id = 50160001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        NpcId = 1098,
        Name = "横行无阻",
        Describe = [[天呐，他们动作真得很快，越聚越多，破坏力极强……天知道最近为什么这些螃蟹每隔一段时间都要来这么一出，要赶紧解决！
推荐区域：海底洞穴]],
        Params = Table_WantedQuest_t.Params[31],
        MapId = 11,
        Rob = 4357,
        Reward = 251020,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [50210001] = {
        id = 50210001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1052,
        Name = "煤矿的打劫者",
        Describe = [[那些喷射哥布灵抢劫了我们不少煤矿！谁去教训它们！
推荐区域：哥布灵森林]],
        Params = Table_WantedQuest_t.Params[17],
        MapId = 33,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50220001] = {
        id = 50220001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1024,
        Name = "弓箭哥布灵",
        Describe = [[曾经我也是一名统帅，直到被哥布灵偷袭负伤...实在是咽不下这口恶气，你能帮我吗？
推荐区域：哥布灵森林]],
        Params = Table_WantedQuest_t.Params[4],
        MapId = 33,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50240001] = {
        id = 50240001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1052,
        Name = "蜂兵疯了",
        Describe = [[哎呀，那些蜂兵都发疯了，见人就蛰！现在连出行都要小心翼翼的，就没有什么办法了吗？
推荐区域：妙勒尼山脉]],
        Params = Table_WantedQuest_t.Params[28],
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50250001] = {
        id = 50250001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1054,
        Name = "噬人的花",
        Describe = [[只见过人摘花，现在花都吃人啦，那还了得！谁去清理掉它们？
推荐区域：妙勒尼山脉]],
        Params = Table_WantedQuest_t.Params[15],
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50260001] = {
        id = 50260001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1272,
        Name = "巨大的蜈蚣",
        Describe = [[比我还大的蜈蚣真是太可怕了，有勇士去把它们干掉吗？不然我会彻夜难眠。
推荐区域：妙勒尼山脉]],
        Params = Table_WantedQuest_t.Params[2],
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50270001] = {
        id = 50270001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1009,
        Name = "彩蝶精灵",
        Describe = [[不要因为彩蝶精灵长得美，就下不了手……我们需要不会被美色迷惑的勇士。
推荐区域：妙勒尼山脉]],
        Params = Table_WantedQuest_t.Params[39],
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [50340001] = {
        id = 50340001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1048,
        Name = "挑战大嘴鸟",
        Describe = [[据说大嘴鸟是禽类中的传奇，打败它的你也将成为传奇。
推荐区域：苏克拉特沙漠]],
        Params = Table_WantedQuest_t.Params[53],
        MapId = 35,
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [50350001] = {
        id = 50350001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1232,
        Name = "鬼畜摩卡",
        Describe = [[沙漠观光时看到了摩卡的样子，鬼畜的身姿在脑内挥之不去，请帮我摆脱这个噩梦吧！
推荐区域：苏克拉特沙漠]],
        Params = Table_WantedQuest_t.Params[35],
        MapId = 35,
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [50390001] = {
        id = 50390001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1054,
        Name = "绿草地的主人",
        Describe = [[南门那些一蹦一跳的生物固然可爱，有些时候还是会威胁到旅行者的安全……乐园团有义务解决这个问题
推荐区域：普隆德拉南门]],
        Params = Table_WantedQuest_t.Params[32],
        MapId = 2,
        Rob = 4007,
        Reward = 251010
    },
    [50400001] = {
        id = 50400001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1042,
        Name = "请勿践踏草皮",
        Describe = [[比波利更常见的南门生物，肉眼有时候甚至无法分辨该物种与一般草叶的差异，成长力极强需要定期清除
推荐区域：普隆德拉南门]],
        Params = Table_WantedQuest_t.Params[21],
        MapId = 2,
        Rob = 4007,
        Reward = 251010
    },
    [50410001] = {
        id = 50410001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1020,
        Name = "苍蝇清除计划",
        Describe = [[人类和苍蝇的奋战会持续到世界毁灭吧。
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[7],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [50420001] = {
        id = 50420001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1270,
        Name = "破坏王溜溜猴",
        Describe = [[西门的猴子把花园和墓地当成了它们玩耍的乐园，弄坏了花花草草，让人恨得牙痒痒！
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[14],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [50430001] = {
        id = 50430001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1048,
        Name = "驱赶蝗虫",
        Describe = [[我不反感那些蝗虫的音乐，但经常在我的菜园办音乐会就实在是…，冒险者来帮我驱赶他们吧。
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[30],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [50440001] = {
        id = 50440001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1044,
        Name = "疯狂的咀嚼者",
        Describe = [[疯兔天性温顺可爱，唯一的缺点就喜欢咬坏货物……无论货物有没有可食性，哎，可真是头疼啊……
推荐区域：普隆德拉南门]],
        Params = Table_WantedQuest_t.Params[18],
        MapId = 2,
        Rob = 4007,
        Reward = 251010
    },
    [50450001] = {
        id = 50450001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1084,
        Name = "沉思中远古之灵",
        Describe = [[原本人畜无害的树精，最近像是受到了什么刺激，开始攻击行路中的商队……
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[5],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [50460001] = {
        id = 50460001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1042,
        Name = "四重奏的足迹",
        Describe = [[听说西门有好多旅行者出现不同程度的狂躁症状，应该是蝗虫的音乐导致的……拜托了，帮我们解决一下这个问题吧
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[30],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [50470001] = {
        id = 50470001,
        TeamSync = 1,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1058,
        Name = "绝望的邀约",
        Describe = [[有只嗡嗡叫的苍蝇竟然邀请我和它一起唱歌跳舞……但我好害怕啊，我再也不想看到这种生物了！
荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[7],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [53010001] = {
        id = 53010001,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        Describe = [[西门的普勒花园可是难得的美景，去帮我拍张照片吧。
推荐区域：普隆德拉西门]],
        Content = "selfie",
        Target = "拍摄1张照片",
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [53060001] = {
        id = 53060001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1011,
        Name = "勤劳的蜂兵",
        Describe = [[这是我们国王养的蜂兵，用来训导我们要勤劳干活……总之现在还是将它放生自然吧。
推荐区域：妙勒尼山脉]],
        Content = "move",
        Target = "去妙勒尼山脉放生蜂兵",
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53070001] = {
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1045,
        Name = "收集结晶",
        Describe = [[杰勒比结晶真的是非常的漂亮，你不觉得吗？那你帮我找一些杰勒比结晶吧。
推荐区域：普隆德拉西门]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[1],
        Target = "收集5个杰勒比结晶",
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [53080001] = {
        id = 53080001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1152,
        Name = "温暖的柔毛",
        Describe = [[想要一些柔毛用来做研究呢，能不能从疯兔身上收集一些柔毛来呢？
推荐区域：普隆德拉南门]],
        Params = Table_WantedQuest_t.Params[18],
        MapId = 2,
        Rob = 4007,
        Reward = 251010
    },
    [53110001] = {
        id = 53110001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        NpcId = 1045,
        Name = "收集加勒结晶",
        Describe = [[比杰勒比结晶更漂亮的是加勒结晶！好想要一大堆！
推荐区域：海底洞穴]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[55],
        Target = "收集5个加勒结晶",
        MapId = 11,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [53130001] = {
        id = 53130001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1327,
        Name = "帮助商旅团",
        Describe = [[巨石怪对我们商旅团的威胁太大了，有冒险者愿意帮我们解决这个麻烦吗？
推荐区域：梦罗克]],
        Params = Table_WantedQuest_t.Params[24],
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53140001] = {
        id = 53140001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1070,
        Name = "驱逐沙漠之狼",
        Describe = [[沙漠之狼总是在一些交通要道上游走，必须赶走这些贪婪的狼。
推荐区域：梦罗克]],
        Params = Table_WantedQuest_t.Params[12],
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53150001] = {
        id = 53150001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1552,
        Name = "逃走的魔锅蛋",
        Describe = [[准备吃鸟蛋时，那只蛋突然从厨房里逃走，把我的平底锅也偷走了，请帮我夺回来吧！
推荐区域：苏克拉特沙漠]],
        Params = Table_WantedQuest_t.Params[51],
        MapId = 35,
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53160001] = {
        id = 53160001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 1049,
        Name = "消灭黑狐",
        Describe = [[金字塔中的黑狐又狡猾又凶恶，我们束手无策，急需帮助！
推荐区域：金字塔1F]],
        Params = Table_WantedQuest_t.Params[34],
        MapId = 17,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53170001] = {
        id = 53170001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 1112,
        Name = "消灭蛇女",
        Describe = [[蛇女会用美丽的容颜迷住路人，将他们都抓去金字塔做奴隶，得想想办法。
推荐区域：金字塔1F]],
        Params = Table_WantedQuest_t.Params[22],
        MapId = 17,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53180001] = {
        id = 53180001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 1018,
        Name = "木乃伊归来",
        Describe = [[木乃伊来啦！！！谁能去让他们乖乖睡回棺材里去！
推荐区域：金字塔1F]],
        Params = Table_WantedQuest_t.Params[10],
        MapId = 17,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53190001] = {
        id = 53190001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 1554,
        Name = "收集不死心脏",
        Describe = [[我们大陆卫队需要研究不死心脏来揭开不死魔物的奥秘，有勇士能帮助我们吗？
推荐区域：金字塔1F]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[47],
        Target = "收集5个不死心脏",
        MapId = 17,
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53210001] = {
        id = 53210001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1568,
        Name = "收集粘稠液体",
        Describe = [[我们刺客公会需要一些粘稠液体，这些不起眼的东西对我们来说却有大用。
推荐区域：梦罗克]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[20],
        Target = "收集10个粘稠液体",
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53230001] = {
        id = 53230001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        Describe = [[我现在需要一张气势恢宏的照片，有冒险者愿意帮助我拍一下金字塔吗？
推荐区域：梦罗克]],
        Content = "selfie",
        Target = "拍摄1张照片",
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53240001] = {
        id = 53240001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        Describe = [[听说梦罗克虽然是沙漠，但也有很多美丽的景点，你能帮我拍一张照片给我看一看吗？
推荐区域：梦罗克]],
        Content = "selfie",
        Target = "拍摄1张照片",
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53250001] = {
        id = 53250001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1100,
        Name = "护送黑狐",
        Describe = [[金字塔中的黑狐再次暴动了，我们想研究一下原因，有勇士愿意把这些黑狐送来吗？
推荐区域：梦罗克]],
        Content = "move",
        Target = "护送黑狐前往梦罗克城",
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53260001] = {
        id = 53260001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1070,
        Name = "骑士坐骑",
        Describe = [[我们需要驯养一些大嘴鸟补充坐骑，给我们送些野生的来吧。
推荐区域：梦罗克]],
        Content = "move",
        Target = "护送大嘴鸟前往梦罗克城",
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53270001] = {
        id = 53270001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1554,
        Name = "送信委托",
        Describe = [[有人能帮我把信送给诺德尔，哈沃德和艾尔克吗？
推荐区域：梦罗克]],
        Content = "visit",
        Target = "完成迈克斯的委托",
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53280001] = {
        id = 53280001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1044,
        Name = "拜访委托",
        Describe = [[有人能替我拜访一下无名者，薇娜和艾勒梅斯吗？
推荐区域：梦罗克]],
        Content = "visit",
        Target = "完成哈德纳尔的委托",
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53290001] = {
        id = 53290001,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1108,
        Name = "收集巨石心脏",
        Describe = [[巨石怪的心脏蕴含着无法想象的能量，我对此很感兴趣，有勇士能收集一些心脏给我吗？
推荐区域：梦罗克]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[16],
        Target = "收集20个巨石心脏",
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53300001] = {
        id = 53300001,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1569,
        Name = "收集狼皮",
        Describe = [[我们商会正在大量收沙漠之狼的皮毛，报酬优厚，过期不候哦。
推荐区域：梦罗克]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[3],
        Target = "收集20个名贵狼皮",
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53310001] = {
        id = 53310001,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 1573,
        Name = "收集蛇女之牙",
        Describe = [[蛇女的牙齿无比锐利，是上好的兵器材料之一，有勇士帮我收集一些吗？
推荐区域：金字塔1F]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[40],
        Target = "收集20个蛇女之牙",
        MapId = 17,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53320001] = {
        id = 53320001,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        Name = "收集黑狐皮毛",
        Describe = [[黑狐的皮毛广受贵族们喜爱，我愿意高价收取！
推荐区域：金字塔1F]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[27],
        Target = "收集20个黑狐皮毛",
        MapId = 17,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53380001] = {
        id = 53380001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1009,
        Name = "猴子将军",
        Describe = [[本想养只猴子将军拉风一下，谁知它们太吵了，请帮我送走它们吧！
推荐区域：普隆德拉西门]],
        Content = "move",
        Target = "去西门放生溜溜猴",
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [53390001] = {
        id = 53390001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1058,
        Name = "喷射哥布灵",
        Describe = [[那些喷射哥布灵整天飞来飞去，晃得人头晕眼花，有哪位冒险者愿意去赶走它们？
推荐区域：哥布灵森林]],
        Params = Table_WantedQuest_t.Params[17],
        MapId = 33,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53420001] = {
        id = 53420001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1018,
        Name = "妖化的荷包蛋",
        Describe = [[我在做荷包蛋时，它竟然妖化活了！苍天，大地，快帮我把它弄走！
推荐区域：梦罗克]],
        Content = "move",
        Target = "去梦罗克放生魔锅蛋",
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53430001] = {
        id = 53430001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 1554,
        Name = "护送黑狐",
        Describe = [[这批黑狐已经净化，有冒险者愿意帮我把这黑狐送回金字塔吗？
推荐区域：金字塔1F]],
        Content = "move",
        Target = "去金字塔放生黑狐",
        MapId = 17,
        Rob = 5050,
        Reward = 251040,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [53450001] = {
        id = 53450001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1554,
        Name = "收集不死心脏",
        Describe = [[我们大陆卫队需要研究不死心脏来揭开不死魔物的奥秘，有勇士能够帮助我们的吗？
推荐区域：梦罗克]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[8],
        Target = "收集10个不死心脏",
        Rob = 10867,
        Reward = 251070,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [53480001] = {
        id = 53480001,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1573,
        Name = "收集彩蝶翅膀",
        Describe = [[彩蝶精灵的翅膀好漂亮啊，如果穿上这种翅膀一定能吸引大家的目光，请帮我收集一点来吧。
推荐区域：妙勒尼山脉]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[19],
        Target = "收集20个彩蝶翅膀",
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53490001] = {
        id = 53490001,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        Name = "收集蜈蚣毒液",
        Describe = [[有冒险者愿意帮我收集一些蜈蚣毒液吗？这东西虽然是剧毒的危险品，但也是上好的药材。
推荐区域：妙勒尼山脉]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[6],
        Target = "收集20个蜈蚣毒液",
        MapId = 14,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53510001] = {
        id = 53510001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        Describe = [[听说海底洞穴中有个美丽景观，叫做海妖的庭院，有谁能够帮我照张相吗？
推荐区域：海底洞穴]],
        Content = "selfie",
        Target = "拍摄海妖的庭院",
        MapId = 11,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [53520001] = {
        id = 53520001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[6],
        Describe = [[听说海底洞穴中有个遗迹·海生树，吸引了不少冒险者前去参观，有谁能够帮我照张相吗？
推荐区域：海底洞穴]],
        Content = "selfie",
        Target = "拍摄遗迹·海生树",
        MapId = 11,
        HideReward = Table_WantedQuest_t.HideReward[4]
    },
    [53530001] = {
        id = 53530001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        Describe = [[吉芬的魔法喷泉是无数少女心中的梦幻圣地呢，有冒险者愿意帮我去照张相吗？
推荐区域：吉芬]],
        Content = "selfie",
        Target = "拍摄魔法喷泉",
        MapId = 13,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53540001] = {
        id = 53540001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1070,
        Name = "消灭哥布灵",
        Describe = [[哥布灵森林的哥布灵们又开始捣蛋了，有哪位冒险者愿意去处理下？
推荐区域：哥布灵森林]],
        Params = Table_WantedQuest_t.Params[42],
        Target = "消灭30只哥布灵",
        MapId = 33,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53760001] = {
        id = 53760001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1503,
        Name = "护送小恶魔",
        Describe = [[这些小恶魔偷偷跟踪我，被我发现了，有冒险者愿意帮我把它们撵回吉芬吗？
推荐区域：吉芬]],
        Content = "move",
        Target = "护送小恶魔回吉芬",
        MapId = 13,
        Rob = 9152,
        Reward = 251060,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53910001] = {
        id = 53910001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[1],
        NpcId = 1090,
        Name = "漂亮的结晶",
        Describe = [[我和金念一样，最近爱上了一种结晶……它的名字叫杰勒比结晶！
推荐区域：普隆德拉西门]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[56],
        Target = "收集15个杰勒比结晶",
        MapId = 5,
        Rob = 10867,
        Reward = 251070
    },
    [53920001] = {
        id = 53920001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1045,
        Name = "轻柔的毛",
        Describe = [[我最喜欢毛茸茸的东西了~真想用它们装点满我的屋子！
推荐区域：哥布灵森林]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[50],
        Target = "收集10个柔毛",
        MapId = 33,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [53930001] = {
        id = 53930001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1186,
        Name = "美丽衣服",
        Describe = [[现在就缺一些柔毛我就能制作出一大批美丽的衣服啦，到时候肯定能赚一笔！
推荐区域：哥布灵森林]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[33],
        Target = "收集15个柔毛",
        MapId = 33,
        Rob = 10867,
        Reward = 251070,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [54000001] = {
        id = 54000001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 3011,
        Name = "亡者的馈赠",
        Describe = [[我们需要研究不死心脏来揭开不死魔物的奥秘，有勇士能帮助我们吗？
推荐区域：金字塔1F]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[45],
        Target = "收集15个不死心脏",
        MapId = 17,
        Rob = 10867,
        Reward = 251070,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [54060001] = {
        id = 54060001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 3037,
        Name = "充满魔力的晶体",
        Describe = [[结晶虐我千百遍，我待结晶如初恋~
推荐区域：金字塔2F]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[54],
        Target = "收集15个刹勒空结晶",
        MapId = 21,
        Rob = 10867,
        Reward = 251070,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [54070001] = {
        id = 54070001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[7],
        NpcId = 3041,
        Name = "恶魔之力的源泉",
        Describe = [[恶魔们的力量来源于他们头顶那狰狞的角，因此，我们需要研究他们力量的源泉。
推荐区域：金字塔2F]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[52],
        Target = "收集15个恶魔角",
        MapId = 21,
        Rob = 10867,
        Reward = 251070,
        HideReward = Table_WantedQuest_t.HideReward[5]
    },
    [54100001] = {
        id = 54100001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[4],
        NpcId = 1009,
        Name = "香蕉皮的阴影",
        Describe = [[救命啊！西门的主干道快被溜溜猴的香蕉皮吞没了！谁来帮帮我啊！~
推荐区域：普隆德拉西门]],
        Params = Table_WantedQuest_t.Params[14],
        MapId = 5,
        Rob = 4007,
        Reward = 251010
    },
    [54140001] = {
        id = 54140001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1045,
        Name = "收集煤炭",
        Describe = [[最近我们从煤炭中研究到了一些可贵的资料，但是太少了，我们还需要一些煤炭。
推荐区域：哥布灵森林]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[13],
        Target = "收集2个煤炭",
        MapId = 33,
        Rob = 4357,
        Reward = 251020,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [54150001] = {
        id = 54150001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[2],
        NpcId = 1045,
        Name = "收集煤炭",
        Describe = [[最近人们对煤炭的需求越来越大了，我也得弄一些来备着才行。。
推荐区域：妙勒尼山脉]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[49],
        Target = "收集3个煤炭",
        MapId = 14,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[1]
    },
    [54160001] = {
        id = 54160001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1554,
        Name = "收集沙金",
        Describe = [[哦，像沙子一样美丽的金属，还有比这个更加奇妙的事物吗？
推荐区域：苏克拉特沙漠]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[48],
        Target = "收集2个沙金",
        MapId = 35,
        Rob = 7504,
        Reward = 251050,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [54170001] = {
        id = 54170001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[3],
        NpcId = 1555,
        Name = "收集沙金",
        Describe = [[据说金子是永不会被淘汰的……我得收集些沙金，不也是金子么！
推荐区域：梦罗克]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[23],
        Target = "收集5个沙金",
        Rob = 10867,
        Reward = 251070,
        HideReward = Table_WantedQuest_t.HideReward[2]
    },
    [55260001] = {
        id = 55260001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        Name = "翠蓝的冰河",
        Describe = [[听说环绕圣诞村的冰河蓝的让人心碎，有没有冒险者愿意给我拍一张照片呢？
推荐区域：姜饼城]],
        Content = "selfie",
        Target = "拍摄姜饼城冰之河",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55270001] = {
        id = 55270001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 5200,
        Name = "冰波利想回家",
        Describe = [[在雪原上遇见一只迷迷糊糊的冰波利，它说它要找雪橇玩，有没有好心人送它去见雪橇呢？
推荐区域：姜饼城]],
        Content = "move",
        Target = "护送冰波利去见雪橇",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55280001] = {
        id = 55280001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6957,
        Name = "圣诞糖果",
        Describe = [[好想做糖果给姜饼城的孩子们，可是缺少8个魔女星沙，有人愿意给我吗？
推荐区域：姜饼城]],
        Content = "remove_item",
        Params = Table_WantedQuest_t.Params[29],
        Target = "收集8个魔女星沙",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55290001] = {
        id = 55290001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6195,
        Name = "远方的期待",
        Describe = [[好想去圣诞村度假，那里的必去的景点有哪些，有人愿意为我打听一下吗？
推荐区域：姜饼城]],
        Content = "visit",
        Target = "完成沃斯曼的委托",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55300001] = {
        id = 55300001,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6964,
        Name = "激光玩具枪",
        Describe = [[圣诞村要举行激光大战啦，有没有冒险者愿意帮忙“借”一下玩具士兵的激光枪呢？
推荐区域：玩具工厂1F]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[44],
        Target = "收集20个激光玩具枪",
        MapId = 49,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55310001] = {
        id = 55310001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6972,
        Name = "饼干小偷",
        Describe = [[我刚烤好的饼干被甜饼人抢走了！！谁帮我教训教训这群强盗？？
推荐区域：玩具工厂2F]],
        Params = Table_WantedQuest_t.Params[43],
        MapId = 50,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55320001] = {
        id = 55320001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6966,
        Name = "可怜的小猫咪",
        Content = "move",
        Target = "护送小猫咪回到姜饼城",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55340001] = {
        id = 55340001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 5201,
        Name = "美味的姜饼",
        Describe = [[我烤了一些香喷喷的姜饼，有人愿意帮我拿给小朋友们吗？
推荐区域：姜饼城]],
        Content = "visit",
        Target = "完成沃斯曼的委托",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55350001] = {
        id = 55350001,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6967,
        Name = "魔法帽子",
        Describe = [[好像知道绿饼人的帽子下面藏了些什么……是不是香脆的饼干呢？
推荐区域：玩具工厂1F]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[41],
        Target = "收集20个魔法帽子",
        MapId = 49,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55360001] = {
        id = 55360001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6965,
        Name = "小孩子的噩梦",
        Describe = [[呜呜呜……每天晚上玩具士兵都在我的窗口前看着我……好可怕啊！冒险者帮帮我！
推荐区域：玩具工厂1F]],
        Params = Table_WantedQuest_t.Params[26],
        MapId = 49,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55370001] = {
        id = 55370001,
        Type = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6941,
        Name = "浪漫满屋",
        Describe = [[结婚应该选择哪里的教堂？如果有圣诞夜婚礼的照片参考就好了！
推荐区域：姜饼城]],
        Content = "visit",
        Target = "拍摄圣夜礼拜堂",
        MapId = 48,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55390001] = {
        id = 55390001,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 5213,
        Name = "狂热的炼金术士",
        Describe = [[有了玩具熊头上零件，我就可以获得艾尔帕兰炼金术士大赛的第一名了！
推荐区域：玩具工厂2F]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[37],
        Target = "收集20个精密零件",
        MapId = 50,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55400001] = {
        id = 55400001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 6961,
        Name = "哭闹的拉链熊",
        Describe = [[每天晚上都能听见我的窗边有哭闹的拉链熊，吵死啦……一定要教训教训它们！
推荐区域：玩具工厂1F]],
        Params = Table_WantedQuest_t.Params[25],
        MapId = 49,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55420001] = {
        id = 55420001,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 5300,
        Name = "偷吃猫粮的盒子",
        Describe = [[夭寿啦，我放在门外给野生喵咪的猫粮被邪恶礼盒吃掉啦！冒险者快帮我拿回来吧！
推荐区域：玩具工厂1F]],
        Content = "gather",
        Params = Table_WantedQuest_t.Params[38],
        Target = "收集20个猫粮",
        MapId = 49,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    },
    [55430001] = {
        id = 55430001,
        TeamSync = 1,
        LevelRange = Table_WantedQuest_t.LevelRange[5],
        NpcId = 5367,
        Name = "嫉妒心极强",
        Describe = [[那些绿饼人觉得我们的帽子好看，天天欺负我们！教训它们！教训它们！
推荐区域：玩具工厂1F]],
        Params = Table_WantedQuest_t.Params[36],
        MapId = 49,
        Rob = 14360,
        Reward = 251090,
        HideReward = Table_WantedQuest_t.HideReward[3]
    }
}
local cell_mt = {
    __index = {
        Content = "kill",
        Describe = [[一只黑溜溜的小猫咪在雪地里喵喵叫，勇士们快去营救它！
推荐区域：姜饼城]],
        HideReward = _EmptyTable,
        LevelRange = _EmptyTable,
        MapId = 16,
        Name = "风景摄影",
        NpcId = 1078,
        Params = _EmptyTable,
        Reward = 251030,
        Rob = 4692,
        Target = "消灭25只[monsterName]",
        Type = 0,
        id = 53070001
    }
}
for _, d in pairs(Table_WantedQuest) do
    setmetatable(d, cell_mt)
end
