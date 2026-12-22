--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/02/17 10:28:38
    Comment:    
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local PrefabLoader = require "Modules/Resource/PrefabLoader"
local M = class(UIViewBase)
local lightColor = Color.New(1, 1, 1, 1)   
local greyColor = Color.New(154 / 255,144 / 255, 144 / 255, 1) 

local cache_vec3 = Vector3.New(0, 0, 0)

local LevelType = {
    Story = 0,
    Boss = 1,
    EX  = 2
}
-- #8784df
local RollMapType = {
    Replay = 1,
    RunThenStop = 2,
    Stop = 3,
}

local MissType = {
    Chest = "activity_main_bg_box",
    Book  = "activity_main_bg_book",
    Sword = "activity_main_bg_jian",
}

local act_bgm_music = "bgm_event_whiteLover"

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d %H:%M", timestamp)
end

local get_less_time = function(sec)

    if sec == nil or sec == 0 then
        return ""
    end
    local hour = math.floor(sec / 3600)
    local min = math.max(0, math.floor(sec / 60) % 60)
    local sec = math.max(0, math.floor(sec % 60))
    return string.format("%.2d:%.2d:%.2d",hour,min,sec)
end

--设置
local id_2_spine_name = {
    [1] = "50000",
    [2] = "50001",
    [3] = "50002",
    [4] = "50004",
    [5] = "50003",
    [6] = "50001",
    [7] = "50005"
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.whiteLoverModel = GameModules.ModelMgr:GetModel(EModelType.WhiteLoverModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.prefabLoader = PrefabLoader.new()
    self.count_down_timer = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self.curTime = 0 
    self.activity_data = nil
    self.activity_id = nil
    self.is_first_enter = true
    self.old_level_state = nil
    self.map_roll_timer = nil
    self.open_timer = nil
    self.map_roll_type = RollMapType.Stop
    self.map_ball_trans = nil
    self.angle_speed = -30
    self.total_run_angle = 180  --进行地图滚动效果时，滚动的度数距离(滚动多少遇到什么)
    self.cur_run_angle = 0 --当前的距离
    self.team_go_list = {}
    self.level_eles = {} --关卡ele go
    self.need_count_down_levels = {} --需要倒计时的关卡
end

function M:OnShow(activity_data)
    if activity_data == nil then
       self:Close()
       return
    end
    self.curTime = activity_data.currentTime
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    self.map_ball_trans = self.uiElemsBinder.mapBoll.transform
    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
    self:RefreshActTime()
    self:PlayRollMap()
    self:PlayActBGM()
    if activity_data.currentTime >= activity_data.endTime then
        self.refresh_ex_show = true
        self.whiteLoverModel:SetIsExTime(true)
    end
    self.activityModel:activityList()

    if self.whiteLoverModel:GetIsFirstEnter() then
        UIHelper.ShowView(UIViewDef.ActivityWhiteLoverEnvelope)
        self.whiteLoverModel:DoneFirstEnter()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.taskBtn, self.OnClickTask)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickActTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.guideBtn, self.OnClickActGuide)
    UITools.AddSelfClickHandle(self, uiElemsBinder.watchBtn, self.OnClickActWatch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.clickEvent, self.OnClickEvent)

    if uiElemsBinder.currencyBg then
        UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickGoods)
    end

    --关卡点击事件
    for idx,lvItem in pairs(uiElemsBinder.levelItems or {}) do
        UITools.AddSelfClickHandle(self, lvItem, self.OnClickLevelItem,idx)
    end
    ---------------------NET_EVENT
    Event.AddSelfListener(self, NetEvt.fantasyAdvInfo, self.OnFantasyAdvInfo)
    Event.AddSelfListener(self, NetEvt.fantasyAdvTriggerStory, self.OnFantasyAdvTriggerStory)
    Event.AddSelfListener(self, NetEvt.fantasyAdvFight, self.OnFantasyAdvFight)
    Event.AddSelfListener(self, NetEvt.fantasyAdvReceiveLevelAward, self.OnFantasyAdvReceiveLevelAward)
    Event.AddSelfListener(self, NetEvt.fantasyAdvTaskProgress, self.OnFantasyAdvTaskProgress)
    Event.AddSelfListener(self, NetEvt.fantasyAdvReceiveTaskAward, self.OnFantasyAdvReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnItemUpdate)
    Event.AddSelfListener(self, "make_roll", self.OnMakeRole)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    self:StopCountDownTimer()
    self:StopMapRollTimer()
    self:StopOpenTimer()
