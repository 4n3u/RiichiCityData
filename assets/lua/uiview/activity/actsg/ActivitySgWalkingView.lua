--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local WalkMap    = require "UIView/Activity/ActSg/WalkMap"
local WalkRole   = require "UIView/Activity/ActSg/WalkRole"
local AwardTip   = require "UIView/Activity/ActSg/AwardTip"
local WalkPlayer = require "UIView/Activity/ActSg/WalkPlayer"
local PhoneComp  = require "UIView/Activity/ActSg/PhoneComp"
local TimerTable = require "Common/TimerTable"
local M          = class(UIViewBase)

local act_item_id = 10074
local GreyColor   = Color.New(63 / 255, 60 / 255, 60 / 255,1)
local NormalColor = Color.New(1,1,1,1)
local start_story_name = "story_800801"
--事件类型
local EventType = {
    FaceEvent     = 1,
    TaskEvent     = 100,
    PartnerEvent  = 200,
    ProgressEvent = 400,
    RewardEvent   = 10000,
    MapEvent      = 50000,
    GridEvent     = 60000,
    StoryEvent    = 70000,
    MsgEvent      = 80000,
}

local BgmCfg = {
    LvBgm1 = "BGM_SG_Cycle",
    LvBgm2 = "BGM_SG_GateOfSteiner",
}


local StopState = {
    Locked = 1,
    NoMoney = 2,
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.sgProwlerModel       = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.walkMap              = WalkMap.new(uiElemsBinder.mapContainer,self.uiResLoaderCmptCache,self)
    self.walkRole             = WalkRole.new(uiElemsBinder.roleNode,self.uiResLoaderCmptCache,self)
    self.awardTip             = AwardTip.new(uiElemsBinder.tipNode,self.uiResLoaderCmptCache,self)
    self.walkPlayer           = WalkPlayer.new(uiElemsBinder.player,self.uiResLoaderCmptCache,self)
    self.phoneCmp             = PhoneComp.new(uiElemsBinder.phone,self.uiResLoaderCmptCache,self)
    self.levelBinder          = CommonHelper.GetUIElemBinder(uiElemsBinder.levelNode)
    self.tipBinder            = CommonHelper.GetUIElemBinder(uiElemsBinder.ruleTipPanel) 
    self.guideModel           =  GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.cur_level            = 1     
    self.grid_cost            = 0
    self.activity_id          = nil
    self.timerTable           = nil
    self.is_guide             = false
    self.next_open_state      = {
        map_id = 0,
        less_time = 0
    }
    self.count_down_timer     = nil
    self.trigger_timer        = nil
    self.resize_timer         = nil
end

function M:OnShow(activity_id)
    local uiElemsBinder = self.uiElemsBinder
    self.activity_id = activity_id
    self.sgProwlerModel:sgMapInfo(self.activity_id)
    self.timerTable = TimerTable.new()
    self:OnItemUpdate()
    self:OnActivityMainPageInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn,self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.watchBtn,self.OnClickWatch)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.taskBtn,self.OnClickTask)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickCurrencyBg)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyTipBtn,self.OnClickCurrencyTip)   
    UITools.AddSelfClickHandle(self,uiElemsBinder.focus,self.OnClickGuideFocus)   
    

    local tipBinder = self.tipBinder
    tipBinder.trigger.onPointEvent = function()
        tipBinder.go:SetActive(false)
    end

    ---地图切换
    local levelBinder = self.levelBinder
    UITools.AddSelfClickHandle(self,levelBinder.rightArrow,self.OnClickRight)
    UITools.AddSelfClickHandle(self,levelBinder.leftArrow,self.OnClickLeft)
    --内部事件
    Event.AddSelfListener(self, InternalEvt.on_sg_grid_select, self.OnGridSelect)
    Event.AddSelfListener(self, InternalEvt.on_sg_changerole, self.OnChangeRole)
    Event.AddSelfListener(self, InternalEvt.on_sg_switch_map, self.OnSgSwitchMap)
    Event.AddSelfListener(self, InternalEvt.on_sg_player_arrive, self.OnSgPlayerArrive)
    Event.AddSelfListener(self, InternalEvt.on_sg_trigger_events, self.OnSgTriggerEvents)
    Event.AddSelfListener(self, InternalEvt.on_sg_reloadmap, self.OnSgReloadmap)
    Event.AddSelfListener(self, InternalEvt.ON_RESOLUTION_CHANGE, self.OnResolutionChange)

    --网络事件
    Event.AddSelfListener(self, NetEvt.sgMapInfo, self.OnSgMapInfo)
    Event.AddSelfListener(self, NetEvt.sgChangeRole, self.OnSgChangeRole)
    Event.AddSelfListener(self, NetEvt.sgGoGrid, self.OnSgGoGrid)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnItemUpdate)
    Event.AddSelfListener(self, NetEvt.activity_main_page_info, self.OnActivityMainPageInfo)
    --组件
    self.walkPlayer:BindFocusCallBack(self,self.OnFouceCallBack)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickHome()
    CommonHelper.GameFlowLog("activity_sg_grid_btn_home_click")
    self.sgProwlerModel:ComeHome()
