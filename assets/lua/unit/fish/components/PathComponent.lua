local type_pathcomp = typeof(PathComp)
local PathMode = DG.Tweening.PathMode
local Configuration = Configuration
local cache_vec3 = Vector3.New(0, 0, 0)
local Time = Time
local CommonHelper = CommonHelper
local PathComponent = class()

function PathComponent:Init(entity)
    self.entity = entity
    local tmpFishTrans = self.entity:GetFishTrans()
    self.fishNode = tmpFishTrans:GetChild(0)
    self.pathMgrIns = csharp.PathMgr.Instance

    self:InitPath()
end

function PathComponent:Release()

end

-- 获取当前路径索引及偏移时间
local function GetCurrentPathIndex(pathsRunTime, offsetTime)
    local tmpTargetIndex = 1
    local tmpPathDuration = pathsRunTime
    local tmpCondition
    local tmpIndex = 1
    local tmpPathCount = #tmpPathDuration

    -- 待优化
    repeat
        local dt = tmpPathDuration[tmpIndex]

        if offsetTime < dt then
            tmpCondition = true
        else
            offsetTime = offsetTime - dt
            tmpIndex = tmpIndex + 1

            if tmpIndex > tmpPathCount then
                tmpIndex = 1
            end
        end 
    until (tmpCondition)
    
    return tmpIndex, offsetTime
end

local function CalculateAngle(wayPoints, pointID)
    local points_len = wayPoints.Length
    local angle = 0

    if points_len >= 2 and pointID < points_len - 1 then
        local direction = wayPoints[pointID + 1] - wayPoints[pointID]
        angle = Vector3.Angle(direction, Vector3.right)
    end

    return angle
end

function PathComponent:InitPath()
    local tmpFishGo = self.entity:GetFishGo()
    local tmpPathComp = LuaUtil.GetOrAddComponent(tmpFishGo.transform, type_pathcomp)
    self.pathComp = tmpPathComp
    tmpPathComp.onInitDirection = function(angle)
        self:OnInitDirection(angle)
    end

    tmpPathComp.onFinished = function(realRunTime, pathRunTime)
        self:OnPathFinished(realRunTime, pathRunTime)
    end

    tmpPathComp.onWaypointChange = function(pointID, animSpeed, eventStr, pauseTime, wayPoints)
        self:OnPathWayPointChanged(pointID, animSpeed, eventStr, pauseTime, wayPoints)
    end

    local tmpPaths = self.entity:GetPaths()
    self.paths = tmpPaths
    self.pathsRealRunTime = {}
    local tmpPathMgr = csharp.PathMgr.Instance

    for i, v in ipairs(tmpPaths) do
        local tmpPathData = tmpPathMgr:GetPathData(v)

        if tmpPathData == nil then
            logError("path_data = is nil id = %s", v)
            break
        end

        self.pathsRealRunTime[i] = tmpPathData.realPathTime
    end

    local tmpCurrSrvTime = CommonHelper.GetCurrSrvTime()
    local tmpFishSpawnTime = self.entity:GetFishSpawnTime()
    local tmpCurrPathIndex, offsetTime = GetCurrentPathIndex(self.pathsRealRunTime, tmpCurrSrvTime - tmpFishSpawnTime)
    local tmpCurrPathID = tmpPaths[tmpCurrPathIndex]
    local pathData = self.pathMgrIns:GetPathData(tmpCurrPathID)
    if pathData.is3D then
        self.is_3d_path = pathData.is3D
    else
        self.is_3d_path = false
    end

    local show_3d_cfg_item = self.entity:GetFishShowConfig()

    if not self.is_3d_path and show_3d_cfg_item ~= nil and show_3d_cfg_item.rot ~= nil then
        --self.pathComp.extraAddRot = Quaternion.Euler(self.show_3d_cfg_item.rot, 0, 0)
        self.pathComp.extraAddRot = cache_vec3:Set(show_3d_cfg_item.rot, 0, 0)
        self.pathComp.isFixedRot = show_3d_cfg_item.isfixedrot == 1
    end

    tmpPathComp:InitPathData(tmpCurrPathID, PathMode.TopDown2D)
    tmpPathComp:UpdateRealTime(offsetTime)
    self.currPathIndex = tmpCurrPathIndex
end

-- 初始化鱼的方向
function PathComponent:OnInitDirection(angle)
end

