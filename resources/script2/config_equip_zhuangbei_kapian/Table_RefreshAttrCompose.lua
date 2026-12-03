-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Config_Equip_ZhuangBei_KaPian/Table_RefreshAttrCompose.txt

Table_RefreshAttrCompose = {
    [1] = {
        id = 1,
        Materials = { { 8036, 5 }, { 100, 500000 } },
        MaxLevel = 3,
        Guarantee = 20,
        Pos = { 1, 2, 3, 4, 5, 6 },
        Spirit = 0,
        AttrGroup = 1,
        NewEquipRefine = { 1, 2 },
        AfterUpFormula = 2
    },
    [2] = {
        id = 2,
        Materials = { { 8036, 10 }, { 100, 1000000 } },
        MaxLevel = 3,
        Guarantee = 20,
        Pos = { 1, 2, 3, 4, 5, 6 },
        Spirit = 1,
        AttrGroup = 1,
        NewEquipRefine = { 1, 2 }
    },
    [3] = {
        id = 3,
        Materials = { { 8036, 10 }, { 100, 1000000 } },
        MaxLevel = 10,
        Guarantee = 20,
        Pos = { 1, 2, 3, 4, 5, 6 },
        Spirit = 1,
        AttrGroup = 2,
        NewEquipRefine = { 1, 2 }
    }
}
Table_RefreshAttrCompose_fields = {
    "id", "Materials", "MaxLevel", "Guarantee", "Pos", "Spirit", "AttrGroup", "NewEquipRefine",
    "AfterUpFormula"
}
return Table_RefreshAttrCompose
