--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase     = require "Modules/UIView/UIViewBase"
local MixSelectChips = require "UIView/Common/MixSelectChips"
local M              = class(UIViewBase)

local stateColors = {
 
    [1] = Color.New(1,1,1),
    [2] = Color.New(1,1,1),
}

local config_left = {
    {
        name = "ai_study_academy_pk_data_all",
        key = "games",
    },
    {
        name = "ai_study_academy_pk_data_win",
        key = "victories",
    },
    {
        name = "ai_study_academy_pk_data_tie",
        key = "draws",
    },
    {
        name = "ai_study_academy_pk_data_winpercent",
        key = "victoryRate",
    },
    {
        name = "ai_study_academy_pk_data_averagetime",
        key = "averageTime",
        append ="s"
    }
}

local config_right = {
    {
        name = "ai_study_academy_pk_data_sumquestions",
        key = "questions",
    },
    {
        name = "ai_study_academy_pk_data_rightanswer",
        key = "rightTimes",
    },
    {
        name = "ai_study_academy_pk_data_firstright",
        key = "firstRightTimes",
    },
    {
        name = "ai_study_academy_pk_data_rightpercent",
        key = "qaRate",
    },
    {
        name = "ai_study_academy_pk_data_firstrightpercent",
        key = "firstRate"
    }
}

local FormatePercentNum = function (num)
    if num == 0 then
        return "0"
    end
    return string.format("%.2f", num)    
end


function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder             = self.uiElemsBinder
    local chip                      = MixSelectChips.new(uiElemsBinder.chips,{1,2,3},stateColors,self.OnChipSelect,1,self)
    self.uiResLoaderCmptCache       = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel          = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    chip:SetSingleSelect(false) --非单选
    chip:SetLeastOne(true)      --至少选一个
    chip:SetMappingTb({2,3,6})
    self.chip_cmp = chip
end

function M:OnShow()
    local selected = self.chip_cmp:GetSelectMappingVals()
    self.mahjongStudyModel:mjPracticeBattleUserStats(selected)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.mjPracticeBattleUserStats,self.OnMjPracticeBattleUserStats)
end


--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:OnChipSelect(idx,flag)
    local selected = self.chip_cmp:GetSelectMappingVals()
    self.mahjongStudyModel:mjPracticeBattleUserStats(selected)
end

function M:OnClickOk()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:RefreshData(data)
    local uiElemsBinder = self.uiElemsBinder
    local calc_data = {}
    calc_data.games           = data.games
    calc_data.victories       = data.victories
    calc_data.draws           = data.draws
    local cal_games = data.games <= 0 and 1 or data.games
    local cal_questions = data.questions <= 0 and 1 or data.questions
    calc_data.victoryRate     = string.format("%s",math.floor((data.victories / cal_games)* 100)).."%"
    calc_data.averageTime     = FormatePercentNum(data.totalTime / cal_questions)
    calc_data.questions       = data.questions
    calc_data.rightTimes      = data.rightTimes
    calc_data.firstRightTimes = data.firstRightTimes
    calc_data.qaRate          = string.format("%s",math.floor((data.rightTimes / cal_questions)  * 100)).."%"
    calc_data.firstRate       = string.format("%s",math.floor((data.firstRightTimes / cal_questions)* 100)).."%"

    for k, go in ipairs(uiElemsBinder.lefts or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local cfg = config_left[k]
        ele.name.text = i18NStr[cfg.name]
        if cfg.append then
            ele.val.text = calc_data[cfg.key]..cfg.append
        else
            ele.val.text = calc_data[cfg.key]
        end
    end

    for k, go in ipairs(uiElemsBinder.rights or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local cfg = config_right[k]
        ele.name.text = i18NStr[cfg.name]
        if cfg.append then
            ele.val.text = calc_data[cfg.key]..cfg.append
        else
            ele.val.text = calc_data[cfg.key]
        end
    end
end

function M:OnMjPracticeBattleUserStats(data,req_data)
    self:RefreshData(data)    
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   LocalizationUtil.UpdateUILanguage(uiElemsBinder)
   local names = {i18NStr.ai_study_academy_pk_element_shortcut_2,i18NStr.ai_study_academy_pk_element_shortcut_3,i18NStr.ai_study_academy_pk_element_shortcut_6}
   for k, go in pairs(uiElemsBinder.chips or {}) do
      local ele = CommonHelper.GetUIElemBinder(go)
      ele.name.text = names[k]
   end
end

return M
