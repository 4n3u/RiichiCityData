--[[
    Copyright(c) HappyWoods
    Creator     :
    Date        :
    Comment:
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)
local TaskStatus = EnumDefine.TaskStatus
local TabType = {
    Task = 1,
    Aim = 2,
    Exchange = 3
}
local BubbleType = {
    Enter = 1,
    Exchange = 2,
    Click = 3,
    Today = 4,
    Aim = 5,
}
local TaskType = {
    Today = 0,  --今日委托
    Aim = 1     --重要目标
}
local cache_vec3 = Vector3.New(0, 0, 0)
--10021 小仓奏  10005 五十嵐紗子 10004 九鬼蓮心
local role_msg = {
    --[10021] = {
    --    enter = "act_speed_say_00",
    --    exchange = "act_speed_say_01",
    --    click = {
    --        "act_speed_say_02",
    --        "act_speed_say_03",
    --        "act_speed_say_04",
    --        "act_speed_say_05"
    --    }
    --},
    --[10004] = {
    --    enter = "act_speed_say_10",
    --    exchange = "act_speed_say_11",
    --    click = {
    --        "act_speed_say_12",
    --        "act_speed_say_13",
    --        "act_speed_say_14",
    --        "act_speed_say_15"
    --    }
    --},
    --[10005] = {
    --    enter = "act_speed_say_20",
    --    exchange = "act_speed_say_21",
    --    click = {
    --        "act_speed_say_22",
    --        "act_speed_say_23",
    --        "act_speed_say_24",
    --        "act_speed_say_25"
    --    }
    --},
    [10036] = {
        enter = {
            text = "sound_content_10036_8001",
            sound = "8001",
        },
        exchange = {
            text = "sound_content_10036_8002",
            sound = "8002",
        },
        today = {
            text = "sound_content_10036_8001",
            sound = "8001",
        },
        aim = {
            text = "sound_content_10036_8001",
            sound = "8001",
        },
        click = {
            {
                text = "sound_content_10036_8005",
                sound = "8005",
            },
            {
                text = "sound_content_10036_8006",
                sound = "8006",
            },
            {
                text = "sound_content_10036_8007",
                sound = "8007",
            },
        }
    },
}

local currency_icon = {
    [10075] = "righttop_coins_01_icon_01",
    [10076] = "righttop_coins_02_icon_02",
}

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(6/255, 22/255, 48/255, 1),
}

local get_time_desc = function(timestamp)
    return os.date("%Y/%m/%d  %H:%M", timestamp)
end

local get_time_desc2 = function(timestamp)
    return os.date("%m/%d  %H:%M", timestamp)
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.taskBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.taskNode)
    self.aimBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.aimNode)
    self.shopBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.shopNode)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type FuriousSprintModel
    self.furiousSprintModel = GameModules.ModelMgr:GetModel(EModelType.FuriousSprintModel)
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.task_list_view = SimpleListView.new(self.taskBinder.content, self.taskBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.aim_list_viw = SimpleListView.new(self.aimBinder.content, self.aimBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.shop_list_view = SimpleListView.new(self.shopBinder.content, self.shopBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.select_tab_idx = nil
    self.cur_show_role = 10036 --冷泉绘芽子
    self.activity_data = nil
    self.activity_id = nil
    self.count_down_timer = nil
    self.is_activity_end = false
    self.refresh_ex_show = false
    self.curTime = 0
    self.select_task_type = nil
    self.is_enter = true
    self.bubble_timer = nil
end

function M:OnShow(activity_data)

    if activity_data == nil then
        return
    end

    local uiElemsBinder = self.uiElemsBinder
    self.curTime = activity_data.currentTime
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId

    uiElemsBinder.actTime1.text = DateUtil.TransLocalTimeByStr(i18NStr.act_speed_time_rerun)
    uiElemsBinder.refershText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_speed_rerun_rule_13)

    if activity_data.currentTime >= activity_data.endTime then
        self.refresh_ex_show = true
    end

    CommonHelper.GameFlowLog("activity_speed_display")
    self:RefreshRolePoster()
    --self:ShowBubble(BubbleType.Enter)
    self.activityModel:activityList()
    --self:OnTabChange(1)
    self.furiousSprintModel:furiousSprintInfo(self.activity_id)

    self:PlayActBgMusic()
end

function M:PlayActBgMusic()
    local bg_name = "bgm_hall_summerDay"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClikTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopLock, self.OnClickShopLock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rolePosterEv, self.OnClickRolePoster)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickClose)

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.furiousSprintInfo, self.OnFuriousSprintInfo)
    Event.AddSelfListener(self, NetEvt.furiousSprintReceiveAward, self.OnFuriousSprintReceiveAward)
    Event.AddSelfListener(self, NetEvt.furiousSprintShopBuy, self.OnFuriousSprintShopBuy)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self:StopCountDownTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.furiousSprintModel:CleanMainPageData()
    self:StopBubbleTimer()

    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()

    SoundManager.StopAudioByType(SoundType.Voice)
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()

