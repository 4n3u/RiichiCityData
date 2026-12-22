local M = class()
local PieceGrid = require "UIView/Common/PieceGrid"
local TimerTable = require "Common/TimerTable"
local _instance = nil
local computer_think_time = 0.5
---绑定在角色spine上的井字棋玩法

--回合类型
local BelongRole = {
    None = 0,
    Computer = 1,
    Player = 2,
}

function M:ctor(go,parent)
    self.go = go
    self.parent = parent
    self.grids = {}
    self.round_role = BelongRole.None
    self.player_fall_grid = nil
    self.elemBinder = nil
    self.timerTable = nil
    self.skeleton = nil
    self.pieceSkeleton = nil
    self.spineInteractive = nil
    _instance = self
    self:Init()
    self:InitGrid()
end

function M:SetSpineInteractive(ins)
    self.spineInteractive = ins
end

function M:Init()
    self.elemsBinder = CommonHelper.GetUIElemBinder(self.go)
    self.skeleton = self.elemsBinder.skeleton
    self.pieceSkeleton = self.elemsBinder.pieceSkeleton
    self.timerTable = TimerTable.new()
end

function M:InitGrid()

    local elemsBinder = self.elemsBinder
    local gridsgoList = elemsBinder.grids
    --创建3*3的格子
    self.grids[1] = {}
    self.grids[2] = {}
    self.grids[3] = {}
    for x = 1,3 do
        for y = 1,3 do
            local grid = PieceGrid.new(gridsgoList[3 * (x - 1) + y],x,y)
            grid:BindPiecesEvent(self.OnGridSelect,self)
            grid:Reset()
            self.grids[x][y] = grid
        end
    end
    --初始化完成，可以操作了
    self.round_role = BelongRole.Player
end

function M:OnGridSelect(grid)

    if self.round_role ~= BelongRole.Player then
        return
    end
    local is_ocp = grid:GetIsOcp()
    if is_ocp then
        return
    end

    --当前的动画？是否是idle?
    if self.skeleton then
        local track = self.skeleton.AnimationState:GetCurrent(0)
        if track then
            local name = FunctionUtil.GetSpineAnimationName(track.Animation)
            if name ~= "IDLE" then
                return
            end
        end
    end

    --落子
    self.player_fall_grid = grid
    grid:Fall(self.round_role)
    local slot_name = string.format("B%s-%s",grid.x,grid.y)
    local obj = self.pieceSkeleton.Skeleton:FindSlot(slot_name)
    if obj then
        FunctionUtil.SetSoltAlpha(obj,1)
    end

    local is_over,winner = self:CheckGameOver()
    if is_over then   
        --游戏结束
        self:ShowWinDisplay(winner)
    else
        self.round_role = BelongRole.Computer
        self.timerTable:Append(function ()
            self:OnCompterRound()
        end,computer_think_time,1)
    end
end

function M:CheckGameOver()
    local game_over = false
    local win_role = nil
    --Y方向
    for x = 1,3 do
        local done_y = true
        local same_blong_y = nil
        for y = 1,3 do
            local grid = self.grids[x][y]
            local blong = grid:GetBelond()
            if not grid:GetIsOcp() then
                done_y = false
            end
            if same_blong_y == nil then
                same_blong_y = blong
            end
            if blong ~= same_blong_y then
                done_y = false
            end
        end

        if done_y then
            game_over = true
            win_role = same_blong_y
            break
        end
    end

    if not game_over then
         --X方向
        for y = 1,3 do
            local done_x = true
            local same_blong_x = nil
            for x = 1,3 do
                local grid = self.grids[x][y]
                local blong = grid:GetBelond()
                if not grid:GetIsOcp() then
                    done_x = false
                end
                if same_blong_x == nil then
                    same_blong_x = blong
                end
                if blong ~= same_blong_x then
                    done_x = false
                end
            end
            if done_x then
                game_over = true
                win_role = same_blong_x
                break
            end
        end
    end
    if not game_over then
        --对角线
        local line_1 = {{x = 1,y = 1},{x = 2,y = 2},{x = 3,y = 3}}
        local done_incline = true
        local same_blong_incline = nil
        for k,v in ipairs(line_1) do
            local grid = self.grids[v.x][v.y]
            local blong = grid:GetBelond()
            if not grid:GetIsOcp() then
                done_incline = false
                break
            end

            if same_blong_incline == nil then
                same_blong_incline = blong
            end
            if same_blong_incline ~= blong then
                done_incline = false
                break
            end
        end

        if not done_incline then
            --另一个对角线
            local line_2 = {{x = 3,y = 1},{x = 2,y = 2},{x = 1,y = 3}}
            done_incline = true
            same_blong_incline = nil
            for k,v in ipairs(line_2) do
                local grid = self.grids[v.x][v.y]
                local blong = grid:GetBelond()
                if not grid:GetIsOcp() then
                    done_incline = false
                    break
                end
                if same_blong_incline == nil then
                    same_blong_incline = blong
                end
                if same_blong_incline ~= blong then
                    done_incline = false
                    break
                end
            end
        end
        if done_incline then 
            game_over = true
            win_role = same_blong_incline
        end
    end

    if not game_over then
        --格子是否填满
        local has_free = false
        for x = 1,3 do
            for y = 1, 3 do
                local grid = self.grids[x][y]
                if not grid:GetIsOcp() then
                    has_free = true
                end
            end
            if has_free then
                break
            end
        end 
        if not has_free then
            game_over = true
            win_role = nil
        end
    end
    return game_over,win_role