end

function M:OnClickWatch()
    CommonHelper.GameFlowLog("activity_sg_grid_btn_story_click")
    UIHelper.ShowView(UIViewDef.ActivitySgWatch,self.activity_id)
end

function M:OnClickHelp()
    CommonHelper.GameFlowLog("activity_sg_grid_btn_info_click")
    UIHelper.ShowView(UIViewDef.ActivitySgGuide,2)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_sg_grid_btn_back_click")
    self.sgProwlerModel:sgInfo(self.activity_id)
    Event.Brocast(InternalEvt.on_sg_page_router,1)
    self:Close()
end

function M:OnClickTask()

    local is_moveing = self.walkPlayer:GetIsMoveing()
    if is_moveing then
        return
    end
    CommonHelper.GameFlowLog("activity_sg_grid_btn_task_click")
    local role_id = self.walkPlayer:GetRoleId()
    local bubble_config = self.walkRole:GetBubbleConfig()
    UIHelper.ShowView(UIViewDef.ActivitySgTask,self.activity_id,nil,role_id,bubble_config)
end

function M:OnClickCurrencyBg(go)
    CommonHelper.GameFlowLog("activity_sg_grid_btn_token_info_click")
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..act_item_id], pos)
end

function M:OnClickCurrencyTip(go)
    local tipBinder = self.tipBinder
    tipBinder.go:SetActive(true)
end

function M:OnClickGuideFocus(go)
    if self.is_guide then
        self.is_guide = false
        self.uiElemsBinder.guideMask:SetActive(false)
        go:SetActive(false)
        self.guideModel:SetIsGuide(self.is_guide)
    end
    --移动
    local cur_map_id = self.walkMap:GetMapId()
    local toIdx = 5
    self.sgProwlerModel:sgGoGrid(self.activity_id,cur_map_id,toIdx)
end

function M:OnGridSelect(grid)

    --地图有没有解锁
    local cur_map_id = self.walkMap:GetMapId()
    local map_data = self.sgProwlerModel:GetMapDataByIdx(cur_map_id)
    if not map_data.isUnlock then
        CommonHelper.ShowTips(i18NStr.sg_activity_tips_lv_open)
        return
    end

    --时候到了？
    local cur_time = CommonHelper.GetCurrSrvTime()
    if map_data.openAt > cur_time then
        local tip = string.format(i18NStr.sg_activity_tips_lv_open_time,DateUtil.FormatServerTime(map_data.openAt))
        CommonHelper.ShowTips(tip)
        return
    end
    --判断有没有解锁
    local toIdx = grid:GetIdx()
    CommonHelper.GameFlowLog("activity_sg_grid_btn_grid_click",toIdx,cur_map_id)
    --原地？
    local cur_idx = self.walkPlayer:GetGridIdx()
    if cur_idx == toIdx then
        return
    end

    --移动中
    local is_moveing = self.walkPlayer:GetIsMoveing()
    if is_moveing then
        return
    end

    local can_move_next = self.sgProwlerModel:GetCanMoveNext()
    if not can_move_next then
        return
    end
    --开始移动
    self.sgProwlerModel:sgGoGrid(self.activity_id,cur_map_id,toIdx)
end

