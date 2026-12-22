--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView/Common/SimpleListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

function M:ctor()
end

local cache_vec3 = Vector3.New(0, 0, 0)

local function get_time_str(timestamp)
    return os.date("%m/%d", timestamp)
end

local function get_time_str2(timestamp)
    return os.date("%m/%d  %H:%M", timestamp)
end

local get_num_by_k = function(num)
    if num >= 10000 then
        return math.floor(num / 1000).."K"
    end
    return num
end

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(1,1,1, 1),
}

local task_txt_colors = {
    [1] = Color.New(57 / 255, 38 / 255, 80 / 255, 1),
    [2] = Color.New(244 / 255, 208 / 255, 99 / 255, 1),
}

local TabType = {
    Matchg = 1,
    Task = 2,
    Shop = 3
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpringSportMainViewBinder
---@field shopShow UnityEngine.GameObject
---@field taskShow UnityEngine.GameObject
---@field mainShow UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field ruleButton UnityEngine.GameObject
---@field backButton UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field mainDesc UnityEngine.UI.Text
---@field msgContent UnityEngine.UI.Text
---@field currencyText UnityEngine.UI.Text
---@field timeText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type SpringSportMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type SpringSportModel
    self.SpringSportModel = GameModules.ModelMgr:GetModel(EModelType.SpringSportModel)
    ---@type SeventeenModel
    self.seventeenModel = GameModules.ModelMgr:GetModel(EModelType.SeventeenModel)
    ---@type LobbyModel
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.shopBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.shopShow)
    self.taskBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.taskShow)
    self.mainBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.mainShow)
    ---@type springSportActivityInfo
    self.springSportActivityData = nil
    self.cur_select_tab = nil
    self.tabs = MultiToggleComp.new(self.uiElemsBinder.tabList, 1, tab_clolors, self.OnTabChange, self)
    self.listView = SimpleListView.new(self.taskBinder.content,self.taskBinder.item, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.shopList = SimpleListView.new(self.shopBinder.content, self.shopBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.game_data = nil
    self.start_matching = false
    self.is_receive_enter_room = false
    self.delay_timer = nil
end

function M:OnShow(activityData,selectIndex)
    self.isMatching = self.lobbyModel:IsSeventeenMatch(1)
    self.timerTable = TimerTable.new()
    selectIndex = selectIndex or 1
    self.cur_select_tab = selectIndex
    self:InitCurRoleInfo()
    self.SpringSportModel:springSportActivityInfo()
    self.seventeenModel:readSeventeenGame()
    self.SpringSportModel:PlayActMusic()
    self:StartDelayTimer()
    self:OnRefershMatchBtn()

end

function M:InitCurRoleInfo()
    --local serverTime = CommonHelper.GetCurrSrvTime()
    local serverTime = os.time()
    self.talkStrMap = {}
    self.talkAudioMap = {}
    self.talkTabAudioMap = {}
    self.tabStrMap = {}

    self.talkStrMap = {"sound_content_10042_8005","sound_content_10042_8006","sound_content_10042_8007"}
    self.talkAudioMap = {8005,8006,8007}
    self.talkTabAudioMap = {8001,8003,8012}
    self.tabStrMap = {"sound_content_10042_8001","sound_content_10042_8003","sound_content_10042_8012"}
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleRoot,self.OnClickRole)
    UITools.AddSelfClickHandle(self,uiElemsBinder.ruleButton,self.OnClickQuestionBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.backButton,self.OnClickClose)
    local mainBinder = self.mainBinder
    UITools.AddSelfClickHandle(self,mainBinder.ruleButton,self.OnClickMatchRuleBtn)
    UITools.AddSelfClickHandle(self,mainBinder.matchButton,self.OnClickMatchBtn)
    UITools.AddSelfClickHandle(self,mainBinder.questionButton,self.OnClickMatchQuesBtn)

    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBtn,self.OnClickItemTips)
    --UITools.AddSelfClickHandle(self,uiElemsBinder.itemTipsBtn,self.OnClickItemTips)

    Event.AddSelfListener(self, NetEvt.springSportActivityInfo, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.springSportTaskInfo, self.ShowTaskView)
    Event.AddSelfListener(self, NetEvt.springSportStoreInfo, self.ShowShopView)
    Event.AddSelfListener(self, NetEvt.springSportExchange, self.OnShopExchanged)
    Event.AddSelfListener(self, NetEvt.springSportReceiveTask, self.OnTaskExchanged)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)

    --匹配
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    Event.AddSelfListener(self, NetEvt.readSeventeenGame, self.OnReadSeventeenGame)
    Event.AddSelfListener(self, NetEvt.seventeenGameSign, self.OnSeventeenGameSign)
    Event.AddSelfListener(self, NetEvt.seventeenGameCancel, self.OnSeventeenGameCancel)
    --Event.AddSelfListener(self, NetEvt.cmd_seventeen_game_matching_change, self.OnRefershPlayerCount)


