--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/1/5 12:15:27
    Comment: 簽到活動
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local day_colors = {
    [1] = Color.New(106 / 255, 164 / 255, 188 / 255, 1),
    [2] = Color.New(1, 158 / 255, 46 / 255, 1),
    [3] = Color.New(228 / 255, 94 / 255, 62 / 255, 1)
}
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector3.New(0, 0)
local sign_pos = {
    [5] = Vector3.New(-206.7, -107.1, 0),
    [6] = Vector3.New(-18.1, -103.9, 0),
    [7] = Vector3.New(177.2, -99.1, 0),
};
local vip_sign_pos = {
    [5] = Vector3.New(330.8, -44, 0),
    [6] = Vector3.New(529.7, -39.9, 0),
    [7] = Vector3.New(733.7, -34.5, 0),
};
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.day_binders = {}
    for _, dayGo in ipairs(uiElemsBinder.day_list) do
        self.day_binders[_] = CommonHelper.GetUIElemBinder(dayGo)
        UITools.AddSelfButtonClick(self, self.day_binders[_].btn, self.OnClickDay, _)
    end
    self.award_binders = {}
    for _, awardGo in ipairs(uiElemsBinder.award_list) do
        self.award_binders[_] = CommonHelper.GetUIElemBinder(awardGo)
        UITools.AddSelfButtonClick(self, self.award_binders[_].btn, self.OnClickAward, _)
    end

    self.isVip = false;
    self.vipBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.dayVip);
    UITools.AddSelfClickHandle(self, self.vipBinder.go, self.OnClickVipDay)
end

function M:RefreshDaysLayout( ... )
    if self.sign_progress_data.isVip == true then
        self.isVip = true;
    else
        self.isVip = false;
    end
    --[[local pos = vip_sign_pos;
    for i=5,7 do
        local tran = self.uiElemsBinder.day_list[i].transform;
        tran.localPosition = pos[i];
    end]]
    self.uiElemsBinder.dayVip:SetActive(true);
    self.vipBinder.go:SetActive(false);
    local isGetVipReward = false
    if self.isVip == true then
        if self.sign_progress_data.vipStatus == EnumDefine.TaskStatus.Received then
            --已经签到过了
            self.vipBinder.mask:SetActive(true)
            isGetVipReward = true
            --self.vipBinder.select:SetActive(false)
            --self.vipBinder.normal:SetActive(true)
        elseif self.sign_progress_data.vipStatus == EnumDefine.TaskStatus.Lock then
            --Lock
            self.vipBinder.mask:SetActive(false)
            --self.vipBinder.select:SetActive(false)
            --self.vipBinder.normal:SetActive(true)
        else
            --可以签到
            self.vipBinder.mask:SetActive(false)
            --self.vipBinder.select:SetActive(true)
            --self.vipBinder.normal:SetActive(false)
        end
         self.vipBinder.go:SetActive(false);
         self.vipBinder.tipsTxt2Rect.sizeDelta = cache_vec2:Set(558.1, 80.7)
    else
        self.vipBinder.mask:SetActive(false)
        --self.vipBinder.select:SetActive(true)
        --self.vipBinder.normal:SetActive(false)
        self.vipBinder.go:SetActive(true);
        self.vipBinder.tipsTxt2Rect.sizeDelta = cache_vec2:Set(351.23, 80.7)
    end
    if self.activity_data.signActivityList[1].vipAwardList ~= nil then
        local award = self.activity_data.signActivityList[1].vipAwardList[1];
        local item_cfg = Configuration.item_config[award.itemId]
        self.vipBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        self.vipBinder.icon:SetNativeSize()
        --[[local lan = LocalizationUtil.GetLanguage()
        if lan == LanguageType.English then
            self.vipBinder.nameTxt.text = award.count.." ".. item_cfg.name
        else
            self.vipBinder.nameTxt.text = item_cfg.name.."*".. award.count;
        end
        self.vipBinder.numTxt.text = "";]]
    end
    local remainLeftNum = 0
    if self.isVip and self.sign_progress_data and (self.sign_progress_data.repairLeft > 0 or self.sign_progress_data.showRepairLeft > 0) then
        if self.sign_progress_data.repairLeft > 0 then
            remainLeftNum = self.sign_progress_data.repairLeft
        elseif self.sign_progress_data.showRepairLeft and self.sign_progress_data.showRepairLeft > 0 then
            remainLeftNum = self.sign_progress_data.showRepairLeft
        end
    end
    self.uiElemsBinder.tipsTxt.text = self.isVip and string.format(i18NStr.sign_text_VIP_subscribe,remainLeftNum) or i18NStr.sign_text_VIP_backdate
    self.uiElemsBinder.tipsTxt2.text = isGetVipReward and i18NStr.sign_text_VIP_got or i18NStr.sign_text_VIP_get