function M:TriggerOneByOne(events,idx,call_back)
    self:StopTriggerTimer()
    if events == nil then
        return
    end
    local eventId = events[idx]
    if eventId == nil then
        call_back()
        return
    end
    local eventType = self.sgProwlerModel:GetEventTypeByEventID(eventId)

    --事件触发效果
    if eventType == EventType.StoryEvent then
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        if config then
            local cfg = config[eventId]
            local story_name = "story_"..cfg.storyID
            CommonHelper.PlayStoryByFileName(story_name,function (is_skip)
                if self.timerTable then 
                    self.timerTable:Append(function ()
                        self:TriggerOneByOne(events,idx + 1,call_back)
                    end,0.0,1)
                end
            end,true)
        end
    end

    if eventType == EventType.RewardEvent then
        --奖励
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        if config then
            local cfg = config[eventId]
            local data = {itemId = cfg.itemID,num = cfg.itemNum}  
            self.awardTip:Trigger(3,data)
            self:TriggerOneByOne(events,idx + 1,call_back)
            return
        end
    end

    if eventType == EventType.MsgEvent then
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        if config then
            local cfg = config[eventId]
            if cfg then
                if cfg.icon == "tips" then
                    self.awardTip:Trigger(2,cfg)
                else
                    self.awardTip:Trigger(1,cfg)
                end
            end
        end
        self:TriggerOneByOne(events,idx + 1,call_back)
    end

    --特殊事件
    if eventType == EventType.FaceEvent then
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        local cfg = config[eventId]
        if cfg then
            local bubble_config = self.walkRole:GetBubbleConfig()
            local role_id = self.walkPlayer:GetRoleId()
            if eventId >= 12 and  eventId <= 19 then
                --任务
                UIHelper.ShowView(UIViewDef.ActivitySgTask,self.activity_id,cfg.arg,role_id,bubble_config)
                self:TriggerOneByOne(events,idx + 1,call_back)
            elseif eventId >= 21 and eventId <= 29 then
               --切换关卡
               self.cur_level = cfg.arg
               self:RefreshLevelInfo()
               self:TriggerOneByOne(events,idx + 1,call_back)
            else
                if eventId == 1 then
                    UIHelper.ShowView(UIViewDef.ActivitySgTask,self.activity_id,nil,role_id,bubble_config)
                    self:TriggerOneByOne(events,idx + 1,call_back)
                end
                if eventId == 2 then
                    UIHelper.HideView(UIViewDef.ActivitySgTask)
                    self:TriggerOneByOne(events,idx + 1,call_back)
                end
                if eventId == 3 then
                    --打开活动开场动画界面
                    UIHelper.ShowView(UIViewDef.ActivitySgStart,function ()
                        self:TriggerOneByOne(events,idx + 1,call_back)
                    end)
                end
                if eventId == 4 then
                    --打开活动结束动画界面
                    UIHelper.ShowView(UIViewDef.ActivitySgEnd,function ()
                        self:TriggerOneByOne(events,idx + 1,call_back)
                    end)
                end

                if eventId == 5 then
                    --活动主界面变更为【无人】
                    Event.Brocast(InternalEvt.on_sg_trigger_display,eventId)
                    self:TriggerOneByOne(events,idx + 1,call_back)
                end
                if eventId == 6 then
                    --活动主界面变更为【正常】
                    Event.Brocast(InternalEvt.on_sg_trigger_display,eventId)
                    self:TriggerOneByOne(events,idx + 1,call_back)
                end
            end
        end
        return
    end

    if eventType == EventType.GridEvent then
        --格子事件变更
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        local cfg = config[eventId]
        if cfg then
            --当前地图
            local cur_mapId = self.walkMap:GetMapId()
            local is_ok,new_grid_data,has_unlock_grid = self.sgProwlerModel:RefreshGirdData(cur_mapId,cfg)
            if new_grid_data.mapID == cur_mapId then
                if is_ok then

                    if has_unlock_grid then
                        SoundManager.PlayWithPath("actsg", "se_grid_unlock", SoundType.UIBg)
                    end
                
                    local new_map_data = self.sgProwlerModel:GetMapDataByIdx(cur_mapId)
                    if new_map_data then
                        self.walkMap:RefreshDisplay(new_map_data.grids)
                    end
                    if new_grid_data.fouce then
                        local back_id = self.walkPlayer:GetGridIdx()
                        self.walkMap:FocusByIdx(new_grid_data.gridID,back_id,true)
                    end
                end
            end
        end
        self:TriggerOneByOne(events,idx + 1,call_back)
        return
    end

    if eventType == EventType.MapEvent then
        --地图事件
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        local cfg = config[eventId]
        if cfg then
            --刷新地图数据
            local cur_mapId = self.walkMap:GetMapId()
            local is_ok,new_map_data,focus_idx,has_unlock_grid = self.sgProwlerModel:RefreshMapData(cfg)
            --当前地图
            if cfg.mapID == cur_mapId then 
                if is_ok then
                    self.walkMap:RefreshDisplay(new_map_data.grids)

                    if has_unlock_grid then
                        SoundManager.PlayWithPath("actsg", "se_grid_unlock", SoundType.UIBg)
                    end
                    --聚焦
                    if focus_idx then
                        local back_id = self.walkPlayer:GetGridIdx()
                        self.walkMap:FocusByIdx(focus_idx,back_id,true)
                    end
                end
            end
        end
        self:TriggerOneByOne(events,idx + 1,call_back)
        return
    end

    if eventType == EventType.ProgressEvent then
        --任务进度事件
        self.sgProwlerModel:sgInfo(self.activity_id)
        self:TriggerOneByOne(events,idx + 1,call_back)
        return
    end

    if eventType == EventType.PartnerEvent then
        --搭档事件
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        local cfg = config[eventId]
        if cfg then
            self.walkRole:SetDisplay(cfg.role,eventId)
            if cfg.forceChange == 1 then
                self.walkRole:SetCurRole(cfg.defaultRole)
                local role_id = self.walkRole:GetSelectRoleId()
                self.walkPlayer:SetRole(role_id)
                local bubble_config = self.walkRole:GetBubbleConfig()
                Event.Brocast(InternalEvt.on_sg_partner_change,role_id,bubble_config)
                            
            end
        end
        self:TriggerOneByOne(events,idx + 1,call_back)
        return
    end

    if eventType == EventType.TaskEvent then
        --任务标题变化
        local config = self.sgProwlerModel:GetConfigByType(eventType)
        local cfg = config[eventId]
        if cfg then
            self.sgProwlerModel:RefreshTaskInfo(cfg)
        end
        self:TriggerOneByOne(events,idx + 1,call_back)
    end
