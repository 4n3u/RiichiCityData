local PageBase = require "UIView/Tournament/PageBase"
local SetItem = require "UIView/Tournament/SetItem"
local M = class(PageBase)
local stage_unlimit_idx = 1

local function StageIdxToStageNum(idx)
    if idx == stage_unlimit_idx - 1 then
        return 0
    end
    return idx + 10
end

local function StageIdxToStageNum2(idx)
    if idx == stage_unlimit_idx - 1 then
        return 0
    end
    local maxLv = idx + 10
    if maxLv == 21 then -- 天下一番上限特指无上限段位
        return 0
    end
    return idx + 10
end

local function StageNumToIdx(num)
    if num == 0 then
        return stage_unlimit_idx - 1
    end
    return num - 10
end

function M:Init()

    self.select_end_date = nil
    self.select_start_date = nil
    --比赛类型
    self.sontest_set = nil
    --参赛段位
    self.stage_set = nil
    --配对规则
    self.pairing_set = nil
    --赛事名称
    self.name_set = nil
    --赛事简介
    self.des_set = nil
    --赛事日期
    self.date_set = nil
    --列表公开
    self.public_set = nil
    --进入条件
    self.enter_set = nil
    
    --密码缓存
    self.password = nil
end

function M:GetStateOptions(from,to)
    local list = {}
    for i = from, to do
        local name = ""
        if i == stage_unlimit_idx then
            name = i18NStr.TOURNAMENT_CREATE_STAGE_NONE
        else
            name = i18NStr["STAGE_NAME_" .. (i + 9)]
        end

        table.insert(list,name)
    end
    return list
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    --比赛类型
    self.sontest_set = SetItem.new(elemsBinder.setItem,self)
    self.sontest_set:SetTip(i18NStr.START_MODE_TIP)
    self.sontest_set:SetTabValDef({0,1,2})
    self.sontest_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_PLAY_MODE_1,i18NStr.TOURNAMENT_CREATE_PLAY_MODE_2,i18NStr.TOURNAMENT_CREATE_PLAY_MODE_3})
    self.sontest_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME4)
    self.sontest_set:BindTabChangeCall(function (idx,elemsBinder)
        if idx == 2 or idx == 3 then
            self.stage_set:SetActive(false)
        else
            self.stage_set:SetActive(true)
        end
    end)

    --参赛段位
    self.stage_set = SetItem.new(elemsBinder.setItem2,self)
    local start_ops = self:GetStateOptions(1,12)
    local end_ops = self:GetStateOptions(1,11)
    self.stage_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME9)
    self.stage_set:SetStartOptions(start_ops)
    self.stage_set:SetEndOptions(end_ops)

    --配对规则
    self.pairing_set = SetItem.new(elemsBinder.setItem3,self)
    self.pairing_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME7)
    self.pairing_set:SetTabValDef({1,2})
    self.pairing_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_MATCH_RULE_2,i18NStr.TOURNAMENT_CREATE_MATCH_RULE_1})
    --赛事名称
    self.name_set = SetItem.new(elemsBinder.setItem4,self)
    self.name_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME1)
    self.name_set:SetPlaceHolder(i18NStr.TOURNAMENT_CREATE_NAME_PLACEHOLDER)
    --赛事简介
    self.des_set = SetItem.new(elemsBinder.setItem5,self)
    self.des_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME3)
    self.des_set:SetPlaceHolder(i18NStr.TOURNAMENT_CREATE_DES_PLACEHOLDER)
    --赛事日期
    self.date_set = SetItem.new(elemsBinder.setItem6,self)
    self.date_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME2)
    self.date_set:SetTimeTxt(i18NStr.TOURNAMENT_CREATE_START_TIME_PLACEHOLDER)

    --公开设置
    self.public_set = SetItem.new(elemsBinder.setItem7,self)
    self.public_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME5)
    self.public_set:SetTip(i18NStr.MATCHOPEN_TIP)
    self.public_set:SetTabValDef({true,false})
    self.public_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_PUBLIC,i18NStr.TOURNAMENT_CREATE_PRIVATE})
    --进入条件
    self.enter_set = SetItem.new(elemsBinder.setItem8,self)
    self.enter_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME6)
    self.enter_set:SetTabValDef({EnumDefine.MatchEnterRulesType.None,EnumDefine.MatchEnterRulesType.Password})
    self.enter_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_ENTER_RULE_1,i18NStr.TOURNAMENT_CREATE_ENTER_RULE_3})
    self.enter_set:SetPlaceHolder(i18NStr.TOURNAMENT_CREATE_DES_PASSWORD_INPUT)
    self.enter_set:BindTabChangeCall(function(idx,elemsBinder)
        if idx == 2 then
            elemsBinder.inputNode:SetActive(true)
        else
            elemsBinder.inputNode:SetActive(false)
        end
        self:RefreshLayout()
    end)
end


function M:SetSettings(data,ignore_base_info)

    self:SetPlayerCount(data.playerCount)
    self:SetModeDef(data.GameMode)
    self.sontest_set:SetSelectTabByVal(data.fightType,true)
    if not ignore_base_info then
        local idx = self.sontest_set:GetSelectIdx()
        for i = 1,3 do
            if i == idx then
                self.sontest_set:SetTabActive(i,true)
            else
                self.sontest_set:SetTabActive(i,false)
            end
        end
