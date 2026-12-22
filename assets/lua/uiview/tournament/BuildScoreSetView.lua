--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/9/1 16:11:03
    Comment: 自建赛 分数基础设置
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local min_score = -500000
local max_score = 1000000

local selectColor = Color.New(1,1,1,1)
local normalColor = Color.New(52 / 255,116 / 255,159 / 255,1)

function M:ctor()
end

local get_backpoint_input_val = function (cur_val)
    --100的倍数
    local step = math.max(math.floor(cur_val / 100),-5000)
    local res = LuaUtil.NumToStr(math.min(1000000,step * 100))
    return tonumber(res)
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    local user_binders = {}
    local score_binders = {}
    self.user_binders = user_binders
    self.score_binders = score_binders
    for i = 1, 4 do
        local userGo = uiElemsBinder.user_list[i]
        local scoreGo = uiElemsBinder.score_list[i]
        user_binders[i] = CommonHelper.GetUIElemBinder(userGo)
        score_binders[i] = CommonHelper.GetUIElemBinder(scoreGo)
    end

    for _, binder in ipairs(self.score_binders) do
        binder.inputHanlder.luaFunc = function ()
            local input_str = binder.scoreInput.text
            local val = tonumber(input_str) or 0
            local cal_val = get_backpoint_input_val(val)
            binder.scoreInput.text = cal_val
            binder.error_img:SetActive(false)
            binder.inputText.color = normalColor
        end
        UITools.AddSelfPointHandle(self, binder.itemGo, function()
            binder.error_img.transform:SetSiblingIndex(1)
            binder.error_img:SetActive(true)
            binder.inputText.color = selectColor
        end)
    end
end

function M:OnShow(user_list, init_score, ok_cb_fun)
    self.ok_cb_fun = ok_cb_fun
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    --self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    if init_score == nil then
        init_score = {}
    end
    local count = #user_list
    self.user_list = user_list
    self.user_scores = {}
    for i = 1, count do
        local user_binder = self.user_binders[i]
        local score_binder = self.score_binders[i]
        user_binder.roleName.text = user_list[i].nickname
        user_binder.deleteBtn.gameObject:SetActive(false)
        if init_score[i] ~= nil then
            self.user_scores[i] = init_score[i]
            score_binder.scoreInput.text = init_score[i]
        else
            self.user_scores[i] = cur_enter_build_data.matchInfo.initialPoints
            score_binder.scoreInput.text = cur_enter_build_data.matchInfo.initialPoints
        end
        
        --score_binder.error_tips.gameObject:SetActive(false)
        --score_binder.error_img:SetActive(false)
        
    end
    for i = count + 1, 4 do
        uiElemsBinder.user_list[i]:SetActive(false)
        uiElemsBinder.score_list[i]:SetActive(false)
    end
end

local function ShowInputTips(binder, is_error, idx)
    binder.error_tips.gameObject:SetActive(is_error)
    if is_error then
        binder.error_tips.text = i18NStr["BUILD_SCORE_ERROR_TIPS" .. idx]
    end
    --binder.tips.gameObject:SetActive(not is_error)
    binder.error_img:SetActive(is_error)
end

local function CheckInputWithErr(input, min, max, error_cb, multiple_num)
    local str = input.text
    if str == "" then
        if error_cb ~= nil then
            error_cb(true)
        end
        return false
    end

    local num = tonumber(str)
    if num == nil then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end
    if num < min then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end

    if num > max then
        if error_cb ~= nil then
            error_cb()
        end
        return false
    end
    if multiple_num ~= nil then
        if num % multiple_num ~= 0 then
            if error_cb ~= nil then
                error_cb()
            end
            return false
        end
    end

    return true, num
end

function M:InitInputComp(binder)
    csharp.AnimEventTrigger.GetOrAdd(binder.scoreInput.gameObject).luaFunc = function()
        ShowInputTips(binder, false)
        local ok, num = CheckInputWithErr(binder.scoreInput, min_score, max_score, function(is_empty)
            if is_empty then
                ShowInputTips(binder, true, 1)
            else
                ShowInputTips(binder, true, 2)
            end
            
        end, 100)
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        --不能大于返点数
        if num ~= nil then
 
                --如果有击飞只能输入0以上的分数
                if cur_enter_build_data.matchInfo.isKnock then
                    if num < 0 then
                        ShowInputTips(binder, true, 4)
                    end
                end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfButtonClick(self, uiElemsBinder.okBtn, self.OnClickOk)

    --[[for _, binder in ipairs(self.score_binders) do
        self:InitInputComp(binder)
    end]]

    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local is_invalid = false
    local jifei_tip = false
    local scores = {}
    --for idx, binder in ipairs(self.score_binders) do
    for idx = 1, # self.user_list do
        local binder = self.score_binders[idx]
        if binder  then
            local score = tonumber(binder.scoreInput.text)
            scores[idx] = score
            if score == nil then
                is_invalid = true
                break
            else
                if score < min_score or score > max_score then
                    is_invalid = true
                    break
                end
                if cur_enter_build_data.matchInfo.isKnock and score < 0  then
                    is_invalid = true
                    jifei_tip = true
                    break
                end
                if score % 100 ~= 0 then
                    is_invalid = true
                    break
                end
            end
        end
    end
    if is_invalid then
        if jifei_tip then
            CommonHelper.ShowTips(i18NStr.BUILD_SET_PT_ERROR_1)
        end
        return
    end

    if self.ok_cb_fun ~= nil then
        self.ok_cb_fun(scores)
    end
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    for idx, binder in ipairs(self.score_binders) do
        LocalizationUtil.UpdateUILanguage(binder)
    end
    uiElemsBinder.summitTip.text = i18NStr.TOP_SUMMIT_TIP
end

return M