end

function M:OnFouceCallBack(pos)
    self.walkMap:FocusByPos(pos)
end

function M:OnChangeRole(role_num,role_id)
    if role_num == nil then
        return
    end
    local cur_role_id = self.walkPlayer:GetRoleId()
    if cur_role_id == role_id then
        return 
    end
    CommonHelper.GameFlowLog("activity_sg_grid_btn_partner_list_choose",role_num)
    --请求协议
    local map_id = self.walkMap:GetMapId()
    self.sgProwlerModel:sgChangeRole(self.activity_id,map_id,role_num,role_id)
end

function M:OnSgSwitchMap(map_id,grid_id)
    local cur_map_id = self.walkMap:GetMapId()
    local cur_grid = self.walkPlayer:GetGridIdx()
    if cur_map_id == map_id then
        --切换格子
        if cur_grid ~= grid_id then
            local grid = self.walkMap:GetGridByIdx(grid_id)
            if grid then
                local pos = grid:GetPos()
                self.walkPlayer:SetPos(pos)
                self.walkPlayer:SetGridIdx(grid_id)
            end
        end
    else
        self.cur_level = map_id
        self:RefreshLevelInfo()
    end
end

function M:OnSgPlayerArrive(item,is_last)
    local grid_idx = item.grid_idx
    local grid = self.walkMap:GetGridByIdx(grid_idx)
    if grid then
        local cur_map_id = self.walkMap:GetMapId()        
        local display_data = self.sgProwlerModel:GetMapGrid(cur_map_id,grid_idx)
        if item.stop_grid then
            if display_data.isUnlock then
                CommonHelper.ShowTips(string.format(i18NStr.sg_activity_tips_item,self.grid_cost))
            else
                local show_tip_key = string.format("act_sg_grid_lock_tips_%s",cur_map_id)
                local tip = i18NStr[show_tip_key]
                if tip then
                    CommonHelper.ShowTips(tip)
                else
                    CommonHelper.ShowTips(i18NStr.act_sg_map_tips_010)
                end
            end

            ---/弹出奖励/--
            local go_rewards = self.sgProwlerModel:GetGoRewards()
            if go_rewards and #go_rewards > 0 then
                --展示奖励
                local show_rewards = {}
                for k,v in pairs(go_rewards or {}) do
                    local data = {itemId = v.itemId,num = v.count,category = v.category}  
                    table.insert(show_rewards,data)
                end
                CommonHelper.ShowReward(show_rewards)
                --清空数据
                self.sgProwlerModel:CleanGoRewards()
            end

            --尝试刷新地图
            self.sgProwlerModel:TryReloadMaps()
            --尝试弹出称号
            self.sgProwlerModel:TryPopTitle()

        end

        --刷新格子连接表现
        if display_data.ready_trigger then
            display_data.ready_trigger = nil
            SoundManager.PlayWithPath("actsg", "se_grid_trigger", SoundType.UIBg)
            local new_map_data = self.sgProwlerModel:GetMapDataByIdx(cur_map_id)
            if new_map_data then
                self.walkMap:RefreshDisplay(new_map_data.grids)
            end
            CommonHelper.GameFlowLog("activity_sg_grid_btn_grid_trigger",display_data.gridID,cur_map_id)
            self:TriggerOneByOne(item.events,1,function ()
                --展示随机奖励
                if is_last then
                    local go_rewards = self.sgProwlerModel:GetGoRewards()
                    if go_rewards and #go_rewards > 0 then
                        --展示奖励
                        local show_rewards = {}
                        for k,v in pairs(go_rewards or {}) do
                            local data = {itemId = v.itemId,num = v.count,category = v.category}  
                            table.insert(show_rewards,data)
                        end
                        CommonHelper.ShowReward(show_rewards)
                        --清空数据
                        self.sgProwlerModel:CleanGoRewards()
                    end
                    --尝试刷新地图
                    self.sgProwlerModel:TryReloadMaps()
                    --尝试弹出称号
                    self.sgProwlerModel:TryPopTitle()
                else
                    self.walkPlayer:MoveNext()
                end
            end)
        else
            self.walkPlayer:MoveNext()
        end
    end

    if is_last then
        self.walkRole:SetIdleBulle()
    end
