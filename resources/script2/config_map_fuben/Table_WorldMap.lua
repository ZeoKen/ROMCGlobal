-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Map_FuBen/Table_WorldMap.txt

Table_WorldMap = {
    [1] = {
        id = 1,
        NameZh = "##139576",
        MapSwitch = { { to = 2, showpos = { -409.9, -107.3 } } },
        MapPic = "map",
        Icon = "map_icon_mdjet",
        Desc = "##139578"
    },
    [2] = {
        id = 2,
        NameZh = "##139575",
        MapSwitch = { { to = 1, showpos = { 454.7, 35.5 } } },
        MapPic = "Asgard",
        Icon = "map_icon_asjd",
        Desc = "##139577"
    }
}
Table_WorldMap_fields = { "id", "NameZh", "MapSwitch", "MapPic", "Icon", "Desc" }
return Table_WorldMap