end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:StartDelayTimer()
    self.delay_timer = self.timerTable:Append(function()
        self.seventeenModel:readSeventeenGame()
    end,10,-1)
end

function M:OnClickItemTips(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.activity_sports_propst_001, pos)
end

function M:OnClickQuestionBtn()
    UIHelper.ShowView(UIViewDef.SpringSportRuleRule)
end

function M:OnClickMatchRuleBtn()
    UIHelper.ShowView(UIViewDef.SeventeenGuide)
end

function M:OnClickMatchQuesBtn()
    UIHelper.ShowView(UIViewDef.SeventeenRule)
end

function M:OnClickMatchBtn()
    CommonHelper.GameFlowLog("activity_sports_start_click")
    --这里进行匹配
    if self.game_data == nil then
        return
    end
    if self.game_data[1] == nil then
        return
    end
    local id = self.game_data[1].id
    if self.isMatching then
        self.seventeenModel:seventeenGameCancel(self.curMatchID,id)
    else
        self.seventeenModel:seventeenGameSign(id,1)
    end
end

function M:OnRefershView()
    ---@type springSportActivityInfo
    self.springSportActivityData = self.SpringSportModel:GetSpringSportActivityInfo()
    self.tabs:SetSelect(self.cur_select_tab)
    self:OnTabChange(self.cur_select_tab)
    self:OnRefershOtherShow()
    if self.springSportActivityData.isFirstView then
        UIHelper.ShowView(UIViewDef.SeventeenGuide)
        self.springSportActivityData.isFirstView = false
    end
    self.mainBinder.unmatchBg:SetActive(not self.isMatching)
    self.mainBinder.matchingBg:SetActive(self.isMatching)
end

function M:OnRefershOtherShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.dailyRed:SetActive(self.springSportActivityData.redPointTask)
    uiElemsBinder.shopRed:SetActive(self.springSportActivityData.redPointExchange)
    uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_sports_time)
    uiElemsBinder.taskTipsText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_sports_tip_003)
   --[[ local serverTime = CommonHelper.GetCurrSrvTime()
    if serverTime > self.springSportActivityData.endTime then
        uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_003)
    else
        uiElemsBinder.timeText.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_sports_rule_003)
    end]]
    self:OnExpNumChange()
end

function M:OnReadSeventeenGame(data,req_data)
    self.game_data = data
    if data and data[1] then
        local uiElemsBinder = self.mainBinder
        uiElemsBinder.numberText.text = data[1].onlineNum
    end
end

function M:OnSeventeenGameSign(data,req_data)
    self.curMatchID = data.matchID
    self.isMatching = true
    self:OnRefershMatchBtn()
    self.seventeenModel:readSeventeenGame()
end


function M:OnRefershPlayerCount(data,req_data)
    local uiElemsBinder = self.mainBinder
    uiElemsBinder.numberText.text = data[1].onlineNum
    --[[self.game_data = data
    if data and data[1] then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.matchNumText.text = data[1].onlineNum
    end]]