end
    self.pairing_set:SetSelectTabByVal(data.matchRulesType)
    self.public_set:SetSelectTabByVal(data.isPublic,true)
    self.enter_set:SetSelectTabByVal(data.enterRulesType,true)
    local idx = StageNumToIdx(data.lowStageRank)
    local idx2 = StageNumToIdx(data.highStageRank)
    self.stage_set:SetStartDropDownVal(idx)
    self.stage_set:SetEndDropDownVal(idx2)
    
    --是否忽略基础信息
    if not ignore_base_info then
        self.name_set:SetInputVal(data.name)
        self.des_set:SetInputVal(data.briefIntroduction.." ")
        self.select_end_date = os.date("*t",data.endTime) 
        self.select_start_date = os.date("*t",data.startTime)
        local start_time_str = DateUtil.FormatServerTime(data.startTime)
        local end_time_str = DateUtil.FormatServerTime(data.endTime)
        local show_str = string.format("%s~%s",start_time_str,end_time_str)
        self.date_set:SetTimeTxt(show_str)
        --缓存密码
        self.password = data.enterPassWord
        self.enter_set:SetInputVal(data.enterPassWord)          
    end
end

function M:GetSettings(data)

    local mtype = self.sontest_set:GetSelectTabVal()
    local name = self.name_set:GetInputVal()
    local des = self.des_set:GetInputVal()
    local pairing = self.pairing_set:GetSelectTabVal()
    local enter = self.enter_set:GetSelectTabVal()
    local start_val = self.stage_set:GetStartDropDownVal()
    local end_val = self.stage_set:GetEndDropDownVal()
    local lowStageRank = StageIdxToStageNum(start_val)
    local highStageRank = StageIdxToStageNum2(end_val)
    local is_public = self.public_set:GetSelectTabVal()

    --数据验证阶段初步
    if name == "" then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_NAME_ERR)
        return false
    end    

    --描述
    if des ~= nil and utf8.len(des) > 500 then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DES_ERR)
        return false
    end

    --段位是否合法
    if lowStageRank ~= 0 and highStageRank ~= 0 then
        if lowStageRank > highStageRank then
            CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_STAGE_ERR)
            return false
        end
    end

    if self.select_end_date == nil  or self.select_start_date == nil then
        CommonHelper.ShowTips(i18NStr.TOURNAMENT_CREATE_TIPS_DATE_ERR_1)
        return false
    end

    --赛事类型
    data.fightType = mtype
    --赛事名称
    data.name = name
    --赛事简介
    data.briefIntroduction = des
    -- 开始时间
    data.startTime = os.time(self.select_start_date)
    --结束时间
    data.endTime = os.time(self.select_end_date)

    --是否公开
    data.isPublic = is_public
    --最低段位
    data.lowStageRank = lowStageRank
    --最高段位
    data.highStageRank = highStageRank

    if mtype == 1 or mtype == 2  then
        data.lowStageRank = 0
        data.highStageRank = 0
    end


    --进入条件
    data.enterRulesType = enter
    if enter == EnumDefine.MatchEnterRulesType.Password then
        if self.password and self.password ~= nil and self.password ~= "" then
            local input_pass = self.enter_set:GetInputVal()
            if input_pass == "" or utf8.len(input_pass) < 6 then
                CommonHelper.ShowTips(i18NStr.PASSWORD_INPUT_ERR)
                return false
            end
            data.enterPassWord = input_pass
        else
            local input_pass = self.enter_set:GetInputVal()
            if input_pass == "" or utf8.len(input_pass) < 6 then
                CommonHelper.ShowTips(i18NStr.PASSWORD_INPUT_ERR)
                return false
            end
            data.enterPassWord = input_pass
        end   
    end
    --配对规则
    data.matchRulesType = pairing
    return true
end


function M:SetDisable(flag)
     --比赛类型
     self.sontest_set:SetDisable(flag)
     --参赛段位
     self.stage_set:SetDisable(flag)
     --配对规则
     self.pairing_set:SetDisable(flag)
     --赛事名称
     self.name_set:SetDisable(flag)
     --赛事简介
     self.des_set:SetDisable(flag)
     --赛事日期
     self.date_set:SetDisable(flag)
     --列表公开
     self.public_set:SetDisable(flag)
     --进入条件
     self.enter_set:SetDisable(flag)
end

function M:SelectTime()
    --进入时间选择
    local curTiem = os.time()
    local endTime = curTiem + 30 * 24 * 60 * 60
    if self.select_start_date then
        curTiem = os.time(self.select_start_date)
    end
    if self.select_end_date then
        endTime = os.time(self.select_end_date)
    end
    UIHelper.ShowView(UIViewDef.SelectDateTime,function(start_date,end_date)
        start_date,end_date = self:CheckTime(start_date,end_date)

        self.select_start_date = start_date
        self.select_end_date = end_date
        local start_time = DateUtil.FormatDate(start_date)
        local end_time = DateUtil.FormatDate(end_date)
        local show_str = string.format("%s~%s",start_time,end_time)
        self.date_set:SetTimeTxt(show_str)
    end,curTiem,endTime)
end

function M:CheckTime(start_date,end_date)
    local startTime = os.time(start_date)
    local endTime = os.time(end_date)
    if startTime > endTime then
        return start_date,start_date
    end
    --[[if end_date.year == start_date.year and end_date.month == start_date.month and end_date.day == start_date.day then
        if end_date.hour < start_date.hour then
            return start_date,start_date
        elseif end_date.hour == start_date.hour then
            if end_date.min < start_date.min then
                return start_date,start_date
            end
        end
    end]]
    return start_date,end_date
end


return M