end

function M:StopBubbleTimer()
    if self.bubble_timer then
        self.bubble_timer:Stop()
        self.bubble_timer = nil
    end
end

function M:ShowBubble(tp)
    self:StopBubbleTimer()
    local bubbleCfg = nil
    local cfg = role_msg[self.cur_show_role]
    if tp == BubbleType.Enter then
        bubbleCfg = cfg.enter
    elseif tp == BubbleType.Exchange then
        bubbleCfg = cfg.exchange
    elseif tp == BubbleType.Today then
        bubbleCfg = cfg.today
    elseif tp == BubbleType.Aim then
        bubbleCfg = cfg.aim
    elseif tp == BubbleType.Click then
        local cur_msg = cfg.click
        local idx = math.random(1,#cur_msg)
        bubbleCfg = cur_msg[idx]
    end

    if bubbleCfg == nil then
        return
    end

    local len = 5

    if bubbleCfg.sound then
        SoundManager.StopAudioByType(SoundType.Voice)
        len = SoundManager.PlayWithRole(self.cur_show_role, 0, 0, bubbleCfg.sound, SoundType.Voice)
        len = len + 0.5
    end

    if bubbleCfg.text then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.bubble:SetActive(true)
        uiElemsBinder.bubbleTxt.text = i18NStr[bubbleCfg.text]
        self.bubble_timer = self.timerTable:Append(function()
            uiElemsBinder.bubble:SetActive(false)
        end,len,1)
    end
end

function M:OnTabChange(idx,pre_idx)
    if idx == self.select_tab_idx then
        return
    end
    self.select_tab_idx = idx
    local uiElemsBinder = self.uiElemsBinder
    if idx == TabType.Task then
        uiElemsBinder.taskNode:SetActive(true)
        uiElemsBinder.aimNode:SetActive(false)
        uiElemsBinder.shopNode:SetActive(false)
        if self.select_task_type ~= TaskType.Aim then
            self:ShowBubble(BubbleType.Today)
        end
        self.select_task_type = TaskType.Today
        local daily_data = self.furiousSprintModel:GetMainPageData(1)
        if daily_data == nil then
            self.furiousSprintModel:furiousSprintInfo(self.activity_id)
        end
        CommonHelper.GameFlowLog("activity_speed_daily_display")
    elseif idx == TabType.Aim then
        uiElemsBinder.taskNode:SetActive(false)
        uiElemsBinder.aimNode:SetActive(true)
        uiElemsBinder.shopNode:SetActive(false)
        if self.select_task_type ~= TaskType.Today then
            self:ShowBubble(BubbleType.Aim)
        end
        self.select_task_type = TaskType.Aim
        local aim_data = self.furiousSprintModel:GetMainPageData(2)
        if aim_data == nil then
            self.furiousSprintModel:furiousSprintCumulativeTask(self.activity_id)
        end
        CommonHelper.GameFlowLog("activity_speed_constant_display")
    elseif idx == TabType.Exchange then
        uiElemsBinder.taskNode:SetActive(false)
        uiElemsBinder.aimNode:SetActive(false)
        uiElemsBinder.shopNode:SetActive(true)
        self.select_task_type = nil
        self:ShowBubble(BubbleType.Exchange)
        local shop_data = self.furiousSprintModel:GetMainPageData(3)
        if shop_data == nil then
            self.furiousSprintModel:furiousSprintShopInfo(self.activity_id)
        end
        CommonHelper.GameFlowLog("activity_speed_redeem_display")
    end
end

function M:OnClikTip()
    UIHelper.ShowView(UIViewDef.ActivityFuriousSprintRule)
end

function M:OnClickShopLock()
    CommonHelper.ShowTips(i18NStr.ACT_SAKURA_TIPS_EXCHANGE)
end

function M:OnClickRolePoster()
    if self.cur_show_role == 10021 then
        --极速狂飙_小仓奏_点击
        CommonHelper.GameFlowLog("activity_speed_Kanade_click")
    elseif self.cur_show_role == 10004 then
        --极速狂飙_九鬼_点击
        CommonHelper.GameFlowLog("activity_speed_Renshin_click")
    elseif self.cur_show_role == 10005 then
        --极速狂飙_五十岚_点击
        CommonHelper.GameFlowLog("activity_speed_Saeko_click")
    elseif self.cur_show_role == 10036 then
        --极速狂飙_绘芽子_点击
        CommonHelper.GameFlowLog("activity_speed_Reizei_click")
    end
    self:ShowBubble(BubbleType.Click)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.jumpBtn, self.OnClickTaskJump, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.recBtn, self.OnClickTaskRec, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.awardItem, self.OnClickGoodsItem, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)

    local elemsBinder = item_info.elemsBinder
    local task_status = data.status
    local task_name
    if nil == i18NStr["ACTIVITY_ACTION_"..data.action] then
        task_name = "错误：找不到ACTIVITY_ACTION_"..data.action
    else
        task_name = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],data.awardTimes)
    end
    local color_format = task_status == TaskStatus.Finish and "<color=#873000>%s</color>" or "%s"
    local sprite_src = task_status == TaskStatus.Finish and "right_missionlist_mission_claim_progress_bg" or "right_missionlist_mission_cliamed_progress_bg"
    elemsBinder.taskName.text = string.format(color_format,task_name)
    elemsBinder.finish:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.recBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and data.action ~= 2013)
    elemsBinder.redPoint:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.progressTxt.text = string.format("%s/%s",data.times,data.awardTimes)
    elemsBinder.progressBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FuriousSprint",sprite_src)
    local awards = data.award
    --奖励
    if elemsBinder.awardItem then
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.awardItem)
        local award = awards[1]
        local itemId = award.itemId
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            local iconBgPath = task_status == TaskStatus.Finish and "right_missionlist_mission_claim_frame" or "right_missionlist_mission_cliamed_frame"
            ele.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FuriousSprint",iconBgPath)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.lockRoot.gameObject:SetActive(false)
            ele.numTxt.text = award.count
            ele.icon:SetNativeSize()
            ele.avatarFrame:SetActive(false)
            ele.icon.gameObject:SetActive(true)
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.AvatarFrame then
                --头像框
                ele.avatarFrame:SetActive(true)
                ele.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
            else
                ele.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
            end
        end
    end