end

function M:OnXXX(data,req_data)
    local math_info = {
        rule = {
            playerCount = 4
        }
    }
    UIHelper.ShowView(UIViewDef.DirectiveMatching, math_info, true, self.is_receive_enter_room)
end

function M:OnS2CCMDEnterRoom()
    --self.is_receive_enter_room = true
end

function M:OnSeventeenGameCancel(data,req_data)
    self.isMatching = false
    self:OnRefershMatchBtn()
    self.seventeenModel:readSeventeenGame()
end

function M:OnRefershMatchBtn()
    self.mainBinder.unmatchBg:SetActive(not self.isMatching)
    self.mainBinder.matchingBg:SetActive(self.isMatching)
end

function M:OnExpNumChange()
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local coinTextNum = bagpackModel:GetItemNum(EnumDefine.ItemID.SpringSport)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(coinTextNum)
end

function M:OnTabChange(idx, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tabNodeList[TabType.Matchg]:SetActive(idx == TabType.Matchg)
    uiElemsBinder.tabNodeList[TabType.Task]:SetActive(idx == TabType.Task)
    uiElemsBinder.tabNodeList[TabType.Shop]:SetActive(idx == TabType.Shop)
    self.cur_select_tab = idx
    if idx == TabType.Matchg then
        self:ShowMatchView()
        CommonHelper.GameFlowLog("activity_sports_entrance_click")
    elseif idx == TabType.Task then
        self.SpringSportModel:springSportTaskInfo()
        CommonHelper.GameFlowLog("activity_sports_quests_click")
    elseif idx == TabType.Shop then
        uiElemsBinder.shopRed:SetActive(false)
        self.SpringSportModel:springSportStoreInfo()
        CommonHelper.GameFlowLog("activity_sports_store_click")
    end
    if self.notPlayRole then
        self.notPlayRole = false
        return
    end
    self:ShowTalkConent()
end

function M:OnClickRole()
    CommonHelper.GameFlowLog("activity_sports_yin_click")
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    if self.curConentIndex > 3 then
        self.curConentIndex = 1
    end
    self:ShowTalkConent(true,self.curConentIndex)
end

function M:ShowTalkConent(isClick)
    local talkMsgStr = ""
    local len = 5
    if isClick then
        if self.curConentIndex > 3 then
            self.curConentIndex = 1
        end
        talkMsgStr = i18NStr[self.talkStrMap[self.curConentIndex]]
        if self.talkAudioMap[self.curConentIndex] then
            SoundManager.StopAudioByType(SoundType.Voice)
            len = SoundManager.PlayWithRole(10042,0,0, self.talkAudioMap[self.curConentIndex], SoundType.Voice)
        end
        self.curConentIndex = self.curConentIndex + 1
    else
        talkMsgStr = i18NStr[self.tabStrMap[self.cur_select_tab]]
        if self.talkTabAudioMap[self.cur_select_tab] then
            SoundManager.StopAudioByType(SoundType.Voice)
            len = SoundManager.PlayWithRole(10042,0,0, self.talkTabAudioMap[self.cur_select_tab], SoundType.Voice)
        end
    end
    self.uiElemsBinder.msgBg:SetActive(false)
    self.uiElemsBinder.msgBg:SetActive(true)
    self.uiElemsBinder.msgContent.text = talkMsgStr
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.show_msg_timer ~= nil then
        self.show_msg_timer:Stop()
        self.show_msg_timer = nil
    end

    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, len + 1, 1)
end

function M:ShowMatchView()


end

function M:ShowTaskView()
    self.taskInfoData = self.SpringSportModel:GetSpringSportTaskInfos()
    --任务列表刷新
    local sortTaskData = self:SortTask(self.taskInfoData)
    self.listView:UpdateListData(sortTaskData)
end

