--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/4/06 14:31:59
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
    Click = 3
}
local TaskType = {
    Today = 1,  --今日委托
    Aim = 2     --重要目标
}
local cache_vec3 = Vector3.New(0, 0, 0)
local role_msg = {
    [10006] = {
        enter = "ACT_SAKURA_SAY_01",
        exchange = "ACT_SAKURA_SAY_02",
        click = {
            "ACT_SAKURA_SAY_03",
            "ACT_SAKURA_SAY_04",
            "ACT_SAKURA_SAY_05",
            "ACT_SAKURA_SAY_06"
        }
    },
    [10011] = {
        enter = "ACT_SAKURA_SAY_11",
        exchange = "ACT_SAKURA_SAY_12",
        click = {
            "ACT_SAKURA_SAY_13",
            "ACT_SAKURA_SAY_14",
            "ACT_SAKURA_SAY_15",
            "ACT_SAKURA_SAY_16"
        }
    }
}

local currency_icon = {
    [10031] = "activity_sakuramatsuri_icon_sakura_prize",
    [10032] = "activity_sakuramatsuri_icon_sakuramochi_prize",
}

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(206/255, 93/255, 112/255, 1),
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
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.cherryActModel = GameModules.ModelMgr:GetModel(EModelType.CherryActModel)
    self.tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.task_list_view = SimpleListView.new(self.taskBinder.content, self.taskBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.aim_list_viw = SimpleListView.new(self.aimBinder.content, self.aimBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.shop_list_view = SimpleListView.new(self.shopBinder.content, self.shopBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.select_tab_idx = 1
    self.cur_show_role = 10006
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
    
    if activity_data then
        uiElemsBinder.actTime1.text = string.format("%s: %s",i18NStr.ACTIVITY_END_TIME,get_time_desc(activity_data.endTime))
        uiElemsBinder.actTime2.text = string.format("%s: %s",i18NStr.ACTIVITY_EX_TIME,get_time_desc(activity_data.receiveEndTime))
    end

    if activity_data.currentTime >= activity_data.endTime then
        self.refresh_ex_show = true
    end

    CommonHelper.GameFlowLog("activity_sakura2023_display")
    self:RefreshRolePoster()
    self:ShowBubble(BubbleType.Enter)
    self.activityModel:activityList()
    self:OnTabChange(1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClikTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopLock, self.OnClickShopLock)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rolePosterEv, self.OnClickRolePoster)
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.cherryUserInfo, self.OnCherryUserInfo)
    Event.AddSelfListener(self, NetEvt.cherryReceiveAward, self.OnCherryReceiveAward)
    Event.AddSelfListener(self, NetEvt.cherryMarketBuy, self.OnCherryMarketBuy)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:StopCountDownTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self.cherryActModel:CleanMainPageData()
    self:StopBubbleTimer()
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
    local msg = ""
    local cfg = role_msg[self.cur_show_role]
    if tp == BubbleType.Enter then
        msg = cfg.enter
    elseif tp == BubbleType.Exchange then
        msg = cfg.exchange
    elseif tp == BubbleType.Click then
        local cur_msg = cfg.click
        local idx = math.random(1,#cur_msg)
        msg = cur_msg[idx]
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.bubble:SetActive(true)
    uiElemsBinder.bubbleTxt.text = i18NStr[msg]
    self.bubble_timer = self.timerTable:Append(function()
        uiElemsBinder.bubble:SetActive(false)
    end,4,1)
end

function M:OnTabChange(idx,pre_idx)
    if idx ==  pre_idx then
        return 
    end
    self.select_tab_idx = idx
    local uiElemsBinder = self.uiElemsBinder
    if idx == TabType.Task then
        uiElemsBinder.taskNode:SetActive(true)
        uiElemsBinder.aimNode:SetActive(false)
        uiElemsBinder.shopNode:SetActive(false)
        self.select_task_type = TaskType.Today

        local aim_data = self.cherryActModel:GetMainPageData(0)
        if aim_data == nil then
            self.cherryActModel:cherryUserInfo(self.activity_id,0)
        end
        CommonHelper.GameFlowLog("activity_sakura2023_daily_display")
    elseif idx == TabType.Aim then
        uiElemsBinder.taskNode:SetActive(false)
        uiElemsBinder.aimNode:SetActive(true)
        uiElemsBinder.shopNode:SetActive(false)
        self.select_task_type = TaskType.Aim
        local aim_data = self.cherryActModel:GetMainPageData(0)
        if aim_data == nil then
            self.cherryActModel:cherryUserInfo(self.activity_id,0)
        end
        CommonHelper.GameFlowLog("activity_sakura2023_constant_display")
    elseif idx == TabType.Exchange then
        uiElemsBinder.taskNode:SetActive(false)
        uiElemsBinder.aimNode:SetActive(false)
        uiElemsBinder.shopNode:SetActive(true)
        self:ShowBubble(BubbleType.Exchange)
        local aim_data = self.cherryActModel:GetMainPageData(1)
        if aim_data == nil then
            self.cherryActModel:cherryUserInfo(self.activity_id,1)
        end
        CommonHelper.GameFlowLog("activity_sakura2023_redeem_display")
    end
end

function M:OnClikTip()

    UIHelper.ShowView(UIViewDef.ActivityCherryTip)
end

function M:OnClickShopLock()
    CommonHelper.ShowTips(i18NStr.ACT_SAKURA_TIPS_EXCHANGE)
end

function M:OnClickRolePoster()
    if self.cur_show_role == 10011 then
        CommonHelper.GameFlowLog("activity_sakura2023_Menia_click")
    else
        CommonHelper.GameFlowLog("activity_sakura2023_Amami_click")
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

    local task_name = string.format(i18NStr["ACTIVITY_ACTION_"..data.action],data.awardTimes)
    local color_format = task_status == TaskStatus.Finish and "<color=#dd9f47>%s</color>" or "%s"
    local sprite_src = task_status == TaskStatus.Finish and "activity_sakuramatsuri_frame_2" or "activity_sakuramatsuri_frame_1"
    elemsBinder.taskName.text = string.format(color_format,task_name)
    elemsBinder.finish:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.received:SetActive(task_status == TaskStatus.Received)
    elemsBinder.recBtn:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.jumpBtn:SetActive(task_status == TaskStatus.Todo and data.action ~= 2026)
    elemsBinder.redPoint:SetActive(task_status == TaskStatus.Finish)
    elemsBinder.progressTxt.text = string.format("%s/%s",data.times,data.awardTimes)
    elemsBinder.progressBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityActivityCherry",sprite_src)
    local awards = data.award
    --奖励
    if elemsBinder.awardItem then
        local ele = CommonHelper.GetUIElemBinder(elemsBinder.awardItem)
        local award = awards[1]
        local itemId = award.itemId
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            ele.lockRoot.gameObject:SetActive(false)
            ele.numTxt.text = award.count
            ele.icon:SetNativeSize()
            ele.avatarFrame:SetActive(false)
            ele.icon.gameObject:SetActive(true)
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SpecialEffect then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
                ele.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
            elseif item_type == EnumDefine.ItemType.AvatarFrame then
                --头像框
                ele.avatarFrame:SetActive(true)
                ele.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,ele.avatarFrame.transform)
            else
                ele.icon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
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
        CommonHelper.GameFlowLog("activity_sakura2023_daily_go_click",action)
    else
        CommonHelper.GameFlowLog("activity_sakura2023_constant_go_click",action)
    end
    if action == 2027 or action == 2005 or action == 207 or action == 203 then
        UIHelper.ShowView(UIViewDef.Matching, false, 4)
    elseif action == 2028 then
        self:OnTabChange(1)
        self.tabs:SetSelect(1)
    elseif action == 2025 then 
        self:OnTabChange(3)
        self.tabs:SetSelect(3)
    end

end

function M:OnClickTaskRec(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    self.cherryActModel:cherryReceiveAward(self.activity_id,data.id,self.select_task_type)

    if self.select_task_type == TaskType.Today then
        CommonHelper.GameFlowLog("activity_sakura2023_daily_get_click",data.action)
    else
        CommonHelper.GameFlowLog("activity_sakura2023_constant_get_click",data.action)
    end
end


function M:OnInitShopItem(item_info)

    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickShopGoodsItem,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local payment = data.payment
    local product = data.product
    local itemId = product.itemId
    elemsBinder.price.text = payment.count
    elemsBinder.mask:SetActive(data.leftNum == 0)
    elemsBinder.name.text = i18NStr["item_name_"..itemId]
    elemsBinder.lock:SetActive(data.openAt > self.curTime and data.openAt > 0)
    elemsBinder.lockTxt.text = string.format("%s %s",get_time_desc2(data.openAt),i18NStr.ACT_SAKURA_TIME_EXCHANGE_OPEN) 
    local pay_id = data.payment.itemId
    elemsBinder.currencyIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityActivityCherry",currency_icon[pay_id])
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    if data.leftNum == 0 then
        elemsBinder.limit.text = i18NStr.SOLD_OUT
    else
    local less = data.leftNum < 0 and "∞" or data.leftNum
        elemsBinder.limit.text = string.format("%s%s",i18NStr.THE_REMAINDER,less)
    end   
    local item_cfg = Configuration.item_config[itemId]
    local ele = CommonHelper.GetUIElemBinder(elemsBinder.goodsItem)
    if ele and item_cfg  then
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
            elseif item_type == EnumDefine.ItemType.SpecialEffect then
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
    end
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    local data = item_info.data
    if data then
        if data.leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        elseif data.openAt > self.curTime then
            CommonHelper.ShowTips(i18NStr.ACT_SAKURA_TIPS_EXCHANGE)
            return
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num)
                self.cherryActModel:cherryMarketBuy(self.activity_id,data.id,num)
                local item_id = data.product.itemId
                CommonHelper.GameFlowLog("activity_sakura2023_buy_click",item_id)
            end)
        end
    end
    local id = data.product.itemId
    CommonHelper.GameFlowLog("activity_sakura2023_redeem_item_click",id)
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
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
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