end

function M:OnClickTaskJump(go,item_info)

    local is_end = self.refresh_ex_show
    if is_end then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end

    local data = item_info.data
    if data == nil then
        return
    end

    local action = data.action
    if self.select_task_type == TaskType.Today then
        CommonHelper.GameFlowLog("activity_speed_daily_go_click",action)
    else
        CommonHelper.GameFlowLog("activity_speed_constant_go_click",action)
    end
    local cfg_item = Configuration.activity_task_jump_config[item_info.data.action]
    if cfg_item ~= nil and cfg_item.jump ~= "" then
        local player_count
        if cfg_item.jump == "Matching" then
            if cfg_item.jump_param ~= "" then
                player_count = tonumber(cfg_item.jump_param)
            else
                local last_join_stage = GameModules.ModelMgr:GetModel(EModelType.NormalGame):GetLastJoinStageInfo()
                if last_join_stage == nil then
                    player_count = 4
                else
                    player_count = last_join_stage.player_count
                end
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], false, player_count)
            UIHelper.HideView(UIViewDef.AnnualSummerMain)
            self:Close()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        end
    elseif action == 2014 then
        self:OnTabChange(1)
        self.tabs:SetSelect(1)
    elseif action == 2051 then
        self:OnTabChange(3)
        self.tabs:SetSelect(3)
    end