-- 当前路径结束
function PathComponent:OnPathFinished(realRunTime, pathRunTime)
    local tmpIsFinish = false
    local tmpIsEscaping = self.entity:GetIsEscaping()
    if tmpIsEscaping then
        tmpIsFinish = true
    end

    local tmpIsRepeat = self.entity:GetIsRepeatPath()
    if not tmpIsRepeat then
        tmpIsFinish = true
    end
    
    if tmpIsFinish then
        if self.entity.OnPathFinish then
            self.entity:OnPathFinish()
        end
    else
        local tmpCurrSrvTime = CommonHelper.GetCurrSrvTime()
        local tmpFishSpawnTime = self.entity:GetFishSpawnTime()
        local tmpCurrPathIndex, offsetTime = GetCurrentPathIndex(self.pathsRealRunTime, tmpCurrSrvTime - tmpFishSpawnTime)

        -- 如果是同一路径（paths只有一条路径或者连续配了两条同样的路径）
        if self.currPathIndex == tmpCurrPathIndex then
            local tmpPathRunTime = self.pathsRealRunTime[tmpCurrPathIndex]
            
            -- 本地走快了
            if tmpPathRunTime - offsetTime < offsetTime then
                offsetTime = offsetTime - tmpPathRunTime
                tmpCurrPathIndex = tmpCurrPathIndex + 1

                if tmpCurrPathIndex > #self.paths then
                    tmpCurrPathIndex = 1
                end
            end
        end

        self.currPathIndex = tmpCurrPathIndex
        local tmpCurrPathID = self.paths[tmpCurrPathIndex]
        self.pathComp:InitPathData(tmpCurrPathID, PathMode.TopDown2D)
        -- log("PathComponent:OnPathFinished CurrPathID-> %s offsetTime-> %s", tmpCurrPathID, offsetTime)

        if offsetTime > 0 then
            self.pathComp:UpdateRealTime(offsetTime)
        else
            self.pathComp:AddDelay(math.abs(offsetTime))
        end
    end
end

-- 路径点改变
function PathComponent:OnPathWayPointChanged(pointID, animSpeed, evetnStr, pauseTime, wayPoints)
    if self.escape or self.isDead then
        return
    end

    -- 动画速度跟随变化
    if animSpeed == 0 then
        animSpeed = 1
    end

    local tmpAnimCmpt = self.entity:GetComponent(EFishCmptType.Anim)
    tmpAnimCmpt:SetAnimSpeed(animSpeed)
    --self.pathComp:SetTimeScale(animSpeed)
    --self.pathComp:AddDelay(pauseTime)

    -- 事件调用
    if evetnStr ~= nil then
        local action = self[evetnStr]
        if action then
            action(self)
        end
    end
end

function PathComponent:StartMoveOut(pos, time)
    self.pathComp:StartMoveOut(pos, time)
end

function PathComponent:Set3DFishRot(angle)
    --3d路径直接用路径自带旋转
    if self.is_3d_path then
        return
    end

    local tmpFishID = self.entity:GetFishID()
    local tmpFishShow3DCfg = Configuration.fish_show[tmpFishID]

    if not tmpFishShow3DCfg then
        return
    end

    local rot = tmpFishShow3DCfg.rot

    if rot ~= nil then
        
        if angle > 90 then
            self.pathComp.extraAddRot = Quaternion.Euler(-rot, 0, 0)
            --self.fishNode.transform.localEulerAngles = cache_vec3:Set(-rot, 90, -90)
        else
            self.pathComp.extraAddRot = Quaternion.Euler(rot, 0, 0)
            --self.fishNode.transform.localEulerAngles = cache_vec3:Set(rot, 90, -90)
        end
    end
end

function PathComponent:Enable(flag)
    if flag then
        self.pathComp:Play()
    else
        self.pathComp:Pause()
    end
end

function PathComponent:Kill()
    self.pathComp:Kill(true)
end

--@region [[路径事件]]
function PathComponent:PlayAnim_Action1()
    local tmpAnimCmpt = self.entity:GetComponent(EFishCmptType.Anim)
    if tmpAnimCmpt:IsPlaying("idle") then
        --循环播放show动画
        if self.anim_action1_idx == nil then
            self.anim_action1_idx = 1
        end
        local next_idx = self.anim_action1_idx + 1
        local next_show_name = "show" .. next_idx
        if tmpAnimCmpt:HasAnim(next_show_name) then
            self.anim_action1_idx = next_idx
        else
            self.anim_action1_idx = 1
            next_show_name = "show1"
        end
        --tmpAnimCmpt:Play(next_show_name)
        tmpAnimCmpt:CrossFade(next_show_name, 0.2)
    end
end

function PathComponent:PlayAnim_Action2()
    local odds = math.random(0, 99)
    if odds < 20 then
        local tmpAnimCmpt = self.entity:GetComponent(EFishCmptType.Anim)
        if tmpAnimCmpt:IsPlaying("idle") then
            tmpAnimCmpt:Play("show")
        end
    end
end

function PathComponent:PlayAnim_Action3()
    local odds = math.random(0, 99)
        
    if odds < 20 then
        local tmpAnimCmpt = self.entity:GetComponent(EFishCmptType.Anim)

        if tmpAnimCmpt:IsPlaying("idle") then
            tmpAnimCmpt:Play("show2")
        end
    end
end

--@endregion

return PathComponent