function M:OnCherryUserInfo(data,req_data)
    local aim_data = self.cherryActModel:GetMainPageData(req_data.tag)
    if aim_data then
        if req_data.tag == 0 then
            local task_list = self:SortTask(aim_data.dailyProgress)
            local aim_list = self:SortTask(aim_data.cumulativeProgress)
            self.task_list_view:UpdateListData(task_list)
            self.aim_list_viw:UpdateListData(aim_list)
        else
            local shop_list = self:SortShopData(aim_data.products)
            self.shop_list_view:UpdateListData(shop_list)
        end
    end
    self:RefreshRedPoint()
    self:RefreshCurrency()

    if self.is_enter then
        local data = self.cherryActModel:GetRedPointData()
        if data == nil then
            return
        end
        if data.taskRed and self.select_tab_idx ~= 1 then
            self:OnTabChange(1)
            self.tabs:SetSelect(1)
        elseif data.aimRed and self.select_tab_idx ~= 2 then
            self:OnTabChange(2)
            self.tabs:SetSelect(2)
        elseif self.select_tab_idx ~= 1 then
            self:OnTabChange(1)
            self.tabs:SetSelect(1)
        end
        self.is_enter = false
    end

    local is_show_red = self.cherryActModel:GetIsLoginRedPoint()
    if is_show_red and req_data.tag == 1 then
        --刷新活动list
        self.activityModel:activityList()
        self.cherryActModel:SetIsLoginRedPoint(false)
    end