end

function M:OnShow(activity_data)
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type ActivityModel
    self.activityModel = activityModel
    self.activity_data = activity_data

    --打开的时候检测每日签到是否可以签到
    if activityModel.is_nextday_popup then
        activityModel:receiveSignAward(activityModel.nextday_sign_activityId, nil, EnumDefine.AwardType.All)
        activityModel.is_nextday_popup = false
    elseif activityModel.loginSignActivityId then
        activityModel:receiveSignAward(activityModel.loginSignActivityId, nil, EnumDefine.AwardType.All)
    end
    activityModel.loginSignActivityId = false
    activityModel:userSignProgress(activity_data.activityId)
    CommonHelper.GameFlowLog("activity_qiandao_display")
end

function M:OnRefresh(activity_data)

end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.userSignProgress, self.OnUserSignProgress)
    Event.AddSelfListener(self, NetEvt.signIn, self.OnSignIn)
    Event.AddSelfListener(self, NetEvt.receiveSignAward, self.OnReceiveSignAward)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.sign_progress_data = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickVipDay( ... )
    if self.sign_progress_data.vipStatus == EnumDefine.TaskStatus.Received then
        CommonHelper.ShowTips(i18NStr.VIP_REWARD_COLLECTED);
    else
        UIHelper.ShowView(UIViewDef.SpecialPack, false,EnumDefine.SpecialPackType.VipPay);
        UIHelper.HideView(UIViewDef.Activity);
    end
end

function M:OnClickDay(go, idx)
    local sign_progress_data = self.sign_progress_data
    if sign_progress_data == nil then
        return
    end
    local status = sign_progress_data.signStatusList[idx]
    --可以补签
    local can_repair = self:CheckDayCanReair(idx)
    if can_repair then
        self:TryRepair(idx)
        return 
    end
    
    if status == EnumDefine.TaskStatus.Received or status == EnumDefine.TaskStatus.Lock then
        --显示奖励信息
        local sign_activity_data = self.activity_data.signActivityList[1]
        local award = sign_activity_data.signAwardList[idx]
        if award ~= nil then
            CommonHelper.ShowNewItemTips(award.itemId,go.transform.position,nil,nil,EnumDefine.UserClickFromType.Sign)
        end
        return
    end

    if status == EnumDefine.TaskStatus.Finish then
        --直接领奖
        self.activityModel:receiveSignAward(self.activity_data.activityId, idx, EnumDefine.AwardType.Daily)
        return
    end
    if status == EnumDefine.TaskStatus.Todo then
        self.activityModel:signIn(self.activity_data.activityId, idx)
        return
    end
end
function M:OnClickAward(go, idx)
    local sign_progress_data = self.sign_progress_data
    local status = sign_progress_data.persistentStatusList[idx]
    if status == EnumDefine.TaskStatus.Lock or status == EnumDefine.TaskStatus.Received or status == EnumDefine.TaskStatus.Todo then
        local persistentAwardList = self.activity_data.signActivityList[1].persistentAwardList
        local persistent_awrad = persistentAwardList[idx]
        local award = persistent_awrad.awardList[1]
        if award.category == EnumDefine.Category.Item then
            CommonHelper.ShowNewItemTips(award.itemId,go.transform.position,nil,nil,EnumDefine.UserClickFromType.Sign)
        end
        return
    end
    self.activityModel:receiveSignAward(self.activity_data.activityId, idx, EnumDefine.AwardType.Persistent)