function M:OnTaskExchanged()
    --self.SpringSportModel:springSportTaskInfo()
    self.notPlayRole = true
    self.SpringSportModel:springSportActivityInfo()
end

function M:SortTask(task_list_data)
    local task_status_sort_num =
    {
        [EnumDefine.TaskStatus.Finish] = 1,
        [EnumDefine.TaskStatus.Doing] = 2,
        [EnumDefine.TaskStatus.Todo] = 3,
        [EnumDefine.TaskStatus.Lock] = 4,
        [EnumDefine.TaskStatus.Received] = 5,
    }
    table.sort(task_list_data,function(a,b)
        if a.status ~= b.status then
            return task_status_sort_num[a.status] < task_status_sort_num[b.status]
        else
            return a.id < b.id
        end
    end)
    return task_list_data
end


function M:ShowShopView()
    ---@type activityStoreExchangeInfo[]
    self.storeItemInfos = self.SpringSportModel:GetActivityStoreExchangeInfo()
    local sortShopList = self:SortShopList(self.storeItemInfos or {})
    self.shopList:UpdateListData(sortShopList)
end


function M:OnShopExchanged()
    self.notPlayRole = true
    self.SpringSportModel:springSportActivityInfo()
end

function M:SortShopList(shopList)
    ---@param a activityStoreExchangeInfo
    ---@param b activityStoreExchangeInfo
    table.sort(shopList,function(a, b)
        local remainA = a.times
        local remainB = b.times
        if remainA <= 0 and remainB <= 0 then
            return a.id < b.id
        elseif remainA <= 0 then
            return false
        elseif remainB <= 0 then
            return true
        end
        return a.id < b.id
    end)
    return shopList
end


function M:ClickItem(go,item_info)
    local award = {itemId = item_info.data.award[1].itemId,count = item_info.data.award[1].count}
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.ItemTips, award,pos)
end

function M:OnInitTaskItem(item_info)
    local elemsBinder = item_info.elemsBinder
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.iconBg, self.ClickItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.drawBtn, self.OnClickDrawBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.finishedFlag, self.OnClickReceivedBtn, item_info)
end

---@param data TaskProgress
function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type TaskProgress
    local taskData = data
    local elemsBinder = item_info.elemsBinder;
    local desc
    if i18NStr["ACTIVITY_ACTION_"..data.action] then
        desc = string.format(i18NStr["ACTIVITY_ACTION_"..data.action], get_num_by_k(data.awardTimes))
    else
        desc = "error: action:"..data.action.."  is nil !"
    end
    if desc == nil then
        desc = taskData.action.." 配置任务次数错误数量 "..taskData.awardTimes
    end

    elemsBinder.taskProcessText.text = string.format("%s/%s", data.times, data.awardTimes)
    local progress =  (data.times / data.awardTimes)
    if progress > 1 then
        progress = 1
    end
    local txt_color
    elemsBinder.fillIlmg.fillAmount = progress

    elemsBinder.taskNameText.text = desc
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(true)
        txt_color = task_txt_colors[2]
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.finishedFlag.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]

    else
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
    end
    elemsBinder.taskProcessText.color = txt_color
    --奖励
    elemsBinder.iconNum.text = taskData.award[1].count

    if item_info.data.action == 2013 then
        elemsBinder.goToBtn:SetActive(false)
    end
end

function M:OnClickGoToBtn(go,item_info)

    local data = item_info.data
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.SpringSport)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if not activity_data or serverTime >= activity_data.endTime then
        CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
        return
    end
    local task_jump_config = Configuration.activity_task_jump_config
    local cfg_item = task_jump_config[item_info.data.action]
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
            --UIHelper.HideView(UIViewDef.MemoryRainMain)
            self:Close()
            --self:CheckClosePanel(cfg_item.jumpReturnParam)
        elseif cfg_item.jump == "ActivitySpringSportMainTask" then
            self.cur_select_tab = 2
            self:OnTabChange(self.cur_select_tab)
        else
            local param
            if cfg_item.jump_param ~= nil and cfg_item.jump_param ~= "" then
                param = tonumber(cfg_item.jump_param)
            end
            UIHelper.ShowView(UIViewDef[cfg_item.jump], param)
            self:CheckClosePanel(cfg_item.jumpReturnParam)
        end
    elseif item_info.data.action == 2059 then
        --切换页签
        self.cur_select_tab = 1
        self.tabs:SetSelect(self.cur_select_tab)
        self:OnTabChange(self.cur_select_tab)
    end