end

function M:OnSgTriggerEvents(events)
    --递归
    self:TriggerOneByOne(events,1,function ()
        local task_rewards = self.sgProwlerModel:GetTaskReward()
        if task_rewards and #task_rewards > 0 then
            CommonHelper.ShowReward(task_rewards)
            self.sgProwlerModel:CleanTaskReward()
        end
    end)
end

function M:OnSgReloadmap(map_id)
    local cur_map_id = self.walkMap:GetMapId()
    if cur_map_id ~= map_id then
        return 
    end
    self:RefreshLevelInfo()
end

function M:OnResolutionChange()
    self:StopResizeTimer()
    self.resize_timer = self.timerTable:Append(function()
        local pos = self.walkPlayer:GetPos()
        self.walkMap:FocusByPos(pos)
    end,0.1,1)
end

function M:OnClickRight()
    local is_moveing = self.walkPlayer:GetIsMoveing()
    if is_moveing then
        return
    end
    self.cur_level = self.cur_level + 1
    local max_level = self.sgProwlerModel:GetMaxLevel()
    if self.cur_level >= max_level then
        self.cur_level = max_level
    end
    local cur_map_id = self.walkMap:GetMapId()
    if cur_map_id ~= self.cur_level then
        CommonHelper.GameFlowLog("activity_sg_grid_btn_level_down_click")
        self:RefreshLevelInfo()
    end
end

function M:OnClickLeft()
    local is_moveing = self.walkPlayer:GetIsMoveing()
    if is_moveing then
        return
    end
    self.cur_level = self.cur_level - 1
    if self.cur_level <= 1 then
        self.cur_level = 1
    end

    local cur_map_id = self.walkMap:GetMapId()
    if cur_map_id ~= self.cur_level then
        CommonHelper.GameFlowLog("activity_sg_grid_btn_level_up_click")
        self:RefreshLevelInfo()
    end
end