end

--补签
function M:TryRepair(idx)
    CommonHelper.GameFlowLog("activity_qiandao_buqian_icon_click")
    if self.sign_progress_data == nil then
        return
    end
    local has_vip = self.sign_progress_data.isVip
    if has_vip then
        local less_count = self.sign_progress_data.repairLeft
        if less_count <= 0 then
            CommonHelper.GameFlowLog("activity_qiandao_buqian_fail_display")
            CommonHelper.ShowTips(i18NStr.error_code_713)
        else
            local tip = string.format(i18NStr.sign_backdate_tips_use,less_count)
            UIHelper.ShowView(UIViewDef.CommonConfirm, tip, function()
                self.activityModel:signIn(self.activity_data.activityId, idx,true)
                 CommonHelper.GameFlowLog("activity_qiandao_buqian_use_click")
            end,nil,nil,nil,nil,false,false,i18NStr.sign_backdate_title)
        end
    else
        local tip = i18NStr.sign_backdate_tips_vip
        UIHelper.ShowView(UIViewDef.CommonConfirm, tip, function()
            CommonHelper.GameFlowLog("activity_qiandao_buqian_go_click")
            UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.VipPay)
            UIHelper.HideView(UIViewDef.Activity)
        end,nil,nil,i18NStr.TASK_STATUS_GOTO,nil,false,false,i18NStr.sign_backdate_title)
    end
end

--判断今天是否可以签到
function M:CheckDayCanReair(day)
    --剩余的补签次数
    if self.sign_progress_data == nil or day == nil then
        return false
    end
    if self.sign_progress_data.repairLeft > 0 then
        local finnal_sign_day = 0
        for idx,v in ipairs(self.sign_progress_data.signStatusList or {}) do
            if v == EnumDefine.TaskStatus.Received then
                finnal_sign_day = idx
            end
        end
        return finnal_sign_day + self.sign_progress_data.repairLeft >= day and day > finnal_sign_day
    end
    return false
end

function M:CheckThatDayShowReair(day)
    --正常天的
    local time_start = 1691352000
    local circle = 7 * 24 * 3600  -- 一个周期的时间
    --一个周期的时间
    local cur_time = CommonHelper.GetCurrSrvTime() 
    local num = math.floor((cur_time - time_start) / circle)
    local nature_day = math.ceil(((cur_time - time_start) - circle * num) / (24 * 3600))

    --最后一天的签到
    local finnal_sign_day = 0
    for idx,v in ipairs(self.sign_progress_data.signStatusList or {}) do
        if v == EnumDefine.TaskStatus.Received then
            finnal_sign_day = idx
        end
    end

    if finnal_sign_day < nature_day then
        --自然天大于最后一天签到
        return finnal_sign_day + 1 == day
    end
    return false
end

function M:UpdateDays()
    local uiElemsBinder = self.uiElemsBinder
    local sign_progress_data = self.sign_progress_data
    local sign_activity_data = self.activity_data.signActivityList[1]

    for i = 1, 7 do
        uiElemsBinder.day_list[i].gameObject:SetActive(true)
        local elemsBinder = self.day_binders[i]
        local award = sign_activity_data.signAwardList[i]
        if award == nil then
            logError("award is nil %s", i)
            award = {itemId = 10001, count = 10}
        end
        local item_cfg = Configuration.item_config[award.itemId]
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.nameTxt.text = item_cfg.name
        elemsBinder.numTxt.text = award.count
        local status = sign_progress_data.signStatusList[i]
        elemsBinder.repair.gameObject:SetActive(false)
        if status == EnumDefine.TaskStatus.Received then
            --已经签到过了
            elemsBinder.normal:SetActive(true)
            elemsBinder.mask:SetActive(true)
            elemsBinder.select:SetActive(false)
            --elemsBinder.nameTxt.color = day_colors[1]
        elseif status == EnumDefine.TaskStatus.Lock then
            --Lock
            elemsBinder.mask:SetActive(false)
            elemsBinder.select:SetActive(false)
            elemsBinder.normal:SetActive(true)
            --elemsBinder.nameTxt.color = day_colors[1]
            --补签标识
            local can_rep = self:CheckDayCanReair(i)
            elemsBinder.repair.gameObject:SetActive(can_rep)
        else
            --可以签到
            elemsBinder.normal:SetActive(false)
            elemsBinder.mask:SetActive(false)
            elemsBinder.select:SetActive(true)
            --elemsBinder.nameTxt.color = day_colors[2]
        end
    end