end

---------------------------------------------------------------------

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:StopMapRollTimer()
    if self.map_roll_timer then
        self.map_roll_timer:Stop()
        self.map_roll_timer = nil
    end
end

function M:StopOpenTimer()
    if self.open_timer then
        self.open_timer:Stop()
        self.open_timer = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickActTip()
    UIHelper.ShowView(UIViewDef.ActivityWhiteLoverTip)
end

function M:OnClickActGuide()
    UIHelper.ShowView(UIViewDef.ActivityWhiteLoverGuide)
end

function M:OnClickActWatch()
    local level_datas = self.whiteLoverModel:GetLevelData()
    if level_datas == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityWhiteLoverWatch,level_datas)
end

function M:OnClickEvent()
    --自动领取奖励
    local uiElemsBinder = self.uiElemsBinder
    local level_datas = self.whiteLoverModel:GetLevelData()
    for idx,item in pairs(uiElemsBinder.levelItems or {}) do
        if level_datas then
            local data = level_datas[idx]
            if data then
                if data.status == EnumDefine.TaskStatus.Finish then
                    self.whiteLoverModel:fantasyAdvReceiveLevelAward(self.activity_id,data.level)
                    return
                end
            end
        end   
    end

    if self.map_roll_type == RollMapType.Replay then
        return
    end
    
    local main_page_data = self.whiteLoverModel:GetMainPageData()
    if main_page_data then
        local cur_lv = main_page_data.level
        self:OnClickLevelItem(nil,cur_lv)
    end
end

function M:OnClickGoods(go)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = 10071, num = 1}, go.transform.position)
end

function M:OnClickTask()
    CommonHelper.GameFlowLog("activity_FA_quests_click")
    UIHelper.ShowView(UIViewDef.ActivityWhiteLoverTask,self.activity_data)
end

function M:OnClickLevelItem(go,idx)
    local level_datas = self.whiteLoverModel:GetLevelData()
    if level_datas then
        local data = level_datas[idx]
        if data then
            if data.status == EnumDefine.TaskStatus.Finish then
                self.whiteLoverModel:fantasyAdvReceiveLevelAward(self.activity_id,data.level)
                CommonHelper.GameFlowLog("activity_FA_rewards_click",data.level)
            else
                CommonHelper.GameFlowLog("activity_FA_challenge_click",data.level)
                UIHelper.ShowView(UIViewDef.ActivityWhiteLoverLevel,data,self.activity_id)
            end
        end
    end
end

function M:OnClickActGoods(go)
    local id = 10030
    local num = 1
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
end

function M:OnFantasyAdvInfo(data,req_data)
    self:RefreshBaseInfo()
    self:RefreshLevels()
    self:RefreshTeams()

    if self.is_first_enter then
        -- 滚动到最近的一项
        local uiElemsBinder = self.uiElemsBinder 
        local main_page_data = self.whiteLoverModel:GetMainPageData()
        if main_page_data then
            local cur_lv = main_page_data.level
            if cur_lv < 6 then
                uiElemsBinder.scrollView.horizontalNormalizedPosition = 0
            elseif cur_lv > 15 then
                uiElemsBinder.scrollView.horizontalNormalizedPosition = 1
            else
                uiElemsBinder.scrollView.horizontalNormalizedPosition = (cur_lv - 5) * 0.1
            end
        end
    end
    self.is_first_enter = false
end

function M:OnFantasyAdvTriggerStory(data,req_data)
    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
end

function M:OnFantasyAdvFight(data,req_data)
    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
