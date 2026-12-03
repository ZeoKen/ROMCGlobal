-- file: @C:/Users/XINDONG/Desktop/Project/RO_Win_Build_NOEN/Release/Develop/Assets/Resources/Script/Com/Data/Skill/TimeDiskInfo.txt

TimeDiskInfo = class("TimeDiskInfo")
TimeDiskInfo.Move = {
    Run = SceneSkill_pb.TIMEDISKMOVE_RUN,
    Suspend = SceneSkill_pb.TIMEDISKMOVE_SUSPEND,
    Del = SceneSkill_pb.TIMEDISKMOVE_DEL
}
local deltaTime = 0
local bigGridNum = GameConfig.TimeDisk.bigGridNum
local smallGridNum = GameConfig.TimeDisk.smallGridNum
local totalGrid = bigGridNum * smallGridNum
local MaxGrid = totalGrid * 2

function TimeDiskInfo:ctor(points)
    self.move = TimeDiskInfo.Move.Run
    self.isSun = true
    self.curGrid = 0
end

function TimeDiskInfo:SetData(data)
    if not data then
        return
    end
    self.move = data.move
    self.isSun = data.sundisk
    self.smallgrid = data.smallgrid
    self.begintime = data.begintime
    if not self.isSun then
        self.smallgrid = self.smallgrid + smallGridNum * bigGridNum
    end
    self.suspendtime = data.suspendendtime
    redlog("self.move,self.isSun,self.starttime", self.begintime, self.isSun, self.smallgrid)
end

function TimeDiskInfo:isSun()
    return self.isSun
end

function TimeDiskInfo:MoveGrid()
    self.smallgrid = (self.smallgrid + 1) % (totalGrid * 2)
end

function TimeDiskInfo:ResetGrid(v)
    self.smallgrid = v
end

local num = 1
local zonb_b = 1

function TimeDiskInfo:GetCurGrid()
    if self.smallgrid then
        num = self.smallgrid % totalGrid
        zone_b = num // (bigGridNum + 1) + 1
        return zone_b
    else
        return 1
    end
end

local curTime = 0
local num2 = 0
local num3 = 0
local maxDelta = 0

function TimeDiskInfo:GetSmallGrid()
    if self.begintime == 0 then
        return self.smallgrid
    end
    curTime = ServerTime.CurServerTime()
    num2 = (curTime - self.begintime) // 1000
    num3 = num2 % totalGrid
    maxDelta = num2 % MaxGrid
    self.isSun = maxDelta < totalGrid
    self.smallgrid = num3
    self.begintime = 0
    return self.smallgrid
end