end

function M:OnCherryReceiveAward(data,req_data)
    local task_id = req_data.taskId
    local task_type = req_data.taskType
    local main_data = self.cherryActModel:GetMainPageData(0)
    
    local task_data = main_data.dailyProgress 
    if task_type == TaskType.Aim then
        task_data = main_data.cumulativeProgress
    end

    if task_data then
        local aim_task = nil
        for k,v in pairs(task_data or {}) do
            if v and v.id == task_id then
                aim_task = v
                break
            end
        end
        if aim_task then
            local awards = {}
            for _, award_data in ipairs(aim_task.award) do
                awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
            end
            CommonHelper.ShowReward(awards)
            --重新请求数据
            self.cherryActModel:cherryUserInfo(self.activity_id,0)
            self.activityModel:activityList()
        end
    end
end

function M:OnCherryMarketBuy(data,req_data)
    if UIHelper.IsViewShow(UIViewDef.ActivityShopBuy) then
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
    local item_id = nil
    local count = 1
    local main_page_data = self.cherryActModel:GetMainPageData(1)
    if main_page_data and main_page_data.products then
        for k,v in pairs(main_page_data.products or {}) do
            if v and v.id == req_data.id then
                item_id = v.product.itemId
                count = v.product.count
                break
            end
        end
        if item_id then
            local awards = {}
            awards[1] = {itemID = item_id, num = count * req_data.num, category = 0}
            CommonHelper.ShowReward(awards)
            self.cherryActModel:cherryUserInfo(self.activity_id,1)
            self.cherryActModel:cherryUserInfo(self.activity_id,0)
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
        if v.openAt > self.curTime then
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

    local data = self.cherryActModel:GetRedPointData()
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.taskRedPoint:SetActive(data.taskRed)
    uiElemsBinder.aimRedPoint:SetActive(data.aimRed)
    uiElemsBinder.shopRedPoint:SetActive(data.shopRed)
end

function M:RefreshCurrency()

    local data = self.cherryActModel:GetCurrencyData()
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.goodsNum1.text = data.cherry
    uiElemsBinder.goodsNum2.text = data.biscuit
end

function M:RefreshRolePoster()
    local cur_date = os.date("*t", os.time())
    local show_role_id = 10011
    if cur_date.hour <= 7 or cur_date.hour >= 19 then
        show_role_id = 10011
    else
        show_role_id = 10006
    end

    if self.cur_show_role == show_role_id then
        return 
    end
    self.cur_show_role = show_role_id
    local uiElemsBinder = self.uiElemsBinder
    local role_src =  show_role_id == 10011 and "activity_sakuramatsuri_img_role_02" or"activity_sakuramatsuri_img_role_01"
    uiElemsBinder.rolePoster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityActivityCherry",role_src)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.desc.text = i18NStr.ACT_SAKURA_BUFF

    local names = {i18NStr.ACT_SAKURA_DAILY,i18NStr.ACT_SAKURA_CONSTANT,i18NStr.ACT_SAKURA_EXCHANGE}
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