end

function M:OnFantasyAdvReceiveLevelAward(data,req_data)
    --重新请求界面数据
    local level_datas = self.whiteLoverModel:GetLevelData()
    if level_datas then
        local lv = req_data.level
        local data = level_datas[lv]
        if data and data.award then
            local awards = {}
            for _, award_data in ipairs(data.award) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            CommonHelper.ShowReward(awards)
        end
    end
    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
end

function M:OnFantasyAdvTaskProgress(data,req_data)
    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
end

function M:OnFantasyAdvReceiveTaskAward(data,req_data)
    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
end

function M:OnActivityList(data,req_data)
    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:RefreshActTime()
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnCMDActivityTaskFinish()

    self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
end

function M:OnItemUpdate()
    --刷新货币显示
    local uiElemsBinder = self.uiElemsBinder
    local num = self.bagpackModel:GetItemNum(10071)
    uiElemsBinder.currencyNum.text = CommonHelper.SplitNumberByChar(num,3,",")
end

function M:StartCountDown()
    if not self.is_activity_end then
        local aim_act = self.activityModel:GetAimActivity(self.activity_id)
        if aim_act then
            self:StopCountDownTimer()
            self.curTime = aim_act.currentTime
            self.count_down_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime and self.refresh_ex_show == false then
                    self.refresh_ex_show = true
                    self.whiteLoverModel:SetIsExTime(true)
                end
                if self.curTime >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountDownTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:ShowActEndNotice()
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self:Close()
end

function M:GetOrCreateLevelEle(idx,go)

    if self.level_eles[idx] then
        return self.level_eles[idx]
    end
    local ele = CommonHelper.GetUIElemBinder(go)
    self.level_eles[idx] = ele
    return ele
end


--刷新所有关卡的显示
function M:RefreshLevels()
    local uiElemsBinder = self.uiElemsBinder
    local level_datas = self.whiteLoverModel:GetLevelData()
    local home_data = self.whiteLoverModel:GetMainPageData()
    self.need_count_down_levels = {}

    if level_datas then
        for idx,item in pairs(uiElemsBinder.levelItems or {}) do
            local data = level_datas[idx]
            if idx <= #level_datas then
                item:SetActive(true)
                local data = level_datas[idx]
                local ele = self:GetOrCreateLevelEle(idx,item)
                local is_open = (data.status == EnumDefine.TaskStatus.Todo or  data.status == EnumDefine.TaskStatus.Doing)
                local is_done = data.status == EnumDefine.TaskStatus.Finish or data.status == EnumDefine.TaskStatus.Received
                local is_reced = data.status == EnumDefine.TaskStatus.Received
                local is_can_rec = data.status == EnumDefine.TaskStatus.Finish

                ele.openTime.text = get_less_time(data.releaseAt - self.curTime)
                ele.openTime.gameObject:SetActive(data.releaseAt > 0 and data.status == EnumDefine.TaskStatus.Lock and (data.releaseAt - self.curTime) > 0)
                --是否有倒计时开启条件
                if data.releaseAt > 0 and data.status == EnumDefine.TaskStatus.Lock and (data.releaseAt - self.curTime) > 0 then
                    local item = { ele = ele, releaseAt = data.releaseAt,level = idx}
                    table.insert(self.need_count_down_levels,item)
                end
                
                ele.redPoint:SetActive(data.status == EnumDefine.TaskStatus.Finish)
                ele.doing:SetActive(home_data.level == idx)
                ele.bgEx.gameObject:SetActive(home_data.level == idx)
                ele.chest:SetActive(is_can_rec)
                ele.book:SetActive((not is_can_rec) and data.type == LevelType.Story)
                ele.book:GetComponent("Image").color = data.status == EnumDefine.TaskStatus.Lock and greyColor or lightColor

                ele.sword:SetActive(false)
                ele.done:SetActive(is_reced)
                ele.levelNum.gameObject:SetActive(true)
                ele.levelNum.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel","activity_main_numeral_"..idx)
                ---线的连接
                if is_reced then
                    ele.line.color = lightColor
                else
                    ele.line.color = greyColor
                end
    
                if is_open or is_done then
                    ele.bg.color = lightColor
                    ele.bgEx.color = lightColor
                else
                    ele.bg.color = greyColor
                    ele.bgEx.color = greyColor
                end

                if idx == #level_datas then
                    ele.line.gameObject:SetActive(false)
                else
                    ele.line.gameObject:SetActive(true)
                end
            else
                item:SetActive(false)
            end
        end    

        --开启倒计时
        self:StopOpenTimer()
        if #self.need_count_down_levels > 0 then
            self.open_timer = self.timerTable:Append(function()
                for _,item in pairs(self.need_count_down_levels) do
                    local lessTime = item.releaseAt - self.curTime
                    if lessTime < 0 then

                        self.whiteLoverModel:fantasyAdvInfo(self.activity_id)
                        self:StopOpenTimer()
                        return 
                    else
                        item.ele.openTime.text = get_less_time(lessTime)
                    end
                end
            end,1,-1)
        end
    end
