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

local talkRoles = {10007,10030,10029}

local tab_clolors = {
    Color.New(1,1,1, 1),
    Color.New(1,1,1, 1),
}

local task_txt_colors = {
    [1] = Color.New(44 / 255, 69 / 255, 99 / 255, 1),
    [2] = Color.New(206 / 255, 121 / 255, 141 / 255, 1),
}

local TabType = {
    Matchg = 1,
    Task = 2,
    Shop = 3
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityAfterSchoolMainViewBinder
---@field questionBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field itemTipsBtn UnityEngine.GameObject
---@field currencyNode UnityEngine.GameObject
---@field talkBg UnityEngine.GameObject
---@field dailyRed UnityEngine.GameObject
---@field shopRed UnityEngine.GameObject
---@field matchQuesBtn UnityEngine.GameObject
---@field matchRuleBtn UnityEngine.GameObject
---@field matchBtn UnityEngine.GameObject
---@field matchingBG UnityEngine.GameObject
---@field matchBG UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field dailyRed UnityEngine.GameObject
---@field shopRed UnityEngine.GameObject
---@field listView UnityEngine.UI.ListView
---@field content UnityEngine.RectTransform
---@field logo UnityEngine.UI.Image
---@field talkConentText UnityEngine.UI.Text
---@field timeDesc UnityEngine.UI.Text
---@field matchNumText UnityEngine.UI.Text
---@field matchingText UnityEngine.UI.Text
---@field matchText UnityEngine.UI.Text
---@field matchInfoText UnityEngine.UI.Text
---@field activityDesc UnityEngine.UI.Text
---@field title UnityEngine.UI.Text
---@field timeDesc2 UnityEngine.UI.Text


function M:OnBindVariable()
    ---@type ActivityAfterSchoolMainViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type AfterSchoolModel
    self.AfterSchoolModel = GameModules.ModelMgr:GetModel(EModelType.AfterSchoolModel)
    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    ---@type MahjongTimeActivityInfo
    self.mahjongTimeActivityInfoData = nil
    self.talkRoleId = nil
    self.cur_select_tab = nil
    self.tabs = MultiToggleComp.new(self.uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self.shopList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.command_game_data = nil
    self.start_matching = false
    self.is_receive_enter_room = false
    self.delay_timer = nil
end

function M:OnShow(activityData,selectIndex)
    self.timerTable = TimerTable.new()
    selectIndex = selectIndex or 1
    self.cur_select_tab = selectIndex
    self:InitCurRoleInfo()
    self.AfterSchoolModel:mahjongTimeActivityInfo()
    self.lobbyModel:readCommandGame()
    self.AfterSchoolModel:PlayActMusic()
    self:StartDelayTimer()
end

function M:InitCurRoleInfo()
    --local serverTime = CommonHelper.GetCurrSrvTime()
    local serverTime = os.time()
    self.talkStrMap = {}
    self.talkAudioMap = {}
    self.talkTabAudioMap = {}
    self.tabStrMap = {}

    if serverTime <= 1713470399 then
        self.talkRoleId = 1
        self.talkStrMap = {"activity_afterschool_talk_004","activity_afterschool_talk_005","activity_afterschool_talk_006"}
        self.tabStrMap = {"activity_afterschool_talk_001","activity_afterschool_talk_003","activity_afterschool_talk_002"}
    elseif serverTime <= 1714247999 then
        self.talkRoleId = 2 --风间待改
        self.talkStrMap = {"sound_content_10030_8005","sound_content_10030_8006","sound_content_10030_8007"}
        self.talkAudioMap = {8005,8006,8007}
        self.talkTabAudioMap = {8001,8002,8003}
        self.tabStrMap = {"sound_content_10030_8001","sound_content_10030_8002","sound_content_10030_8003"}
    elseif serverTime <= 1714939199 then
        self.talkRoleId = 3 --萌木待改
        self.talkStrMap = {"sound_content_10029_8005","sound_content_10029_8006","sound_content_10029_8007"}
        self.talkAudioMap = {8005,8006,8007}
        self.talkTabAudioMap = {8001,8003,8002}
        self.tabStrMap = {"sound_content_10029_8001","sound_content_10029_8003","sound_content_10029_8002"}
    end
    for i,v in pairs(self.uiElemsBinder.rolesGoList) do
        v:SetActive(i == self.talkRoleId)
    end
    --激活对应的角色
    if self.talkRoleId == 1 then

    elseif self.talkRoleId == 2 then

    elseif self.talkRoleId == 3 then

    end
    
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.roleRoot,self.OnClickRole)
    UITools.AddSelfClickHandle(self,uiElemsBinder.questionBtn,self.OnClickQuestionBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.matchRuleBtn,self.OnClickMatchRuleBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.matchBtn,self.OnClickMatchBtn)
    UITools.AddSelfClickHandle(self,uiElemsBinder.matchQuesBtn,self.OnClickMatchQuesBtn)
    --UITools.AddSelfClickHandle(self,uiElemsBinder.currencyNode,self.OnClickItemTips)
    UITools.AddSelfClickHandle(self,uiElemsBinder.itemTipsBtn,self.OnClickItemTips)

    Event.AddSelfListener(self, NetEvt.mahjongTimeActivityInfo, self.OnRefershView)
    Event.AddSelfListener(self, NetEvt.mahjongTimeTaskInfo, self.ShowTaskView)
    Event.AddSelfListener(self, NetEvt.mahjongTimeExchangeInfo, self.ShowShopView)
    Event.AddSelfListener(self, NetEvt.mahjongTimeExchange, self.OnShopExchanged)
    Event.AddSelfListener(self, NetEvt.mahjongTimeReceiveTask, self.OnTaskExchanged)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.readCommandGame, self.OnReadCommandGame)
    Event.AddSelfListener(self, NetEvt.commandGameSign, self.OnCommandGameSign)
    Event.AddSelfListener(self, NetEvt.s2c_cmd_enter_room, self.OnS2CCMDEnterRoom)
    
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:StartDelayTimer()
    self.delay_timer = self.timerTable:Append(function()
        self.lobbyModel:readCommandGame()
    end,10,-1)