end


function M:UpdateAwards()
    local uiElemsBinder = self.uiElemsBinder

    local sign_progress_data = self.sign_progress_data
    local persistentAwardList = self.activity_data.signActivityList[1].persistentAwardList
    for i = 1, 3 do

        local elemsBinder = self.award_binders[i]
        
        local status = sign_progress_data.persistentStatusList[i]
        local persistent_awrad = persistentAwardList[i]
        local award = persistent_awrad.awardList[1]
        elemsBinder.numBg:SetActive(false)
        
        if award.category == EnumDefine.Category.Item then
            local item_cfg = Configuration.item_config[award.itemId]
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.nameTxt.text = item_cfg.name
            if not CommonHelper.IsEquip(elemsBinder.type) then
                elemsBinder.numBg:SetActive(false)
            end
            if item_cfg.type == EnumDefine.ItemType.Tablecloth then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
            elseif item_cfg.type == EnumDefine.ItemType.SpecialEffect or item_cfg.type == EnumDefine.ItemType.LiZhiEffect then
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
            else
                elemsBinder.icon.transform.localScale = cache_vec3:Set(0.6, 0.6, 0.6)
            end
        elseif award.category == EnumDefine.Category.Skin then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Skin, award.itemId)
            elemsBinder.nameTxt.text = i18NStr["skin_name_" .. award.itemId]
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
        elseif award.category == EnumDefine.Category.Emotion then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadSprite(EResType.Icon_Emoji, award.itemId)
            elemsBinder.nameTxt.text = i18NStr["emotion_name_" ..award.itemId]
            elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
        end
        elemsBinder.icon:SetNativeSize()
        
        --elemsBinder.dayTxt.text = string.format(i18NStr.ACTIVITY_SIGN_DAY, persistent_awrad.days)
        elemsBinder.numTxt.text = award.count
        if status == EnumDefine.TaskStatus.Received then
            elemsBinder.mask:SetActive(true)
            --elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySign, "7day_btn_hffg")
            --elemsBinder.numBgNormal.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySign, "7day_bar_tianshu03")
        elseif status == EnumDefine.TaskStatus.Finish then
            elemsBinder.mask:SetActive(false)
            --elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySign, "7day_btn_dailingqu01")
            --elemsBinder.numBgNormal.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySign, "7day_bar_tianshu01")
        else
            elemsBinder.mask:SetActive(false)
            --elemsBinder.bg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySign, "7day_btn_hffg")
            --elemsBinder.numBgNormal.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySign, "7day_bar_tianshu02")
        end
        --elemsBinder.bg:SetNativeSize()
        --奖励加载完了，再显示出来，以免网络延迟的时候表现很奇怪     
        self.uiElemsBinder.award_list[i].gameObject:SetActive(true)
    end
    --累积签到
    --uiElemsBinder.signTxt.text = string.format(i18NStr.ACTIVITY_SIGN_COUNT_1, sign_progress_data.persistentDay, persistentAwardList[3].days)
    --服务端先删掉persistentAwardType字段了，现在没有连续签到
    --[[if self.activity_data.signActivity.persistentAwardType == 1 then
        --累积签到
        uiElemsBinder.signTxt.text = string.format(i18NStr.ACTIVITY_SIGN_COUNT_1, sign_progress_data.persistentDay, persistentAwardList[3].days)
    else
        --连续签到
        uiElemsBinder.signTxt.text = string.format(i18NStr.ACTIVITY_SIGN_COUNT, sign_progress_data.persistentDay, persistentAwardList[3].days)
    end]]
    --[[local persistent_awrad = persistentAwardList[1]
    local progress_day = sign_progress_data.persistentDay - persistent_awrad.days
    if progress_day < 0 then
        progress_day = 0
    end
    local left_day = persistentAwardList[3].days - persistent_awrad.days
    uiElemsBinder.progress.fillAmount = progress_day / left_day

    self.uiElemsBinder.bottom.gameObject:SetActive(true)]]