end

--刷新队伍
function M:RefreshTeams()
    local uiElemsBinder = self.uiElemsBinder
    local team_datas = self.whiteLoverModel:GetTeamData() 

    if team_datas then
        local pos_list = {}

        if #team_datas == 1 then
            pos_list = {
                uiElemsBinder.role_pos3[3],
            }
        end

        if #team_datas == 2 then
            pos_list = {
                uiElemsBinder.role_pos3[2],
                uiElemsBinder.role_pos3[3],
            }
        end

        if #team_datas == 3 then
            pos_list = { 
                uiElemsBinder.role_pos3[1],
                uiElemsBinder.role_pos3[2],
                uiElemsBinder.role_pos3[3],
            }
        end

        if #team_datas == 4 then
            pos_list = { 
                uiElemsBinder.role_pos4[1],
                uiElemsBinder.role_pos4[2],
                uiElemsBinder.role_pos4[3],
                uiElemsBinder.role_pos4[4],
            }
        end

        if #team_datas == 5 then
            pos_list = { 
                uiElemsBinder.role_pos5[1],
                uiElemsBinder.role_pos5[2],
                uiElemsBinder.role_pos5[3],
                uiElemsBinder.role_pos5[4],
                uiElemsBinder.role_pos5[5],
            }
        end
        --暂停
        for k,role_id in pairs(team_datas or {}) do
            local parent_go = pos_list[k]
            local go = self:GetOrCreateTeam(role_id,parent_go.transform)
            go.transform.parent = parent_go.transform
            go.transform.localPosition = Vector3.New(0,100,0)
            go.transform.localRotation = Vector3.zero
            go.transform.localScale = Vector3.New(-0.3,0.3,0.3)
        end
    end

    --播放队伍动画
    local cur_lv_data = self.whiteLoverModel:GetCurLevelData()
    local new_state = cur_lv_data.status
    if self.old_level_state == nil then
        if cur_lv_data then
            if cur_lv_data.status == EnumDefine.TaskStatus.Finish then
                --待领取
                --呼吸，有宝箱
                self:TeamRuning(false)
                self.map_roll_type = RollMapType.Stop
                self:ShowMissGoods(MissType.Chest,true)
            elseif cur_lv_data.status == EnumDefine.TaskStatus.Doing or cur_lv_data.status == EnumDefine.TaskStatus.Todo then
                --进行中
                self:TeamRuning(false)
                if cur_lv_data.type == LevelType.Story then
                    --呼吸，书
                    self.map_roll_type = RollMapType.Stop
                    self:ShowMissGoods(MissType.Book,true)
                else
                    --呼吸，剑 
                    self.map_roll_type = RollMapType.Stop
                    self:ShowMissGoods(MissType.Sword,true)
                end
            else
                --Lock锁定
                --跑步
                self:TeamRuning(true)
                self.map_roll_type = RollMapType.Replay
            end
        end
    elseif self.old_level_state ~= cur_lv_data.status then
        if self.old_level_state == EnumDefine.TaskStatus.Received then
            if new_state == EnumDefine.TaskStatus.Todo then
                   --宝箱消失。--跑---停
                   self.map_roll_type = RollMapType.RunThenStop 
                   if cur_lv_data.type == LevelType.Story then
                       --呼吸，书
                       self:TeamRuning(true)
                       self:ShowMissGoods(MissType.Book,false)
                   else
                       --呼吸，剑 
                       self:TeamRuning(true)
                       self:ShowMissGoods(MissType.Sword,false)
                   end   
            end
        end
        --跑---停
        if self.old_level_state == EnumDefine.TaskStatus.Finish then
            if new_state == EnumDefine.TaskStatus.Todo then
                --宝箱消失。--跑---停
                self.map_roll_type = RollMapType.RunThenStop 
                if cur_lv_data.type == LevelType.Story then
                    --呼吸，书
                    self:TeamRuning(true)
                    self:ShowMissGoods(MissType.Book,false)
                else
                    --呼吸，剑 
                    self:TeamRuning(true)
                    self:ShowMissGoods(MissType.Sword,false)
                end            
            end
            if new_state == EnumDefine.TaskStatus.Lock or new_state == EnumDefine.TaskStatus.Received then
                --宝箱箱消失，一直跑
                self.map_roll_type = RollMapType.Replay
                self:TeamRuning(true)
                self:ShowMissGoods(nil,false)
            end
        end

        if self.old_level_state == EnumDefine.TaskStatus.Todo then
            if new_state == EnumDefine.TaskStatus.Finish then
                --出现宝箱
                self.map_roll_type = RollMapType.Stop
                self:ShowMissGoods(MissType.Chest,true)
                self:TeamRuning(false)
            end
        end

        if self.old_level_state == EnumDefine.TaskStatus.Lock then

            if new_state == EnumDefine.TaskStatus.Todo then
                --出现宝箱
                self.map_roll_type = RollMapType.Stop
                if cur_lv_data.type == LevelType.Story then
                    self:ShowMissGoods(MissType.Book,true)
                else
                    self:ShowMissGoods(MissType.Sword,true)
                end
                self:TeamRuning(false)
            end
        end
    end

    self.old_level_state = cur_lv_data.status