end

function M:OnClickItemTips(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.activity_afterschool_tips_003, pos)
end

function M:OnClickQuestionBtn()
    UIHelper.ShowView(UIViewDef.ActivityAfterSchoolRule)
end

function M:OnClickMatchRuleBtn()
    UIHelper.ShowView(UIViewDef.DirectiveCardRuleTips)
end

function M:OnClickMatchQuesBtn()
    UIHelper.ShowView(UIViewDef.DirectiveCardRule)
end

function M:OnClickMatchBtn()
    CommonHelper.GameFlowLog("activity_school_mahjong_start")
    --这里进行匹配
    if self.command_game_data == nil then
        return
    end
    if self.command_game_data[1] == nil then
        return
    end
    local id = self.command_game_data[1].id
    self.lobbyModel:commandGameSign(id)
end

function M:OnRefershView()
    self.mahjongTimeActivityInfoData = self.AfterSchoolModel:GetMahjongTimeActivityInfoData()
    self.tabs:SetSelect(self.cur_select_tab)
    self:OnTabChange(self.cur_select_tab)
    self:OnRefershOtherShow()
    if self.mahjongTimeActivityInfoData.isPop then
        UIHelper.ShowView(UIViewDef.DirectiveCardRuleTips)
        self.mahjongTimeActivityInfoData.isPop = false
    end
end

function M:OnRefershOtherShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.dailyRed:SetActive(self.mahjongTimeActivityInfoData.redPointTask)
    uiElemsBinder.shopRed:SetActive(self.mahjongTimeActivityInfoData.redPointExchange)
    local serverTime = CommonHelper.GetCurrSrvTime()
    if serverTime > self.mahjongTimeActivityInfoData.endTime then
        uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_003)
    else
        uiElemsBinder.timeDesc.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_002)
    end
    self:OnExpNumChange()
end

function M:OnReadCommandGame(data,req_data)
    self.command_game_data = data
    if data and data[1] then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.matchNumText.text = data[1].onlineNum
    end
end

function M:OnCommandGameSign(data,req_data)
    local math_info = {
        rule = {
            playerCount = 4
        }
    }
    UIHelper.ShowView(UIViewDef.DirectiveMatching, math_info, true, self.is_receive_enter_room)
end

function M:OnS2CCMDEnterRoom()
    self.is_receive_enter_room = true
end

function M:CommandGameCancel(data,req_data)
    
end