end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end

    local aim_data = self.furiousSprintModel:GetMainPageData(self.select_task_type + 1)

    local task_list = {}
    if self.select_task_type == TaskType.Today then
        task_list = aim_data.dailyProgress
    else
        task_list = aim_data.cumulativeProgress
    end

    local finishIds = {}
    for i, v in ipairs(task_list) do
        if v.status == TaskStatus.Finish then
            table.insert(finishIds, v.id)
        end
    end

    self.furiousSprintModel:furiousSprintReceiveAward(self.activity_id,finishIds,self.select_task_type)

    if self.select_task_type == TaskType.Today then
        CommonHelper.GameFlowLog("activity_speed_daily_get_click",data.action)
    else
        CommonHelper.GameFlowLog("activity_speed_constant_get_click",data.action)
    end
end


function M:OnInitShopItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.shopIcon.gameObject,self.OnClickShopGoodsItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local payment = data.payment
    local product = data.product
    local itemId = product.itemId
    elemsBinder.price.text = payment.count
    elemsBinder.mask:SetActive(data.leftNum == 0)
    local itemName = i18NStr["item_name_"..itemId] or i18NStr["title_name_"..itemId]
    elemsBinder.name.text = itemName
    elemsBinder.lock:SetActive(data.effectiveTime > self.curTime and data.effectiveTime > 0)
    --local str1 = string.format("%s %s",get_time_desc2(data.effectiveTime),i18NStr.act_speed_time_exchange_open)
    elemsBinder.lockTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.act_speed_time_rerun_exchange_open)
    local pay_id = data.payment.itemId
    elemsBinder.currencyIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FuriousSprint",currency_icon[pay_id])
    elemsBinder.currencyIcon:SetNativeSize()
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    if data.leftNum == 0 then
        elemsBinder.limit.text = i18NStr.SOLD_OUT
    else
        local less = data.leftNum < 0 and "∞" or data.leftNum
        elemsBinder.limit.text = string.format("%s%s",i18NStr.THE_REMAINDER,less)
    end
    local item_cfg = Configuration.item_config[itemId]
    local title_cfg = Configuration.title_config[itemId]
    local ele = CommonHelper.GetUIElemBinder(elemsBinder.goodsItem)
    if ele then
        if item_cfg then
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                ele.avatar:SetActive(true)
                ele.icon.gameObject:SetActive(false)
                ele.frame.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,ele.avatar.transform)
            else
                ele.avatar:SetActive(false)
                ele.icon.gameObject:SetActive(true)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                ele.icon:SetNativeSize()
                local item_type = item_cfg.type
                if item_type == EnumDefine.ItemType.Tablecloth then
                    ele.frame.gameObject:SetActive(true)
                    ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
                    ele.frame.gameObject:SetActive(true)
                    ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                    ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                    ele.frame.gameObject:SetActive(true)
                else
                    ele.frame.gameObject:SetActive(false)
                    ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
                end
            end
        elseif title_cfg then
            ele.avatar:SetActive(false)
            ele.icon.gameObject:SetActive(true)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(title_cfg.id)
            ele.icon:SetNativeSize()
        end
    end
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    local data = item_info.data
    if data then
        if data.leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        elseif data.effectiveTime > self.curTime then
            CommonHelper.ShowTips(i18NStr.ACT_SAKURA_TIPS_EXCHANGE)
            return
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num)
                self.furiousSprintModel:furiousSprintShopBuy(self.activity_id,data.id,num)
                local item_id = data.product.itemId
                CommonHelper.GameFlowLog("activity_speed_buy_click",item_id)
            end)
        end
    end
    local id = data.product.itemId
    CommonHelper.GameFlowLog("activity_speed_redeem_item_click",id)
end

function M:OnClickGoodsItem(go,item_info)
    local data = item_info.data
    if data then
        local id = data.award[1].itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnClickShopGoodsItem(go,item_info)
    local data = item_info.data
    if data then
        local id = data.product.itemId
        local type = data.product.category
        local num = 1
        if type ~= 0 then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, id, go.transform.position)
        else
            UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
        end
    end
end