end

function M:OnUserSignProgress(data, req_data)
    self.uiElemsBinder.dayShow:SetActive(true)
    self.sign_progress_data = data
    self:UpdateDays()
    self:UpdateAwards()
    self:RefreshDaysLayout();
end

function M:OnSignIn(data, req_data)
    --签到完成后直接领取奖励
    if req_data.isRepair then
        self.activityModel:receiveSignAward(self.activity_data.activityId, nil, EnumDefine.AwardType.All)
    else
        self.activityModel:receiveSignAward(self.activity_data.activityId, req_data.idx, EnumDefine.AwardType.Daily)
    end
end

function M:OnReceiveSignAward(awards, req_data)
    if req_data.awardType == EnumDefine.AwardType.Daily then
        local sign_activity_data = self.activity_data.signActivityList[1]
        local award = sign_activity_data.signAwardList[req_data.stage]
        CommonHelper.ShowReward({[1] = {itemID = award.itemId, num = award.count, category = award.category}}, nil, "7day_title_get")
    elseif req_data.awardType == EnumDefine.AwardType.Persistent or req_data.awardType == EnumDefine.AwardType.Accumulate then
        local sign_activity_data = self.activity_data.signActivityList[1]
        local persistentAwardList = sign_activity_data.persistentAwardList
        local award = persistentAwardList[req_data.stage].awardList[1]
        CommonHelper.ShowReward({[1] = {itemID = award.itemId, num = award.count, category = award.category}},  nil, "7day_title_get")
    end
    if req_data.awardType == EnumDefine.AwardType.All then
        if awards ~= nil then
            local vipReward = {}
            local normalReward = {}
            for i,v in pairs(awards) do
                if v.isVip then
                    table.insert(vipReward,v)
                else
                    table.insert(normalReward,v)
                end
            end
            if #vipReward > 0 then
                CommonHelper.ShowReward(normalReward, function()
                    local timerTable = TimerTable.new()
                    timerTable:Append(function()
                        UIHelper.ShowView(UIViewDef.VIPRewardAnimator,vipReward)
                    end,0.1,1)
                end, "7day_title_get")
            else
                CommonHelper.ShowReward(normalReward, nil, "7day_title_get")
            end
        else
            --兼容服务器未更新的
            local activity_data = self.activityModel:GetActivityData(EnumDefine.ActivityType.Sing)
            if activity_data ~= nil then
                local sign_activity_data = activity_data.signActivityList[1]
                local signResult = sign_activity_data.signResult
                local awards = {}

                for stage, status in ipairs(signResult.signStatusList) do
                    if status ==  EnumDefine.TaskStatus.Finish or status ==  EnumDefine.TaskStatus.Todo  then
                        local award = sign_activity_data.signAwardList[stage]
                        ItemHelper.MergeAward(awards, award, false)
                        break
                    end
                end

                for stage, status in ipairs(signResult.persistentStatusList) do
                    if status ==  EnumDefine.TaskStatus.Finish then
                        local award = sign_activity_data.persistentAwardList[stage].awardList[1]
                        ItemHelper.MergeAward(awards, award, false)
                        break
                    end
                end
                CommonHelper.ShowReward(awards, nil, "7day_title_get")
            end
        end
    end
    --重新刷新下进度
    self.activityModel:userSignProgress(self.activity_data.activityId)
    self.activityModel:activityList();
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.adTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.SIGN_REFRESH_TIME_TIP)
    
    for _, ele in ipairs( self.day_binders or {}) do
        LocalizationUtil.UpdateUILanguage(ele)
    end

end

return M