function M:OnExpNumChange()
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local coinTextNum = bagpackModel:GetItemNum(EnumDefine.ItemID.AfterSchoolCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(coinTextNum)
end

function M:OnTabChange(idx, pre_select_idx)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tabNodeList[TabType.Matchg]:SetActive(idx == TabType.Matchg)
    uiElemsBinder.tabNodeList[TabType.Task]:SetActive(idx == TabType.Task)
    uiElemsBinder.tabNodeList[TabType.Shop]:SetActive(idx == TabType.Shop)
    if idx == TabType.Matchg then
        self:ShowMatchView()
        CommonHelper.GameFlowLog("activity_school_mahjong_display")
    elseif idx == TabType.Task then
        self.AfterSchoolModel:mahjongTimeTaskInfo()
        CommonHelper.GameFlowLog("activity_school_daily_display")
    elseif idx == TabType.Shop then
        uiElemsBinder.shopRed:SetActive(false)
        self.AfterSchoolModel:mahjongTimeExchangeInfo()
        CommonHelper.GameFlowLog("activity_school_redeem_display")
    end
    self.cur_select_tab = idx
    self.talkConentFlagMap = self.talkConentFlagMap or {}
    self.talkConentFlagMap[idx] = true
    self:ShowTalkConent()
end

function M:OnClickRole()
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
            len = SoundManager.PlayWithRole(talkRoles[self.talkRoleId],0,0, self.talkAudioMap[self.curConentIndex], SoundType.Voice)
        end
        self.curConentIndex = self.curConentIndex + 1
    else
        talkMsgStr = i18NStr[self.tabStrMap[self.cur_select_tab]]
        if self.talkTabAudioMap[self.cur_select_tab] then
            SoundManager.StopAudioByType(SoundType.Voice)
            len = SoundManager.PlayWithRole(talkRoles[self.talkRoleId],0,0, self.talkTabAudioMap[self.cur_select_tab], SoundType.Voice)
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
    self.rainMemDiaryTaskInfoData = self.AfterSchoolModel:GetMahjongTimeTaskInfoData()
    --任务列表刷新
    local sortTaskData = self:SortTask(self.rainMemDiaryTaskInfoData)
    self.listView:UpdateListData(sortTaskData)
end

function M:OnTaskExchanged()
    self.AfterSchoolModel:mahjongTimeActivityInfo()
    --self.AfterSchoolModel:mahjongTimeTaskInfo()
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
    ---@type MahjongStoreItemInfo[]
    self.mahjongStoreItemInfos = self.AfterSchoolModel:GetMahjongStoreItemInfoDatas()
    local sortShopList = self:SortShopList(self.mahjongStoreItemInfos or {})
    self.shopList:UpdateListData(sortShopList)
end


function M:OnShopExchanged()
    self.AfterSchoolModel:mahjongTimeActivityInfo()
end

function M:SortShopList(shopList)
    ---@param a MahjongStoreItemInfo
    ---@param b MahjongStoreItemInfo
    table.sort(shopList,function(a, b)
        local remainA = a.exchangeMaxTime - a.exchangeTime
        local remainB = b.exchangeMaxTime - b.exchangeTime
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

function M:OnInitTaskItem(itemGo, data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.iconBg, self.ClickItem, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.goToBtn, self.OnClickGoToBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.drawBtn, self.OnClickDrawBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.finishedClick, self.OnClickReceivedBtn, item_info)
    return item_info
end

---@param data MahjongTimeTaskInfo
function M:OnUpdateTaskItem(item_info, data, data_idx)
    ---@type MahjongTimeTaskInfo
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
    elemsBinder.progessImg.sizeDelta = Vector2.New(331 * progress,13)

    elemsBinder.taskNameText.text = desc
    if data.status == EnumDefine.TaskStatus.Finish then
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(true)
        txt_color = task_txt_colors[2]
        elemsBinder.bgImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAfterSchoolMain","right_richengbiao_panel_piyolist_item1_frame_kelingqu")
    elseif data.status == EnumDefine.TaskStatus.Received then
        elemsBinder.finishedFlag.gameObject:SetActive(true)
        elemsBinder.goToBtn.gameObject:SetActive(false)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        elemsBinder.bgImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAfterSchoolMain", "right_richengbiao_panel_piyolist_item2_frame_bukelingqu")
    else
        elemsBinder.finishedFlag.gameObject:SetActive(false)
        elemsBinder.goToBtn.gameObject:SetActive(true)
        elemsBinder.drawBtn.gameObject:SetActive(false)
        txt_color = task_txt_colors[1]
        elemsBinder.bgImg.sprite =  self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityAfterSchoolMain", "right_richengbiao_panel_piyolist_item2_frame_bukelingqu")
    end
    elemsBinder.taskProcessText.color = txt_color
    --奖励
    elemsBinder.iconNumber.text = taskData.award[1].count
    elemsBinder.drawText.text = i18NStr.act_mor_diary_button1
    elemsBinder.goToText.text = i18NStr.act_mor_diary_button2

    elemsBinder.finishedFlagImg.sprite = LocalizationUtil.GetLanSprite("right_richengbiao_panel_piyolist_item3_finished", "ActivityAfterSchoolMain", self.uiResLoaderCmptCache)
    elemsBinder.finishedFlagImg:SetNativeSize()

    if item_info.data.action == 2013 then
        elemsBinder.goToBtn:SetActive(false)
    end
end

function M:OnClickGoToBtn(go,item_info)

    local data = item_info.data
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local activity_data =  activityModel:GetActivityData(EnumDefine.ActivityType.AfterSchool)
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
        elseif cfg_item.jump == "ActivityAfterSchoolMainTask" then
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
    self.AfterSchoolModel:PlayClickAudio()
    local data = item_info.data
    ---@type TaskProgressData
    local data = item_info.data
    local award = {itemId = item_info.data.award[1].itemId,count = item_info.data.award[1].count}
    self.AfterSchoolModel:mahjongTimeReceiveTask(data.id,award)
end

function M:OnClickReceivedBtn(item_info)
    CommonHelper.ShowTips(i18NStr.TASK_STATUS_RECEIVED)
end

function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type MahjongStoreItemInfo
    local data = item_info.data
    if data then
        local leftNum = data.exchangeMaxTime - data.exchangeTime
        data.leftNum = leftNum
        if leftNum == 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                self.AfterSchoolModel:mahjongTimeExchange(data.id,num,data.product)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfButtonClick(self,elemsBinder.prizeBtn, self.OnClickShopItem, item_info)
    --UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

---@param data MahjongStoreItemInfo
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    --data.payment.itemId = EnumDefine.ItemID.FLHSHelp
    --local paymentItem_cfg = Configuration.item_config[itemId]
    if item_cfg then
        elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.shopIcon:SetNativeSize()
        elemsBinder.name.text = item_cfg.name
        --[[local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            ele.shopIcon.transform.localScale = cache_vec3:Set(0.7, 0.7, 0.7)
        end]]
    else
        local title_cfg = Configuration.title_config[itemId]
        if title_cfg then
            elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadTitle(itemId)
            elemsBinder.shopIcon:SetNativeSize()
            elemsBinder.name.text = i18NStr["title_name_"..itemId]
        end
    end
    local remainValue = data.exchangeMaxTime - data.exchangeTime
    local remainStr = remainValue
    --[[if remainValue <= 0 then
        remainStr = string.format("<color=#D22817>%s</color>",remainValue)
    end]]
    if data.monthRefresh then
        elemsBinder.remainiShowText.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM..remainStr
    else
        elemsBinder.remainiShowText.text = i18NStr.THE_REMAINDER..remainStr
    end
    --elemsBinder.paymentImg.sprite = self.uiResLoaderCmptCache:LoadItem(paymentItem_cfg.icon)
    --elemsBinder.paymentImg:SetNativeSize()
    --local item_type = item_cfg_item.type
   --[[ local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
    if CommonHelper.IsEquip(item_type) then
        short_name = get_goods_short_name(item_cfg_item.name,split_char)
    end]]
    elemsBinder.price.text = data.payment.count
    --是否已经兑换完了
    if remainValue <= 0 then
        --兑换完了
        elemsBinder.soldoutFlag:SetActive(true)
        elemsBinder.currencyIcon:SetActive(false)
        --elemsBinder.prizeBtn:SetState(EnumDefine.ButtonState.Gray)
        elemsBinder.price.text = i18NStr.SOLD_OUT
    else
        elemsBinder.soldoutFlag:SetActive(false)
        elemsBinder.currencyIcon:SetActive(true)
        --是否能兑换
        --elemsBinder.prizeBtn:SetState(EnumDefine.ButtonState.Normal)
    end
    elemsBinder.soldoutFlagImg.sprite = LocalizationUtil.GetLanSprite("right_xiaomaibu_panel_piyolist_item1_soldout", "ActivityAfterSchoolMain", self.uiResLoaderCmptCache)
    elemsBinder.soldoutFlagImg:SetNativeSize()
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
    self.uiElemsBinder.timeDesc2.text = DateUtil.TransLocalTimeByStr(i18NStr.activity_afterschool_time_001)
    local names = {i18NStr.activity_afterschool_btn_001,i18NStr.activity_afterschool_btn_002,i18NStr.activity_afterschool_btn_003}
    self.tabs:UpdateName(names)
end


return M