function M:RefreshLevelArrow()
    local levelBinder = self.levelBinder
    local key = string.format("act_sg_lv_name_0%s",self.cur_level)
    if self.cur_level>= 10 then
        key = string.format("act_sg_lv_name_%s",self.cur_level)
    end
    levelBinder.levelName.text = i18NStr[key]
    if self.cur_level <= 1 then
        levelBinder.leftArrowImg.color = GreyColor
    else
        levelBinder.leftArrowImg.color = NormalColor
    end
    local max_level = self.sgProwlerModel:GetMaxLevel()
    if self.cur_level >= max_level then
        levelBinder.rightArrowImg.color = GreyColor
    else
        levelBinder.rightArrowImg.color = NormalColor
    end
end

function M:RefreshLevelInfo()

    self:RefreshLevelArrow()
    --清空标记
    self.sgProwlerModel:CleanReadyTriggerFlag(self.cur_level)
    local map_data = self.sgProwlerModel:GetMapDataByIdx(self.cur_level)
    if map_data == nil then
        return
    end

    local parent = self.walkMap:GetRoot()
    self.walkPlayer:SetParent(parent)
    --刷新地图
    self.walkMap:GenGrids(self.cur_level,map_data.grids)
    local container = self.walkMap:GetContainer()
    self.walkPlayer:SetParent(container)

    --停止倒计时
    self:StopCountDownTimer()

    self.next_open_state.less_time = 0
    self.next_open_state.map_id = self.cur_level

    --时间是否满足
    local cur_time = CommonHelper.GetCurrSrvTime()
    local show_tip = false
    local is_unlock = true
    if map_data.openAt > cur_time then
        show_tip = true
        is_unlock = false
        local tip = string.format(i18NStr.sg_activity_tips_lv_open_time,DateUtil.FormatServerTime(map_data.openAt))
        CommonHelper.ShowTips(tip)
        --时间没到没解锁，开始倒计时
        self.next_open_state.less_time = map_data.openAt - cur_time
        self:StartOpenTimer()
    end

    if map_data.isUnlock == false then
        is_unlock = false
        if not show_tip  then
            CommonHelper.ShowTips(i18NStr.sg_activity_tips_lv_open)
        end
    end

    --是否解锁
    if not is_unlock then
        self.walkPlayer:SetActive(false)
        self.walkMap:FocusByIdx(1,nil,false)
    else
        --尝试解锁这个地图
        self.sgProwlerModel:TryUnLockMap(self.cur_level)
        local grid = self.walkMap:GetGridByIdx(map_data.gridID)
        if grid then
            local pos = grid:GetPos()
            self.walkPlayer:SetPos(pos)
            self.walkPlayer:SetGridIdx(map_data.gridID)
            self.walkMap:FocusByPos(pos)
            local start_grid_data = self.sgProwlerModel:TriggeredStartGrid(self.cur_level,map_data.gridID)
            if start_grid_data then
                grid:SetDisplay(start_grid_data)
            end
        end
        self.walkPlayer:SetActive(true)
    end
    self.walkMap:PlayAppearAim(self.walkPlayer:GetLocalPos())
    self:PlayActBGM(self.cur_level)
end