function M:OnActivityList()
    local data = self.activityModel:GetAimActivity(self.activity_id)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnFuriousSprintInfo(data, index)
    local aim_data = self.furiousSprintModel:GetMainPageData(index)
    if aim_data then
        if index == 1 then
            local task_list = self:SortTask(aim_data.dailyProgress)
            self.task_list_view:UpdateListData(task_list)
        elseif index == 2 then
            local aim_list = self:SortTask(aim_data.cumulativeProgress)
            self.aim_list_viw:UpdateListData(aim_list)
        elseif index == 3 then
            local shop_list = self:SortShopData(aim_data.products)
            self.shop_list_view:UpdateListData(shop_list)
        end
    end
    self:RefreshCurrency()

    if self.is_enter then
        self.is_enter = false
        local data = self.furiousSprintModel:GetRedPointData()
        if data == nil then
            self:OnTabChange(1)
            self.tabs:SetSelect(1)
            return
        end
        if data.taskRed then
            self:OnTabChange(1)
            self.tabs:SetSelect(1)
        elseif data.aimRed and self.select_tab_idx ~= 2 then
            self:OnTabChange(2)
            self.tabs:SetSelect(2)
        elseif data.shopRed and self.furiousSprintModel:GetIsLoginRedPoint() then
            self:OnTabChange(3)
            self.tabs:SetSelect(3)
        elseif self.select_tab_idx ~= 1 then
            self:OnTabChange(1)
            self.tabs:SetSelect(1)
        end
    end

    local is_show_red = self.furiousSprintModel:GetIsLoginRedPoint()
    if is_show_red and self.select_tab_idx == 3 then
        --刷新活动list
        self.activityModel:activityList()
        self.furiousSprintModel:SetIsLoginRedPoint(false)
    end
    self:RefreshRedPoint()
end

function M:OnFuriousSprintReceiveAward(data, req_data)
    local taskIds = {}

    for _, id in ipairs(req_data.ids) do
        taskIds[id] = true
    end

    local task_type = req_data.category
    local task_data
    if task_type == TaskType.Aim then
        local main_data = self.furiousSprintModel:GetMainPageData(2)
        task_data = main_data.cumulativeProgress
    else
        local main_data = self.furiousSprintModel:GetMainPageData(1)
        task_data = main_data.dailyProgress
    end
    if task_data then
        local tasks = {}
        for k,v in pairs(task_data or {}) do
            if v and taskIds[v.id] then
                table.insert(tasks, v)
            end
        end
        if #tasks > 0 then
            local awardDict = {}
            for _, task in ipairs(tasks) do
                for __, award_data in ipairs(task.award) do
                    local itemId = award_data.itemId
                    if not awardDict[itemId] then
                        awardDict[itemId] = {itemID = itemId, num = award_data.count, category = award_data.category}
                    else
                        local num = awardDict[itemId].num
                        awardDict[itemId].num = num + award_data.count
                    end
                end
            end
            local awards = {}
            for k,v in pairs(awardDict) do
                table.insert(awards, v)
            end
            CommonHelper.ShowReward(awards)
            --重新请求数据
            if task_type == TaskType.Today then
                self.furiousSprintModel:furiousSprintInfo(self.activity_id)
            elseif task_type == TaskType.Aim then
                self.furiousSprintModel:furiousSprintInfo(self.activity_id)
                self.furiousSprintModel:furiousSprintCumulativeTask(self.activity_id)
            end
            self.activityModel:activityList()
        end
    end
end

function M:OnFuriousSprintShopBuy(data, req_data)
    if UIHelper.IsViewShow(UIViewDef.ActivityShopBuy) then
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
    local item_id = nil
    local category = nil
    local count = 1
    local main_page_data = self.furiousSprintModel:GetMainPageData(3)
    if main_page_data and main_page_data.products then
        for k,v in pairs(main_page_data.products or {}) do
            if v and v.id == req_data.id then
                item_id = v.product.itemId
                category = v.product.category
                count = v.product.count
                break
            end
        end
        if item_id then
            --称号不需要奖励弹窗
            if category == 0 then
                local awards = {}
                awards[1] = {itemID = item_id, num = count * req_data.num, category = 0}
                CommonHelper.ShowReward(awards)
            end
            self.furiousSprintModel:furiousSprintInfo(self.activity_id)
            self.furiousSprintModel:furiousSprintCumulativeTask(self.activity_id)
            self.furiousSprintModel:furiousSprintShopInfo(self.activity_id)
            self.activityModel:activityList()
        end
    end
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

