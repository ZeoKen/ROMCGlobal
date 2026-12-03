-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_StarTower_SeasonDaMiJing/Table_PurifyProducts_NoviceServer.txt

Table_PurifyProducts = {
    [1] = {
        id = 1,
        ProductId = 913101,
        QualityCombine = { [1] = { 400, 400 }, [2] = { 50 } },
        LimitNum = { Type = "Weekly", Num = 40 }
    },
    [2] = {
        id = 2,
        ProductId = 5868,
        QualityCombine = { [4] = { 1 }, [1] = { 200, 200 } },
        LimitNum = { Type = "Weekly", Num = 20 }
    }
}
Table_PurifyProducts_fields = { "id", "ProductId", "QualityCombine", "LimitNum" }
return Table_PurifyProducts