function M:OnSgMapInfo(data,req_data)
    local walk_data = self.sgProwlerModel:GetWalkData()
    if walk_data == nil then
        return
    end
    --是否开启引导
    local uiElemsBinder = self.uiElemsBinder
    self.is_guide = walk_data.isFirst
    if self.is_guide then
        walk_data.isFirst = false 
        uiElemsBinder.guideMask:SetActive(true)
        --step1：播放序章剧情
        CommonHelper.PlayStoryByFileName(start_story_name,function(chapter_id)
            --step2：打开玩法简介
            UIHelper.ShowView(UIViewDef.ActivitySgGuide,2,function()
                --step3：引导点击格子
                self.guideModel:SetIsGuide(self.is_guide)
                local grid = self.walkMap:GetGridByIdx(5)
                if grid then
                    local world_pos = grid:GetPos()
                    uiElemsBinder.focus.transform.position = world_pos
                    uiElemsBinder.focusMask.gameObject:SetActive(true)
                    uiElemsBinder.focus:SetActive(true)
                    uiElemsBinder.focusMask:SquareExecute(uiElemsBinder.focusMask.gameObject,uiElemsBinder.focus.gameObject, self.viewCanvas.gameObject)
                else
                    uiElemsBinder.guideMask:SetActive(false)
                end
            end)
        end)
    else
        uiElemsBinder.guideMask:SetActive(false)
    end
    
    self.grid_cost = walk_data.cost
    self.walkRole:SetDisplay(walk_data.roleNumList,walk_data.roleEventID)
    self.walkRole:SetCurRole(walk_data.roleNum)
    --生成地图
    local map_id = walk_data.mapID
    local grid_id = walk_data.gridID
    local maps = walk_data.maps
    local map_config = self.sgProwlerModel:GetMapDataByIdx(map_id)
    self.walkMap:GenGrids(map_id,map_config.grids)

    --地图是否开放
    local is_map_open = self.sgProwlerModel:GetMapIsOpen(map_id)
    if is_map_open then
        local grid = self.walkMap:GetGridByIdx(grid_id)
        if grid then
            local pos = grid:GetPos()
            local container = self.walkMap:GetContainer()
            local role_id = self.walkRole:GetSelectRoleId()
          
            self.walkPlayer:SetPos(pos)
            self.walkPlayer:SetParent(container)
            self.walkPlayer:SetGridIdx(grid_id)
            self.walkMap:FocusByIdx(grid_id,nil,false)
            self.walkPlayer:SetRole(role_id)
            self.walkPlayer:SetActive(true)
        end
    else
        self.walkPlayer:SetActive(false)
    end
    self.walkMap:PlayAppearAim(self.walkPlayer:GetLocalPos())
    --设置当前的地图
    self.cur_level = map_id
    local levelBinder = self.levelBinder

    local key = string.format("act_sg_lv_name_0%s",self.cur_level)
    if self.cur_level>= 10 then
        key = string.format("act_sg_lv_name_%s",self.cur_level)
    end
    levelBinder.levelName.text = i18NStr[key]
    self:RefreshLevelArrow()
    --处理任务
    self.sgProwlerModel:InitTaskInfo()
    self:TriggerOneByOne(walk_data.taskChangeEvents,1,function()


    end)
    --当前的免费次数
    self:RefreshFreeTimes()
    self:PlayActBGM(self.cur_level)
end

function M:RefreshFreeTimes()
    local main_page_data = self.sgProwlerModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    if main_page_data.freeCostTimes <= 0 then
        uiElemsBinder.freeNum.text = ""
    else
        uiElemsBinder.freeNum.text = string.format(i18NStr.sg_activity_tips_free,main_page_data.freeCostTimes)
    end
end

function M:OnSgChangeRole(data,req_data)
    if req_data == nil then
        return
    end
    local role_id = req_data.roleId
    self.walkPlayer:SetRole(role_id)
end