end

function M:OnClickDrawBtn(go,item_info)
    self.SpringSportModel:springSportReceiveTask()
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type activityStoreExchangeInfo
    local data = item_info.data
    if data then
        local leftNum = data.times
        data.leftNum = leftNum
        if leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                self.SpringSportModel:springSportExchange(data.id,num,data.product)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItemClick, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.priceLayout, self.OnClickShopItem, item_info)
    --UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

---@param data activityStoreExchangeInfo
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    --data.payment.itemId = EnumDefine.ItemID.FLHSHelp
    --local paymentItem_cfg = Configuration.item_config[itemId]
    if item_cfg then
        elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.shopIcon:SetNativeSize()
        elemsBinder.shopName.text = item_cfg.name
        local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.AvatarFrame then
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
        else
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        end
    else
        local title_cfg = Configuration.title_config[itemId]
        if title_cfg then
            elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            elemsBinder.shopIcon:SetNativeSize()
            elemsBinder.shopName.text = i18NStr["title_name_"..itemId]
        end
    end
    local remainValue = data.times
    local remainStr = remainValue
    --[[if remainValue <= 0 then
        remainStr = string.format("<color=#D22817>%s</color>",remainValue)
    end]]
    if data.monthRefresh then
        elemsBinder.remainText.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM..remainStr
    else
        elemsBinder.remainText.text = i18NStr.THE_REMAINDER..remainStr
    end
    --elemsBinder.paymentImg.sprite = self.uiResLoaderCmptCache:LoadItem(paymentItem_cfg.icon)
    --elemsBinder.paymentImg:SetNativeSize()
    --local item_type = item_cfg_item.type
    --[[ local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
     if CommonHelper.IsEquip(item_type) then
         short_name = get_goods_short_name(item_cfg_item.name,split_char)
     end]]
    elemsBinder.priceText.text = data.payment.count
    --是否已经兑换完了
    if remainValue <= 0 then
        --兑换完了
        elemsBinder.soldOutGo:SetActive(true)
        elemsBinder.priceLayout:SetActive(false)
        --elemsBinder.prizeBtn:SetState(EnumDefine.ButtonState.Gray)
        elemsBinder.priceText.text = i18NStr.SOLD_OUT
    else
        elemsBinder.soldOutGo:SetActive(false)
        elemsBinder.priceLayout:SetActive(true)
        --是否能兑换
        --elemsBinder.prizeBtn:SetState(EnumDefine.ButtonState.Normal)
    end

end

function M:OnClickClose()
    --self.uiElemsBinder.animator:Play("Close_TaskPanel",0,0)
    --self:DelayClose(GameParam.NormalPopDelayTime)
    self:Close()
end

function M:OnClose()
    --[[ local data = self.starActivityModel:GetEXTeamPageData()
     if data and data.storeRed then
         self.starActivityModel:eXTeamPage()
     end]]
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    if self.show_msg_timer ~= nil then
        self.show_msg_timer:Stop()
        self.show_msg_timer = nil
    end

    if self.delay_timer then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    GameHelper.PlayDefaultBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
   --[[ self.uiElemsBinder.timeDesc2.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_001)
    local names = {i18NStr.activity_afterschool_btn_001,i18NStr.activity_afterschool_btn_002,i18NStr.activity_afterschool_btn_003}
    self.tabs:UpdateName(names)]]
end


return M