end

--computer行动--

function M:OnCompterRound()

    local grid = self:GetComputerFallGrid()
    if grid then
        local slot_name = string.format("H%s-%s",grid.x,grid.y)
        local obj = self.pieceSkeleton.Skeleton:FindSlot(slot_name)
        if obj then
            FunctionUtil.SetSoltAlpha(obj,1)
        end
        grid:Fall(BelongRole.Computer)
    end
    local is_over,winner = self:CheckGameOver()
    if is_over then
        self:ShowWinDisplay(winner)
    else
        self.round_role = BelongRole.Player
    end
end

function M:GetComputerFallGrid()
    ---保证自己能赢---
    local win_list = {}
    --y轴方向
    for x = 1,3 do
        local bl_count = 0
        local free_grid = nil
        for y = 1,3 do
            local grid = self.grids[x][y]
            if grid:GetIsOcp() then
                if grid:GetBelond() == BelongRole.Computer then
                    bl_count = bl_count + 1
                end
            else
                free_grid = grid
            end
        end
        --这里电脑要采取行动了
        if bl_count >= 2 and free_grid then
            table.insert(win_list,free_grid)
        end
    end

    --x轴方向
    for y = 1,3 do
        local bl_count = 0
        local free_grid = nil
        for x = 1,3 do
            local grid = self.grids[x][y]
            if grid:GetIsOcp() then
                if grid:GetBelond() == BelongRole.Computer then
                    bl_count = bl_count + 1
                end
            else
                free_grid = grid
            end
        end
       --这里电脑要采取行动了
       if bl_count >= 2 and free_grid then
           table.insert(win_list,free_grid)
       end
    end

     --对角线方向
     local line_x = {{{x = 1,y = 1},{x = 2,y = 2},{x = 3,y = 3}},{{x = 3,y = 1},{x = 2,y = 2},{x = 1,y = 3}}}
     for _,line in pairs(line_x or {}) do
         local bl_count = 0
         local free_grid = nil
         for _,cor in pairs(line or {}) do
             local grid = self.grids[cor.x][cor.y]
             if grid:GetIsOcp() then
                 if grid:GetBelond() == BelongRole.Computer then
                     bl_count = bl_count + 1
                 end
             else
                 free_grid = grid
             end
         end
         if bl_count >= 2 and free_grid then
            table.insert(win_list,free_grid)
         end
     end
    
     if #win_list > 0 then
        local idx = math.random(1,#win_list)
        return win_list[idx]
     end

    ------防止玩家赢-----

    local hold_list = {}
    --y轴方向
    for x = 1,3 do
        local bl_count = 0
        local free_grid = nil
        for y = 1,3 do
            local grid = self.grids[x][y]
            if grid:GetIsOcp() then
                if grid:GetBelond() == BelongRole.Player then
                    bl_count = bl_count + 1
                end
            else
                free_grid = grid
            end
        end
        --这里电脑要采取行动了
        if bl_count >= 2 and free_grid then
            table.insert(hold_list,free_grid)
        end
    end
    --x轴方向
    for y = 1,3 do
        local bl_count = 0
        local free_grid = nil
        for x = 1,3 do
            local grid = self.grids[x][y]
            if grid:GetIsOcp() then
                if grid:GetBelond() == BelongRole.Player then
                    bl_count = bl_count + 1
                end
            else
                free_grid = grid
            end
        end
       --这里电脑要采取行动了
       if bl_count >= 2 and free_grid then
           table.insert(hold_list,free_grid)
       end
    end
    --对角线方向
    for _,line in pairs(line_x or {}) do
        local bl_count = 0
        local free_grid = nil
        for _,cor in pairs(line or {}) do
            local grid = self.grids[cor.x][cor.y]
            if grid:GetIsOcp() then
                if grid:GetBelond() == BelongRole.Player then
                    bl_count = bl_count + 1
                end
            else
                free_grid = grid
            end
        end
        if bl_count >= 2 and free_grid then
            table.insert(hold_list,free_grid)
        end
    end

    --是否要采取堵截
    if #hold_list > 0 then
        local idx = math.random(1,#hold_list)
        return hold_list[idx]
    end

    --判断四周有没有可落子的地方
    if self.player_fall_grid then
        local x = self.player_fall_grid:GetX()
        local y = self.player_fall_grid:GetY()

        local round_list = {}
        -- 上
        local grid1 = self.grids[x][y - 1]
        if grid1 then
            if not grid1:GetIsOcp() then
                table.insert(round_list,grid1)
            end   
        end   
       
        --下
        local grid2 = self.grids[x][y + 1]
        if grid2 then
            if not grid2:GetIsOcp() then
                table.insert(round_list,grid2)
            end   
        end

        --左
        if x - 1 >= 1 then
            local grid3 = self.grids[x - 1][y]
            if grid3 then
                if not grid3:GetIsOcp() then
                    table.insert(round_list,grid3)
                end   
            end            
        end

        --右
        if x + 1 <= 3 then
            local grid4 = self.grids[x + 1][y]
            if grid4 then
                if not grid4:GetIsOcp() then
                    table.insert(round_list,grid4)
                end   
            end
        end
    
        if #round_list > 0 then
            local idx = math.random(1,#round_list)
            return round_list[idx]
        end
    end

    --那就随机一个格子吧---
    local rd_list = {}
    for x = 1,3 do
        for y = 1,3 do
            local grid = self.grids[x][y]
            if not grid:GetIsOcp() then
                table.insert(rd_list,grid)
            end
        end
    end
    if #rd_list > 0 then
        local idx = math.random(1,#rd_list)
        return rd_list[idx]
    end
end

function M:ShowWinDisplay(winner)
    if self.skeleton == nil then
        return
    end
    local cost_time = 1
    local to_normal = true
    self.round_role = nil

    self.timerTable:Append(function ()

        self:Reset()
        if winner == nil then
           --表情无辜
           self.skeleton.Skeleton:SetSkin("WUNAI")
           self.skeleton.Skeleton:SetSlotsToSetupPose()
        elseif winner == BelongRole.Player then
            --胜利
            local Complete = self.skeleton.AnimationState.Complete
            Complete = Complete + self.OnWinAnimationComplete
            self.skeleton.AnimationState.Complete = Complete
            --播放胜利动画
            self.skeleton.AnimationState:SetAnimation(0,"HEID2",false)
            SoundManager.PlayWithRole(10009,1000905,0, "click_buttocks_1000905", SoundType.RoleAct)
            to_normal = false
            if self.spineInteractive then
                self.spineInteractive:SetInterLevel(EnumDefine.InterLevel.Action)
            end
        elseif winner == BelongRole.Computer then
            --生气
            self.skeleton.Skeleton:SetSkin("SHENGQI")
            self.skeleton.Skeleton:SetSlotsToSetupPose()
        end
        
        --重置格子
        self.timerTable:Append(function()
            if to_normal then
                self.skeleton.Skeleton:SetSkin("Normal")
                self.skeleton.Skeleton:SetSlotsToSetupPose()
            end
            self.round_role = BelongRole.Player
        end,cost_time,1)
    end,0.5,1)
end

function M:Reset()

    for x = 1,3 do
        for y = 1,3 do
            local grid = self.grids[x][y]
            grid:Reset()
        end
    end

    for x = 1,3 do
        for y = 1,3 do
            local slot_name1 = string.format("H%s-%s",x,y)
            local slot_name2 = string.format("B%s-%s",x,y)
            local obj_1 = self.pieceSkeleton.Skeleton:FindSlot(slot_name1)
            if obj_1 then
                FunctionUtil.SetSoltAlpha(obj_1,0)
            end
            local obj_2 = self.pieceSkeleton.Skeleton:FindSlot(slot_name2)
            if obj_2 then
                FunctionUtil.SetSoltAlpha(obj_2,0)
            end
        end
    end

    --重新开始
    self.round_role = BelongRole.Player
    self.player_fall_grid = nil
end

function M:OnWinAnimationComplete()
    if _instance == nil then
        return
    end
    local Complete = _instance.skeleton.AnimationState.Complete
    Complete = Complete - _instance.OnWinAnimationComplete
    _instance.skeleton.AnimationState.Complete = Complete
    _instance.skeleton.AnimationState:SetAnimation(0,"IDLE",true)
    _instance.pieceSkeleton:Initialize(true)
    if _instance.spineInteractive then
        _instance.spineInteractive:SetInterLevel(nil)
    end
end

function M:StopDelayTimer()
    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

return M