function M:OnSgGoGrid(data,req_data)
    if data == nil then
        return
    end

    local container = self.walkMap:GetContainer()
    local cur_map_id = self.walkMap:GetMapId()
    local new_map_id = data.mapID
    local grid_idx = data.gridID

    if #data.pathGrids == 0 then
        local currency_num = self:GetCostItemNum()
        if currency_num < 10 then
            CommonHelper.ShowTips(i18NStr.sg_activity_tips_item)
        else
            if cur_map_id >= 4 and cur_map_id <= 9 then
                local key = string.format("act_sg_grid_lock_tips_%s",cur_map_id)
                CommonHelper.ShowTips(i18NStr[key])
            else
                CommonHelper.ShowTips(i18NStr.act_sg_map_tips_010)
            end
        end
    end

    --是否到达
    local last_grid_idx = data.pathGrids[#data.pathGrids]
    local is_arrive = grid_idx == last_grid_idx
    if cur_map_id ~= new_map_id then
        --切换地图
        log("change map !")
    else
        --当前地图
        --路径
        local start_grid = self.walkMap:GetGridByIdx(self.walkPlayer:GetGridIdx())
        local move_paths = {}
        local paths = data.pathGrids or {}
        local pre_grids = {pos = start_grid:GetLocalPos(),map_id = cur_map_id,events = {},grid_idx = start_grid:GetIdx()}
        for i = 1,#paths do
            local idx = paths[i]
            local grid = self.walkMap:GetGridByIdx(idx)
            if grid then
               local display_data = self.sgProwlerModel:GetMapGrid(cur_map_id,idx)
               if display_data then
                    local pos = grid:GetLocalPos()
                    local events = display_data.events
                    local item = {pos = pos,map_id = cur_map_id,events = events ,grid_idx = idx}
                    pre_grids = {pos = pos,map_id = cur_map_id,events = {},grid_idx = idx}
                    table.insert(move_paths,item)
               end
            end
        end
        --停止的格子
        if data.stopGridID and data.stopGridID > 0 then
            local grid = self.walkMap:GetGridByIdx(data.stopGridID)
            if grid then
                local pos = grid:GetLocalPos()
                local item = {pos = pos,map_id = cur_map_id,events = {} ,grid_idx = data.stopGridID,stop_grid = true}
                table.insert(move_paths,item)
                --回到最终的格子
                table.insert(move_paths,pre_grids)
            end
        end

        --开始移动
        if #move_paths > 0 then
            local is_active = self.walkPlayer:GetIsActive()
            if not is_active then
                self.walkPlayer:SetActive(true)
            end
            self.walkRole:PlayMoveBubble()
            self.walkPlayer:SetMovePath(move_paths)
            self.walkPlayer:MoveNext()
        else
            log("move path is null")
        end
    end

    self:RefreshFreeTimes()
end


function M:PlayActBGM(lv)

    local bg_name = BgmCfg.LvBgm2
    if lv <= 5 or lv == 10 then
        bg_name = BgmCfg.LvBgm1
    end
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath("storyBgm", bg_name, SoundType.back, true)
    end  
end

function M:StartOpenTimer()
    if self.next_open_state.less_time > 0 then
        self.count_down_timer = self.timerTable:Append(function()        
            self.next_open_state.less_time = self.next_open_state.less_time - 1
            if self.next_open_state.less_time <= 0 then
                self:TryOpenMap(self.next_open_state.map_id)
                self:StopCountDownTimer()
            end
        end,1,-1)
    end
end

function M:TryOpenMap(map_id)
    --尝试开启这个这个地图
    local cur_map_id = self.walkMap:GetMapId()
    if cur_map_id == map_id then
        --解锁这个地图
        self.cur_level = map_id
        self:RefreshLevelInfo()
    end
end

function M:GetCostItemNum()
    local num = self.bagpackModel:GetItemNum(act_item_id)
    return num
end

function M:OnItemUpdate()
    local uiElemsBinder = self.uiElemsBinder
    local num = self:GetCostItemNum()
    uiElemsBinder.currencyNum.text = num
end

function M:OnActivityMainPageInfo()
    local main_page_data = self.sgProwlerModel:GetMainPageData()
    if main_page_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRedPoint:SetActive(main_page_data.redPointTask)
end

function M:OnClose()
    self.guideModel:SetIsGuide(false)
end

--界面销毁
function M:OnDestroy()
    self.walkMap:Destroy()
    self.walkRole:Destroy()
    self.awardTip:Destroy()
    self.phoneCmp:Destroy()
    self.walkPlayer:Destroy()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountDownTimer()
    self:StopResizeTimer()
    self:StopTriggerTimer()
end

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StopResizeTimer()
    if self.resize_timer then
        self.resize_timer:Stop()
        self.resize_timer = nil
    end
end

function M:StopTriggerTimer()
    if self.trigger_timer then
        self.trigger_timer:Stop()
        self.trigger_timer = nil
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.walkMap:UpdateLanguage()
    self.walkRole:UpdateLanguage()
    self.awardTip:UpdateLanguage()
    self.walkPlayer:UpdateLanguage()
    self.phoneCmp:UpdateLanguage()
    local content = (i18NStr.sg_activity_rule_102 or "").."\n"..(i18NStr.sg_activity_rule_103 or "").."\n"..(i18NStr.sg_activity_rule_104 or "")
    local tipBinder = self.tipBinder
    tipBinder.content.text = content
    local lan_type = LocalizationUtil.GetLanguage()
    if lan_type == LanguageType.English then
        tipBinder.content.fontSize = 22
    else
        tipBinder.content.fontSize = 26
    end
end

return M