end

function M:GetOrCreateTeam(id,parent)
    if self.team_go_list[id] == nil then
        local spine_name = id_2_spine_name[id]
        local role_prfab = self.prefabLoader:Load(EResType.StoryRole, "npc_"..spine_name)
        local go = FunctionUtil.newObject(role_prfab, parent)
        self.team_go_list[id] = go
    end
    return self.team_go_list[id]
end

--刷新时间显示
function M:RefreshActTime()
    local uiElemsBinder = self.uiElemsBinder
    if self.activity_data then
        local time_end = get_time_desc(self.activity_data.receiveEndTime)
        local time_close = get_time_desc(self.activity_data.endTime)
        uiElemsBinder.exTimeTxt.text = time_end
    end
end

function M:RefreshBaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local main_page_data = self.whiteLoverModel:GetMainPageData()
    if main_page_data then
        -- local cur_num = math.min(main_page_data.magicCrystal,main_page_data.magicCrystalMaxLimit)
        self:OnItemUpdate()
        -- local str = CommonHelper.SplitNumberByChar(cur_num,3,",")
        -- uiElemsBinder.currencyNum.text = str
        uiElemsBinder.taskRedPoint:SetActive(main_page_data.taskRedPoint)
    end
end

function M:PlayActBGM()
    local bg_name = act_bgm_music
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_whitelover, bg_name, SoundType.back, true)
    end     
end

