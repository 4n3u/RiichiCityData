--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/11/28 18:25:58
    Comment: 圣诞活动主界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
--未通关
local main_random_say_default = {
    "ACT_XMAS_RD_1_1",
    "ACT_XMAS_RD_1_2",
    "ACT_XMAS_RD_1_3",
    "ACT_XMAS_RD_1_4",
}
--通关后播放
local main_random_say_pass = {
    "ACT_XMAS_RD_2_1",
    "ACT_XMAS_RD_2_2",
    "ACT_XMAS_RD_2_3",
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.refresh_ex_show = false
    self.is_activity_end = false
end

function M:OnShow(activity_data)
    self.timerTable = TimerTable.new()
    self.activity_data = activity_data
    self.activity_id = activity_data.activityId
    local christmasModel = GameModules.ModelMgr:GetModel(EModelType.ChristmasModel)
    self.christmasModel = christmasModel
    christmasModel:xmasMainPageInfo(activity_data.activityId)
    self:RefreshData()
    --检测是否有未完成的战斗， 直接进入
    -- local unfinished_room = christmasModel:GetUnFinishInfo()
    -- if unfinished_room then
    --     UIHelper.ShowView(UIViewDef.ActivityChristmasBattle, self.activity_data)
    -- end
    self.uiElemsBinder.timeTxt.text = self:GetActEndTimeDesc()
    self:PlayActMusic()
    self:ShowWelcomeMsg()
    local data = christmasModel:GetFukaseCoinGainConfig()
    if data ~= nil then
        self:OnXmasFukaseCoinGainConfig(data)
    else
        christmasModel:xmasFukaseCoinGainConfig(self.activity_data.activityId)
    end
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    --self.activityModel:activityList()
    self:StartCountDown()
end

function M:OnRefresh(activity_data, refesh_welcome)
    --从剧情中回来要主动刷新
    self:ShowWelcomeMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.infoBtn, self.OnClickInfo)
    UITools.AddSelfButtonClick(self, uiElemsBinder.taskBtn, self.OnClickTask)
    UITools.AddSelfButtonClick(self, uiElemsBinder.exchangeBtn, self.OnClickExchange)
    UITools.AddSelfButtonClick(self, uiElemsBinder.battleBtn, self.OnClickBattle)
    UITools.AddSelfButtonClick(self, uiElemsBinder.coinInfoBtn, self.OnClickCoinInfo)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleNode, self.OnClickRole)

    UITools.AddSelfButtonClick(self, uiElemsBinder.currency, self.OnClickCurrency)
    UITools.AddSelfButtonClick(self, uiElemsBinder.currency2, self.OnClickCurrency2)

    uiElemsBinder.coinEventMask.onPointEvent = function()
        uiElemsBinder.coinTips:SetActive(false)
    end

    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
    Event.AddSelfListener(self, NetEvt.xmasMainPageInfo, self.OnXmasMainPageInfo)
    Event.AddSelfListener(self, NetEvt.xmasFukaseCoinGainConfig, self.OnXmasFukaseCoinGainConfig)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.activityRoleClick, self.OnActivityRoleClick)
    Event.AddSelfListener(self, NetEvt.cmd_activity_task_finish, self.OnCMDActivityTaskFinish)

    Event.AddSelfListener(self, InternalEvt.update_shop_reddot, self.OnUpdateShopReddot)
    Event.AddSelfListener(self, InternalEvt.on_tournament_office_close, self.OnTournamentOfficeClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.show_welcom_msg = nil
    self.activityModel:activityList()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:StopCountTimer()
    if self.play_content_cor ~= nil then
        coroutine.stop(self.play_content_cor)
        self.play_content_cor = nil
    end
    UIHelper.HideView(UIViewDef.ActivityChristmasBattle)
    UIHelper.HideView(UIViewDef.ActivityChristmasExchange)
    UIHelper.HideView(UIViewDef.ActivityChristmasTask)
    UIHelper.HideView(UIViewDef.ActivityChristmasStory)
    UIHelper.HideView(UIViewDef.ActivityChristmasRule)
end

--界面销毁
function M:OnDestroy()
    GameHelper.PlayDefaultBGM()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickInfo()
    UIHelper.ShowView(UIViewDef.ActivityChristmasRule, self.activity_data, EnumDefine.xmasRuleType.Main)
end

function M:OnClickTask()
    UIHelper.ShowView(UIViewDef.ActivityChristmasTask, self.activity_data)
end

function M:OnClickExchange()
    UIHelper.ShowView(UIViewDef.ActivityChristmasExchange, self.activity_data)
end

function M:OnClickBattle()
    --兑换期间可以继续玩
    -- if self:IsExchangeTime() then
    --     CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    --     return 
    -- end
    UIHelper.ShowView(UIViewDef.ActivityChristmasBattle, self.activity_data)
end

function M:OnClickCoinInfo()
    --深濑币获得提示
    --UIHelper.ShowView(UIViewDef.ActivityChristmasRule, self.activity_data)
    self.uiElemsBinder.coinTips:SetActive(true)
end

function M:OnClickRole()
    GameModules.ModelMgr:GetModel(EModelType.Activity):activityRoleClick(self.activity_data.activityId)
    self.uiElemsBinder.coinTips:SetActive(false)
    self:SetWelcomeContent()
end

function M:OnClickCurrency()
end

function M:OnClickCurrency2()
end

function M:PlayActMusic()
    local bg_name = "xmas_bgm"
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayWithPath(EResType.Audios_christmas, bg_name, SoundType.back, true)
        --SoundManager.PlayActBgMusic(bg_name)
    end     
end

function M:GetRandomSayContent(aim_list)
    --刷新因子
    LuaUtil.UpdateRandomSeed()
    local rand_idx = math.random(1,#aim_list)
    return  i18NStr[aim_list[rand_idx]] or " "
end

function M:ShowWelcomeMsg()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    if mainpage_info == nil then
        if self.show_welcom_msg ~= 1 then
            self.show_welcom_msg = 1
            self:SetWelcomeContent("ACT_XMAS_WELCOME_1")
        end
    else
        --判断是否通关
        if self:IsPass() then
            if self.show_welcom_msg ~= 2 then
                self.show_welcom_msg = 2
                self:SetWelcomeContent("ACT_XMAS_WELCOME_2")
            end
        else
            if self.show_welcom_msg ~= 1 then
                self.show_welcom_msg = 1
                self:SetWelcomeContent("ACT_XMAS_WELCOME_1")
            end
        end
    end
end

function M:IsPass()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    if mainpage_info ~= nil and mainpage_info.floor == mainpage_info.highestFloor and #mainpage_info.unTriggerStories <= 0 then
        return true
    else
        return false
    end
end

function M:SetWelcomeContent(key)
    if self.play_content_cor ~= nil then
        coroutine.stop(self.play_content_cor)
        self.play_content_cor = nil
    end
    local content
    if key == nil then
        if self:IsPass() then
            content = self:GetRandomSayContent(main_random_say_pass)
        else
            content = self:GetRandomSayContent(main_random_say_default)
        end
    else
        content = i18NStr[key]
    end
    if self.msg_timer ~= nil then
        self.msg_timer:Stop()
    end
    self.uiElemsBinder.msgBg:SetActive(true)
    self.uiElemsBinder.msgContent.text = content
    self.msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
        self.msg_timer = nil
    end, 5, 1, nil, true)
    --self.play_content_cor = coroutine.start(self.PrintStoryContent,self, content)
end

--打字机效果
function M:PrintStoryContent(content)
    local tb = {}
    for char in string.gmatch(content,"[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(tb,char)
    end
    local str = ""
    for k,v in pairs(tb) do
        str = str..v
        self.uiElemsBinder.msgContent.text = str
        coroutine.wait(0.01)
    end
end

function M:IsExchangeTime()
    return self.refresh_ex_show
end

function M:IsActivityEnd()
    return self.is_activity_end
end

function M:GetCurTime()
    if self.curTime then
        return self.curTime
    end
    return self.activity_data.currentTime
end

function M:GetActEndTimeDesc()
    if self.activity_data then
        local cur_time = self:GetCurTime()
        if cur_time >= self.activity_data.endTime then
            local time_str = os.date("%Y/%m/%d  %H:%M", self.activity_data.receiveEndTime)
            return string.format(i18NStr.AC_CHRISTMAS_EXCHANGE_END_TIME,time_str)
        else

            local time_str = os.date("%Y/%m/%d  %H:%M", self.activity_data.endTime)
            return string.format(i18NStr.AC_CHRISTMAS_END_TIME,time_str)
        end
    end
    return ""
end

function M:StartCountDown()
    if not self.is_activity_end then
        local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
        local aim_act = activityModel:GetActivityData(EnumDefine.ActivityType.Xmas)
        local clientStartTime = activityModel.clientStartTime
        if aim_act then
            self:StopCountTimer()
            local elapse_time = os.time() - clientStartTime
            self.curTime = aim_act.currentTime + elapse_time
            log("exchangeend %s, %s", aim_act.receiveEndTime - self.curTime, aim_act.endTime - self.curTime)
            self.count_timer = self.timerTable:Append(function()
                self.curTime = self.curTime + 1
                if self.curTime >= aim_act.endTime then
                    if self.refresh_ex_show == false then
                        self.uiElemsBinder.timeTxt.text = self:GetActEndTimeDesc()
                        self.christmasModel:xmasMainPageInfo(self.activity_id)
                    end
                    self.refresh_ex_show = true
                end
                if self.curTime >= aim_act.receiveEndTime then
                    self.is_activity_end = true
                    self:StopCountTimer()
                    self:ShowActEndNotice()
                end
            end,1,-1)
        end
    end
end

function M:ShowActEndNotice()
    if UIHelper.IsViewShow(UIViewDef.ActivityChristmasBattle) then
        UIHelper.HideView(UIViewDef.ActivityChristmasBattle)
    end
    
    CommonHelper.ShowTips(i18NStr.ACTIVITY_ARD_END)
    self:Close()
end

function M:StopCountTimer()
    if self.count_timer then
        self.count_timer:Stop()
        self.count_timer = nil
    end
end

function M:RefreshData()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.christmasModel:GetMainPageInfo()
    if data == nil then
        uiElemsBinder.coinNumTxt.text = 0
        uiElemsBinder.leftNumTxt.text = "0/0"
        uiElemsBinder.floorNumTxt.text = 1
        return
    end
    
    uiElemsBinder.coinNumTxt.text = data.fukaseCoins
    uiElemsBinder.leftNumTxt.text = string.format("%s/%s", data.rollDiceLeftTimes, data.rollDiceTotalTimes)
    uiElemsBinder.floorNumTxt.text = data.floor
    uiElemsBinder.taskReddot:SetActive(data.taskRedPoint)
    uiElemsBinder.exchangeReddot:SetActive(data.shopRedPoint)
    uiElemsBinder.battleReddot:SetActive(data.oprRedPoint)
    
    local is_show_shop_reddot = self.christmasModel:GetShopEntryReddot()
    if is_show_shop_reddot ~= nil then
        uiElemsBinder.exchangeReddot:SetActive(is_show_shop_reddot)
    end
end

function M:OnActivityList(data, req_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local data = activityModel:GetActivityData(EnumDefine.ActivityType.Xmas)
    if data then
        self.activity_data = data
        self:StartCountDown()
    else
        self:ShowActEndNotice()
    end
end

function M:OnXmasMainPageInfo(data, req_data)
    self:RefreshData()
    self:ShowWelcomeMsg()
    --是否有开局剧情
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    for _, idx in ipairs(mainpage_info.unTriggerStories) do
        if idx == 1 then
            self.show_welcom_msg = nil
            UIHelper.ShowView(UIViewDef.ActivityChristmasStory, self.activity_data, 1)
            break
        end
    end
    local res_name = "christmas22_img_main01"
    --通过后换成礼物房
    if mainpage_info.unTriggerStories == nil or #mainpage_info.unTriggerStories <= 0 then
        res_name = "christmas22_img_main02"
    end
    self.uiElemsBinder.bgImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivityChristmas, res_name)
end

function M:OnXmasFukaseCoinGainConfig(data, req_data)
    local params = {}
    for _, info in ipairs(data) do
        local offset = 0
        if info.playerCount == 3 then
            offset = 8
        end
        local idx = (info.rank - 1) * 2 + info.round - 1 + offset
        params[idx + 1] = info.count
    end
    local tips = LuaUtil.StringFormat2(i18NStr.AC_CHRISTMAS_COIN_TIPS, params)
    self.uiElemsBinder.coinTipsTxt.text = tips
end

function M:OnCMDRefreshCurrency()
    local mainpage_info = self.christmasModel:GetMainPageInfo()
    local num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNumDir(EnumDefine.ItemID.FukaseCoin)
    if mainpage_info ~= nil then
        if num ~= nil then
            mainpage_info.fukaseCoins = num
        end
        self.uiElemsBinder.coinNumTxt.text = mainpage_info.fukaseCoins
    end
end

function M:OnActivityRoleClick()
    
end

function M:OnCMDActivityTaskFinish()
    self.christmasModel:xmasMainPageInfo(self.activity_data.activityId)
end

function M:OnUpdateShopReddot()
    self:RefreshData()
end

function M:OnTournamentOfficeClose()
    self:PlayActMusic()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder, self.uiResLoaderCmptCache)
    uiElemsBinder.getTips.text = i18NStr.AC_CHRISTMAS_COIN_GET_TIPS
end
return M
