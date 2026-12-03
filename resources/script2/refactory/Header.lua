-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Refactory/Header.txt

if HeaderImported then
    return
end
HeaderImported = true
using("UnityEngine")
using("UnityEngine.Rendering")
using("UnityEngine.UI")
using("RO")
require("Script.Main.Import")
autoImport("BranchMgr")
BranchMgr.Init()
autoImport("ApplicationInfo")
local AssetBundleLoadMode
if ApplicationInfo.IsRunOnEditor() then
    AssetBundleLoadMode = ApplicationHelper.AssetBundleLoadMode
else
    AssetBundleLoadMode = true
end
GAME_FAST_MODE = AssetBundleLoadMode

function Debug_Assert(condition, msg)
    if not condition then
        LogUtility.Error(msg)
    end
end

function Debug_AssertFormat(condition, fmt, ...)
    if not condition then
        LogUtility.ErrorFormat(fmt, ...)
    end
end

autoImport("oop")
autoImport("StrTablesManager")
autoImport("Table_PreImport")
autoImport("Table_Menu")
autoImport("Table_ShortcutPower")
autoImport("Table_Sysmsg")
autoImport("Table_Deposit")
autoImport("GameConfig")
autoImport("DialogUtil")
autoImport("CameraConfig")
autoImport("PanelConfig")
autoImport("LayerConfig")
autoImport("RoleConfig")
autoImport("PathConfig")
autoImport("ModelShowConfig")
autoImport("EffectMap")
autoImport("AudioMap")
autoImport("Table_MapInfo")
autoImport("ObscenceLanguage")
autoImport("ColorUtil")
autoImport("LogUtility")
autoImport("TableUtility")
autoImport("WayPointerUtil")
autoImport("TablePool")
autoImport("AudioUtility")
autoImport("ActionUtility")
autoImport("Asset_RoleUtility")
autoImport("NumberUtility")
autoImport("NavMeshUtility")
autoImport("ProtolUtility")
autoImport("CullingIDUtility")
autoImport("ResourcePathHelper")
autoImport("LuaQueue")
autoImport("RandomUtil")
autoImport("BitUtil")
autoImport("SceneUtil")
autoImport("LayoutUtil")
autoImport("NpcMonsterUtility")
autoImport("LuaGC")
autoImport("NetMonitor")
autoImport("TestSystem")
autoImport("ErrorLog")
autoImport("FilePath")
autoImport("ServerTime")
autoImport("CommonFunHelper")
autoImport("CommonFun")
autoImport("GuildFun")
autoImport("PetFun")
autoImport("json")
autoImport("FollowFun")
autoImport("Debug_LuaMemotry")
require(FilePath.util .. "BackwardCompatibilityUtil")
require(FilePath.util .. "AudioUtil")
require(FilePath.util .. "TableUtil")
require(FilePath.util .. "PosUtil")
require(FilePath.util .. "RoleUtil")
require(FilePath.util .. "NGUIUtil")
require(FilePath.util .. "UIUtil")
require(FilePath.util .. "PropUtil")
require(FilePath.util .. "CostUtil")
require(FilePath.util .. "StringUtil")
require(FilePath.util .. "PathUtil")
require(FilePath.util .. "ItemUtil")
require(FilePath.util .. "ClientTimeUtil")
require(FilePath.util .. "DateUtil")
require(FilePath.util .. "ConditionUtil")
require(FilePath.util .. "CameraUtil")
require(FilePath.util .. "LerpUtil")
require(FilePath.config .. "LuaConfig")
require(FilePath.event .. "EventStr")
autoImport("Structure")
autoImport("ReusableTable")
autoImport("ReusableObject")
autoImport("LuaGeometry")
autoImport("VectorUtility")
autoImport("LuaColorUtility")
require("Script.Net.NetPrefix")
autoImport("LuaProfiler")
pm = pm or {}
pm.VERSION = "1.0.0"
pm.FRAMEWORK_NAME = "puremvc lua"
pm.PACKAGE_NAME = "Script.org.puremvc.lua.multicore"
require(pm.PACKAGE_NAME .. ".help.oop")
pm.Facade = import(pm.PACKAGE_NAME .. ".patterns.facade.Facade")
pm.Mediator = import(pm.PACKAGE_NAME .. ".patterns.mediator.Mediator")
pm.Proxy = import(pm.PACKAGE_NAME .. ".patterns.proxy.Proxy")
pm.SimpleCommand = import(pm.PACKAGE_NAME .. ".patterns.command.SimpleCommand")
pm.MacroCommand = import(pm.PACKAGE_NAME .. ".patterns.command.MacroCommand")
pm.Notifier = import(pm.PACKAGE_NAME .. ".patterns.observer.Notifier")
pm.Notification = import(pm.PACKAGE_NAME .. ".patterns.observer.Notification")
GameFacade = {}
GameFacade.Instance = pm.Facade:getInstance("Game")
autoImport("LuaLRU")
autoImport("LuaStringBuilder")
autoImport("ItemsWithRoleStatusChange")
autoImport("MsgManager")
autoImport("TimeTickManager")
autoImport("StartUpCommand")
autoImport("PrepCMDCommand")
autoImport("UIMediator")
autoImport("PoolManager")
autoImport("EventManager")
autoImport("EventDispatcherRobust")
autoImport("AssetLoadEventDispatcher")
autoImport("FunctionSystem")
autoImport("StopwatchManager")
autoImport("ViewSequenceManager")
autoImport("LuaObjPool")
autoImport("NpcFeatures")
autoImport("BubbleID")
autoImport("EnvChannel")
autoImport("AppBundleConfig")
autoImport("RolePropsContainer")
autoImport("TableMathExtension")
autoImport("DiskFileHandler")
autoImport("FrameRateSpeedUpChecker")
autoImport("PersonalPhotoHelper")
autoImport("ScenicSpotPhotoHelper")
autoImport("UnionWallPhotoHelper")
autoImport("PersonalPhoto")
autoImport("ScenicSpotPhoto")
autoImport("UnionWallPhoto")
autoImport("AppStorePurchase")
autoImport("Game")
Main = { IGNORE_ROLE_PART_COLOR_NUMBER = 0 }

function Main.ParsePaintColorTable(t, ignoreColorNumber, prop)
    if not prop then
        prop = "PaintColor"
    end
    if nil == t then
        return
    end
    for k, v in pairs(t) do
        v.PaintColor_Parsed = ColorUtil.NumberTableToColorTable(v[prop], ignoreColorNumber)
        if v.PaintColor_Parsed and v.DefaultColor and type(v.DefaultColor) == "number" then
            v.PaintColor_Parsed[0] = v.PaintColor_Parsed[v.DefaultColor]
        end
    end
end

Main.ParsePaintColorTable(Table_Body, Main.IGNORE_ROLE_PART_COLOR_NUMBER)
Main.ParsePaintColorTable(Table_HairStyle, Main.IGNORE_ROLE_PART_COLOR_NUMBER, "AvatarColor")
Main.ParsePaintColorTable(Table_Eye, Main.IGNORE_ROLE_PART_COLOR_NUMBER, "AvatarColor")