function M:PlayRollMap()
    self:StopMapRollTimer()
  
    self.map_roll_timer = self.timerTable:Append(function()
        local deltaTime = Time.deltaTime
        local cur_angle = self.map_ball_trans.eulerAngles
        if self.map_roll_type == RollMapType.Replay then
            local cur_angle = self.map_ball_trans.eulerAngles
            self.map_ball_trans.eulerAngles = cur_angle + cache_vec3:Set(0,0,self.angle_speed * deltaTime)
        elseif self.map_roll_type == RollMapType.RunThenStop then
            self.cur_run_angle = self.cur_run_angle + math.abs(self.angle_speed * deltaTime)
            if self.cur_run_angle >= self.total_run_angle then
                self.map_roll_type = RollMapType.Stop
                self.cur_run_angle = 0
                self:TeamRuning(false)
            else
                local cur_angle = self.map_ball_trans.eulerAngles
                self.map_ball_trans.eulerAngles = cur_angle + cache_vec3:Set(0,0,self.angle_speed * deltaTime)
            end
        end
    end,0,-1)
end

function M:TeamRuning(is_runing)
    if is_runing then
        --队伍跑
        for k,go in pairs(self.team_go_list or {}) do
            local ele = CommonHelper.GetUIElemBinder(go)
            if k ~= 7 then
                ele.skeleton.Skeleton:SetSkin("Normal")
            end
            ele.skeleton.AnimationState:SetAnimation(0, "Run", true)
        end
    else
        --队伍待机
        for k,go in pairs(self.team_go_list or {}) do
            local ele = CommonHelper.GetUIElemBinder(go)
            if k ~= 7 then
                ele.skeleton.Skeleton:SetSkin("Normal")
            end
            ele.skeleton.AnimationState:SetAnimation(0, "animation", true)
        end
    end
end

function M:ShowMissGoods(miss_type,at_once)
    local uiElemsBinder = self.uiElemsBinder
    if miss_type == nil then
        --把这个物品移回free
        uiElemsBinder.box.transform.parent = uiElemsBinder.freeNode.transform
        return 
    end
    local aim_trans = nil
    local total_run_angle = 45
    local team_data = self.whiteLoverModel:GetTeamData() 
    if team_data and #team_data > 0 then
        if #team_data == 1 then
            aim_trans = uiElemsBinder.miss_node[1].transform
            total_run_angle = 36
       end
       if #team_data == 2 then
          aim_trans = uiElemsBinder.miss_node[1].transform
          total_run_angle = 36
       elseif #team_data == 3 then
          total_run_angle = 36
          aim_trans = uiElemsBinder.miss_node[2].transform
       elseif #team_data == 4 then
          total_run_angle = 30
          aim_trans = uiElemsBinder.miss_node[3].transform
       elseif #team_data == 5 then
          total_run_angle = 30
          aim_trans = uiElemsBinder.miss_node[3].transform
       end

       self.total_run_angle = total_run_angle
       uiElemsBinder.box.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityWhiteLoverLevel",miss_type)
       uiElemsBinder.box:SetNativeSize()
       if at_once then

           uiElemsBinder.box.transform.parent = aim_trans
           uiElemsBinder.box.transform.localPosition = Vector3.zero
           uiElemsBinder.box.transform.localRotation = Vector3.zero
           uiElemsBinder.box.transform.parent = uiElemsBinder.mapBoll.transform
           if miss_type == MissType.Sword and (#team_data == 5 or #team_data == 4) then
             local origin_pos = uiElemsBinder.boxRtf.anchoredPosition
             origin_pos.x = origin_pos.x - 70
             origin_pos.y = origin_pos.y + 20
             uiElemsBinder.boxRtf.anchoredPosition = origin_pos
           end
       else
           uiElemsBinder.box.transform.parent = uiElemsBinder.takeNode.transform
           uiElemsBinder.box.transform.localPosition = Vector3.zero
           uiElemsBinder.box.transform.localRotation = Vector3.zero
           uiElemsBinder.box.transform.parent = uiElemsBinder.mapBoll.transform
       end
    end
end

function M:OnMakeRole(arg)
    if arg == 1 then
        self:TeamRuning(true)
        self.map_roll_type = RollMapType.RunThenStop 
        self:ShowMissGoods(MissType.Sword)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.endTxt.text = i18NStr.ACT_WV_TIME_END
end

return M