function M:StopCountDownTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:ShowActEndNotice()
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    UIHelper.HideView(UIViewDef.Activity)
end

function M:SortTask(task_list_data)
    if nil == task_list_data then
        return
    end
    table.sort(task_list_data,function(a,b)
        local progress_a = a
        local progress_b = b
        if progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Finish then

            return a.netidx < b.netidx
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Todo then
            return true
        elseif progress_a.status == TaskStatus.Finish and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status == TaskStatus.Todo and  progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Todo then
            return a.netidx < b.netidx
        elseif progress_a.status ==  TaskStatus.Todo and progress_b.status == TaskStatus.Received then
            return true
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Finish then
            return false
        elseif progress_a.status ==  TaskStatus.Received and  progress_b.status == TaskStatus.Todo then
            return false
        elseif progress_a.status ==  TaskStatus.Received and progress_b.status == TaskStatus.Received then
            return a.netidx < b.netidx
        end
    end)
    return task_list_data
end

function M:SortShopData(shop_list)

    --这样更简单了
    local normal = {}
    local locks = {}
    local outs = {}
    for k,v in pairs(shop_list or {}) do
        if v.effectiveTime > self.curTime then
            table.insert(locks,v)
        elseif v.leftNum <= 0 then
            table.insert(outs,v)
        else
            table.insert(normal,v)
        end
    end

    for k,v in pairs(locks) do
        table.insert(normal,v)
    end

    for k,v in pairs(outs) do
        table.insert(normal,v)
    end
    return normal
end

function M:RefreshRedPoint()
    local data = self.furiousSprintModel:GetRedPointData()
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRedPoint:SetActive(data.taskRed)
    uiElemsBinder.aimRedPoint:SetActive(data.aimRed)
    if self.furiousSprintModel:GetIsLoginRedPoint() then
        uiElemsBinder.shopRedPoint:SetActive(data.shopRed)
    else
        uiElemsBinder.shopRedPoint:SetActive(false)
    end
end

function M:RefreshCurrency()

    local data = self.furiousSprintModel:GetCurrencyData()
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.goodsNum1.text = data.flagNum
    uiElemsBinder.goodsNum2.text = data.tireNum
end

function M:RefreshRolePoster()
    --10021 小仓奏  10005 五十嵐紗子 10004 九鬼蓮心
    --local show_role_id,roleImgPath
    --local curTime = os.time()
    --if curTime <= 1695153599 then
    --    show_role_id = 10021
    --    roleImgPath = "center_role_01"
    --elseif curTime <= 1695844799 then
    --    show_role_id = 10004
    --    roleImgPath = "center_role_02"
    --else
    --    show_role_id = 10005
    --    roleImgPath = "center_role_03"
    --end
    --self.cur_show_role = show_role_id
    --local uiElemsBinder = self.uiElemsBinder
    --uiElemsBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("FuriousSprint",roleImgPath)
    --uiElemsBinder.rolePoster:SetNativeSize()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.desc.text = i18NStr.act_speed_rerun_rule_09

    local names = {i18NStr.ACT_SAKURA_DAILY, i18NStr.act_speed_rule_40, i18NStr.ACT_SAKURA_EXCHANGE}
    self.tabs:UpdateName(names)
    local task_ele = CommonHelper.GetUIElemBinder(self.taskBinder.taskItem)
    local aim_ele = CommonHelper.GetUIElemBinder(self.aimBinder.taskItem)
    local shop_ele = CommonHelper.GetUIElemBinder(self.shopBinder.shopItem)

    task_ele.jumpTxt.text = i18NStr.ACT_SAKURA_GO
    task_ele.recTxt.text = i18NStr.ACT_SAKURA_CLAIM

    aim_ele.jumpTxt.text = i18NStr.ACT_SAKURA_GO
    aim_ele.recTxt.text = i18NStr.ACT_SAKURA_CLAIM

    LocalizationUtil.UpdateUILanguage(task_ele)
    LocalizationUtil.UpdateUILanguage(aim_ele)
    LocalizationUtil.UpdateUILanguage(shop_ele)
end

return M
