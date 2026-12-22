--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/8/8 18:54:54
    Comment: 问卷调查活动界面
]]
local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local txt_normal_color = Color.New(52 / 255, 115 / 255, 159 / 255)
local txt_select_color = Color.New(83 / 255, 186 / 255, 238 / 255)
local cache_vec2 = Vector2.New(0, 0)
local cache_vec3 = Vector3.New(0, 0, 0)

local PreconditionCheckType = {
    [1] = "PreconditionCheckIsSelected",
    [2] = "PreconditionCheckIsNotSelected",
    [3] = "PreconditionCheckRegisterTime",
    [4] = "PreconditionCheckShowSpecial",
    [5] = "PreconditionCheckIsSelecteds",
    [6] = "PreconditionCheckMatrixAnySelected",
}

-- 矩阵题(type = 4): option_num 为行数, col_num 为列数, 答案存每行选中的列序号(从1开始, 0 为未选)
local MATRIX_QUESTION_TYPE = 4

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local homePageBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.homePage)
    local questionPageBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.questionPage)
    local thanksPageBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.thanksPage)
    self.homePageBinder = homePageBinder
    self.questionPageBinder = questionPageBinder
    self.thanksPageBinder = thanksPageBinder

    local declareBinder = CommonHelper.GetUIElemBinder(questionPageBinder.declareNode)
    local questionBinder = CommonHelper.GetUIElemBinder(questionPageBinder.questionNode)
    self.declareBinder = declareBinder
    self.questionBinder = questionBinder
    self.role_list_view = SimpleListView.new(self.questionBinder.customRoleListView, self.questionBinder.headItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.isChange = false
    self.question_type = 1
end

-- 派生类重写配置表读取方式
function M:GetQuestionConfig()
    return Configuration.question_config
end

function M:GetQuestionConfigItem(question_idx)
    return self:GetQuestionConfig()[question_idx]
end

function M:IsMatrixQuestion(question_cfg_item)
    return question_cfg_item.type == MATRIX_QUESTION_TYPE
end

function M:CanShowQuestion(question_idx)
    local question_cfg_item = self:GetQuestionConfigItem(question_idx)

    local funcName = PreconditionCheckType[question_cfg_item.precondition_check_type]
    if funcName ~= nil then
        local func = self[funcName]
        if func ~= nil then
            return func(self, question_cfg_item.precondition_check_args)
        end
    end
    return true
end

-- 判断某些选项是否选中
-- index 题目序号
-- selecteds 选项序号
function M:PreconditionCheckIsSelecteds(args)
    local survey_record = self.survey_data[args.index]
    if survey_record ~= nil then
        for i, selected in ipairs(args.selecteds) do
            if survey_record.answer_idxs[selected] then
                return true
            end
        end
    end
    return false
end

-- 矩阵题任意一行选中的列是否在指定选项中
function M:PreconditionCheckMatrixAnySelected(args)
    local record = self.survey_data[args.index]
    if not record or not record.answer_idxs then
        return false
    end
    for _, col in ipairs(record.answer_idxs) do
        for _, selected in ipairs(args.selecteds) do
            if col == selected then
                return true
            end
        end
    end
    return false
end

-- 判断某个选项是否选中
-- index 题目序号
-- selected 选项序号
function M:PreconditionCheckIsSelected(args)
    local survey_record = self.survey_data[args.index]
    return survey_record ~= nil and survey_record.answer_idxs[args.selected]
end

-- 判断某个选项是否未选中
-- index 题目序号
-- selected 选项序号
function M:PreconditionCheckIsNotSelected(args)
    return not self:PreconditionCheckIsSelected(args)
end

-- 判断注册时间
-- isAfter true:>=指定时间 false:<指定时间
-- time 指定时间
function M:PreconditionCheckRegisterTime(args)
    local loginData = GameModules.ModelMgr:GetModel(EModelType.SDK):GetLoginData()
    if loginData == nil then
        return false
    end
    local registerTime = loginData.user.registerAt
    if args.isAfter then
        return registerTime >= args.time
    else
        return registerTime < args.time
    end
end

-- 判断是否显示特殊问题
function M:PreconditionCheckShowSpecial(args)
    return self.activity_data.isShowSpecial == true
end

-- 兼容旧版本把普通选项占位值写入雀士题缓存。
function M:RepairRoleAnswers()
    local changed = false
    for i, cfg in ipairs(self:GetQuestionConfig()) do
        local record = self.survey_data[i]
        if cfg.is_select_role == 1 and record and record.answer_idxs then
            for j = #record.answer_idxs, 1, -1 do
                local id = record.answer_idxs[j]
                if type(id) ~= "number" or id <= 0 then
                    table.remove(record.answer_idxs, j)
                    changed = true
                end
            end
        end
    end
    return changed
end

function M:OnShow(activity_data)
    self.activity_data = activity_data
    self.timerTable = TimerTable.new()

    local data = self:GetSurveyCacheData()
    self.survey_data = data.survey_data
    self.question_idx = data.question_idx
    self.question_max_idx = #self:GetQuestionConfig()

    if self:RepairRoleAnswers() then
        self:SaveSurveyCacheData()
    end

    for i = self.question_idx, self.question_max_idx do
        if self:CanShowQuestion(i) then
            self.question_idx = i
            break
        end
    end

    local uiElemsBinder = self.uiElemsBinder
    if self:IsFinish() then
        uiElemsBinder.homePage:SetActive(false)
        uiElemsBinder.questionPage:SetActive(false)
        uiElemsBinder.thanksPage:SetActive(true)
    else
        self:SwitchToQuestion(false)
        self:UpdateHomePage()
    end
end

-- 派生类重写Key
function M:GetSurveyCacheDataKey()
    local userID = GameModules.ModelMgr:GetModel(EModelType.Player):GetUserID()
    return Configuration.const_config.ActivitySurveyCachePrefix.str_value .. self.activity_data.activityId .. "_" .. userID
end

function M:GetSurveyCacheData()
    local dataJson = csharp.CryptoPrefs.GetString(self:GetSurveyCacheDataKey())
    if dataJson == "" or dataJson == nil then
        return {
            survey_data = {},
            question_idx = 1,
        }
    else
        return Json.decode(dataJson)
    end
end

function M:SaveSurveyCacheData()
    local data = {
        survey_data = self.survey_data,
        question_idx = self.question_idx,
    }
    csharp.CryptoPrefs.SetString(self:GetSurveyCacheDataKey(), Json.encode(data))
end

-- 派生类重写完成判断条件
function M:IsFinish()
    return self.activity_data.is_finish or not self.activity_data.redPoint
end

--订阅事件
function M:OnInitEvent()
    local homePageBinder = self.homePageBinder
    local questionPageBinder = self.questionPageBinder

    UITools.AddSelfButtonClick(self, homePageBinder.goBtn, self.OnClickGo)
    UITools.AddSelfButtonClick(self, self.declareBinder.btnOk, self.OnClickOk)
    UITools.AddSelfButtonClick(self, self.declareBinder.btnNo, self.OnClickNo)
    --UITools.AddSelfButtonClick(self, self.declareBinder.privacyBtn, self.OnClickContent)
    local color = Color.New(0, 210 / 255, 1)
    UITools.AddSelfHypertextClick(self, self.declareBinder.contentTxt, self.OnClickContent, "Privacy Policy", color)
    UITools.AddSelfHypertextClick(self, self.declareBinder.contentTxt, self.OnClickContent, "プライバシーポリシー", color)
    UITools.AddSelfHypertextClick(self, self.declareBinder.contentTxt, self.OnClickContent, "隱私條款", color)
    UITools.AddSelfHypertextClick(self, self.declareBinder.contentTxt, self.OnClickContent, "개인 정보보호 정책", color)
    UITools.AddSelfHypertextClick(self, self.declareBinder.contentTxt, self.OnClickContent, "隐私条款", color)

    local questionBinder = self.questionBinder
    UITools.AddSelfButtonClick(self, questionBinder.btnPre, self.OnClickPre)
    UITools.AddSelfButtonClick(self, questionBinder.btnNext, self.OnClickNext)
    UITools.AddSelfButtonClick(self, questionBinder.btnSubmit, self.OnClickSubmit)
    UITools.AddSelfInputValueChangeHandle(self, questionBinder.inputField.gameObject, self.OnInputValueChange)

    UITools.AddSelfInputValueChangeHandle(self, questionBinder.otherNodeInputField.gameObject, self.OnInputValueChange)

    for i,scrollView in pairs(questionBinder.scrollViewLsit) do
        csharp.UIUtility.AddScrollValueChange(scrollView.gameObject, function()
            local normalized_y = scrollView.verticalNormalizedPosition
            -- log("normalized_y %s", normalized_y)
            -- if normalized_y >= 1 then
            --     questionBinder.downImg:SetActive(true)
            --     questionBinder.upImg:SetActive(true)
            -- end
            if self.is_update_scroll_arrow then
                questionBinder.downImg:SetActive(normalized_y > 0.001)
                questionBinder.upImg:SetActive(normalized_y < 1)
            end
        end)
    end

    self:OverrideInitEvent()
end

-- 派生类重写订阅事件
function M:OverrideInitEvent()
    Event.AddSelfListener(self, NetEvt.surveySubmit, self.OnSubmitSurvey)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.activity_data.is_finish then
        --在刷新一下活动列表
        GameModules.ModelMgr:GetModel(EModelType.Activity):activityList()
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickGo()
    self:SwitchToQuestion(true)
end

function M:OnClickOk()
    self.questionPageBinder.declareNode:SetActive(false)
    self.questionPageBinder.questionNode:SetActive(true)
    self:UpdateQuestion()
    self:SaveSurveyCacheData()
end

function M:OnClickNo()
    self:SwitchToQuestion(false)
end

function M:OnClickContent()
    if LocalizationUtil.GetLanguage() == LanguageType.Japanese then
        CommonHelper.OpenURL("https://www.mahjong-jp.com/privacyPolicy")
    else
        CommonHelper.OpenURL("https://www.mahjong-jp.com/en/privacyPolicy")
    end
end

function M:OnClickPre()
    self.question_idx = self.question_idx - 1
    if not self:CanShowQuestion(self.question_idx)then
        self:OnClickPre()
        return;
    end
    self:UpdateQuestion()
    self:SaveSurveyCacheData()
end

function M:OnClickNext()
    local success, input_str = self:CheckCurQuestionSelect()
    if not success then
        return
    end

    local question_cfg_item = self:GetQuestionConfigItem(self.question_idx)

    if self.isChange and question_cfg_item.clear_cache_on_next then
        for i, v in ipairs(question_cfg_item.clear_cache_on_next) do
            self.survey_data[v] = nil
            self:TrySetSurveyDefaultData(v)
        end
    end

    local survey_record = self.survey_data[self.question_idx]
    survey_record.input_str = input_str
    self.question_idx = self.question_idx + 1
    if not self:CanShowQuestion(self.question_idx) then
        self:TrySetSurveyDefaultData(self.question_idx)
        self:OnClickNext()
        return;
    end
    self:UpdateQuestion()
    self:SaveSurveyCacheData()
end

function M:OnClickSubmit()
    if self:RepairRoleAnswers() then
        self:SaveSurveyCacheData()
    end
    local success, input_str = self:CheckCurQuestionSelect()
    if not success then
        return
    end
    local question_cfg = self:GetQuestionConfig()
    local survey_record = self.survey_data[self.question_idx]
    survey_record.input_str = input_str
    --提交
    local answers = {}
    for _, record in ipairs(self.survey_data) do
        local choices = {}
        local itemCfg = question_cfg[record.questionId]
        if itemCfg.is_select_role == 1 or self:IsMatrixQuestion(itemCfg) then
            choices = record.answer_idxs
        else
            for idx, select in ipairs(record.answer_idxs) do
                if select then
                    table.insert(choices, idx)
                end
            end
        end
        if self:CanShowQuestion(_) == false then
            choices = {0};
        end
        answers[_] = {
            id = record.questionId,
            text = record.input_str,
            choices = choices,
        }
    end

    self:SaveSurveyCacheData()
    self:SurveySubmit(answers)
end

-- 派生类重写提交
function M:SurveySubmit(answers)
    GameModules.ModelMgr:GetModel(EModelType.Activity):surveySubmit(self.activity_data.activityId, answers)
end

function M:SwitchToQuestion(b)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.homePage:SetActive(not b)
    uiElemsBinder.questionPage:SetActive(b)

    self.questionPageBinder.declareNode:SetActive(true)
    self.questionPageBinder.questionNode:SetActive(false)
end

function M:CheckMaxOptionLimit(is_clear_errortips, add_num)
    local questionBinder = self.questionBinder
    local question_cfg_item = self:GetQuestionConfigItem(self.question_idx)
    local select_num = 0
    local survey_record = self.survey_data[self.question_idx]
    for k, v in ipairs(survey_record.answer_idxs) do
        if v then
            select_num = select_num + 1
        end
    end
    local check_num = select_num
    if add_num ~= nil then
        check_num = check_num + add_num
    end
    if check_num > question_cfg_item.select_max_num then
        questionBinder.errorTips.text = string.format(i18NStr.SURVEY_ERROR_TIPS_2, question_cfg_item.select_max_num)
        return true, select_num
    end
    if is_clear_errortips then
        questionBinder.errorTips.text = nil
    end
    return false, select_num
end

function M:CheckCurQuestionSelect()
    if not self:CanShowQuestion(self.question_idx) then
        return true
    end

    local questionBinder = self.questionBinder
    --检测当前答题是否符合规范
    local survey_record = self.survey_data[self.question_idx]
    if survey_record == nil then
        questionBinder.errorTips.text = string.format(i18NStr.SURVEY_ERROR_TIPS_1, self.question_idx)
        return false
    end
    local question_cfg_item = self:GetQuestionConfigItem(self.question_idx)
    if question_cfg_item.is_select_role == 1 then
        if #survey_record.answer_idxs < 1 then
            questionBinder.errorTips.text = string.format(i18NStr.SURVEY_ERROR_TIPS_1, self.question_idx)
            return false
        end
    end
    if self:IsMatrixQuestion(question_cfg_item) then
        for row = 1, question_cfg_item.option_num do
            local col = survey_record.answer_idxs[row]
            if type(col) ~= "number" or col <= 0 then
                questionBinder.errorTips.text = i18NStr.SURVEY_ERROR_TIPS_1
                return false
            end
        end
        return true
    end
    local is_max_limit, select_num = self:CheckMaxOptionLimit(true)
    if select_num <= 0 then
        questionBinder.errorTips.text = string.format(i18NStr.SURVEY_ERROR_TIPS_1, self.question_idx)
        return false
    end
    if is_max_limit then
        --questionBinder.errorTips.text = string.format(i18NStr.SURVEY_ERROR_TIPS_2, question_cfg_item.select_max_num)
        return false
    end

    local input_str
    if question_cfg_item.input_option_idx ~= 0 and survey_record.answer_idxs[question_cfg_item.input_option_idx] and question_cfg_item.option_num ~= 1 then
        --检测是否有输入
        --local optionGo = UIHelper.GetChildObj(questionBinder.content, questionBinder.item, question_cfg_item.input_option_idx)
        --local optionBinder = CommonHelper.GetUIElemBinder(optionGo)
        input_str = self.questionBinder.otherNodeInputField.text
        if input_str == nil or input_str == "" then
            questionBinder.errorTips.text = i18NStr.SURVEY_ERROR_TIPS_3
            return false
        end
    end
    if question_cfg_item.option_num == 1 then
        input_str = questionBinder.inputField.text
    end

    return true, input_str
end

function M:OnClickAward(go, data)
    local category = data.category
    if category == nil or category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    end
end

function M:UpdateHomePage()
    local activity_data = self.activity_data
    local homePageBinder = self.homePageBinder
    homePageBinder.timeTxt.text = string.format("%s%s～%s", i18NStr.SURVEY_DAY, DateUtil.Date("%m/%d", activity_data.startTime), DateUtil.Date("%m/%d %H:%M", activity_data.endTime))
    --award
    local award_len = #activity_data.award
    for idx = 1, award_len do
        local awardGo = UIHelper.GetChildObj(homePageBinder.awardContent, homePageBinder.item, idx)
        local awardBinder = CommonHelper.GetUIElemBinder(awardGo)
        ItemHelper.UpdateItemData(awardBinder, activity_data.award[idx], self.uiResLoaderCmptCache)
        awardBinder.name.text = i18NStr["item_name_" .. activity_data.award[idx].itemId]
        UITools.RemoveSelfClickHandle(self, awardGo)
        UITools.AddSelfClickHandle(self, awardGo, self.OnClickAward, activity_data.award[idx])
    end
    UIHelper.HideLeftObj(homePageBinder.awardContent, award_len)  
end

local function get_checkbg_sprite_name(select_max_num)
    if select_max_num == 1 then
        return "check_1"
    else
        return "check_2"
    end
end

local function get_check_sprite_name(select_max_num, is_select)
    if select_max_num == 1 then
        if is_select then
            return "check_select1"
        else
            return "check_1"
        end
    else
        if is_select then
            return "check_select2"
        else
            return "check_2"
        end
    end
end

function M:TrySetSurveyDefaultData(question_idx)
    local survey_record = self.survey_data[question_idx]
    if survey_record ~= nil then
        return
    end

    local question_cfg_item = self:GetQuestionConfigItem(question_idx)
    survey_record = {
        questionId = question_cfg_item.id,
        answer_idxs = {},
    }
    local default_answer = false
    if self:IsMatrixQuestion(question_cfg_item) then
        default_answer = 0
    end
    if question_cfg_item.is_select_role ~= 1 then
        for i = 1, question_cfg_item.option_num do
            survey_record.answer_idxs[i] = default_answer
        end
    end
    self.survey_data[question_idx] = survey_record
end

function M:OnInputValueChange(go, text)
    self.isChange = true

    self:TrySetSurveyDefaultData(self.question_idx)
    local survey_record = self.survey_data[self.question_idx]
    survey_record.input_str = text

    self:SaveSurveyCacheData()
end

function M:OnClickOption(go, question_cfg_item, option_idx)
    self.isChange = true

    local questionBinder = self.questionBinder
    self:TrySetSurveyDefaultData(self.question_idx)
    local survey_record = self.survey_data[self.question_idx]
    local curContent = self:GetCurContent()
    local curItem = self:GetCurItem()
    if question_cfg_item.select_max_num == 1 then
        --单选
        for i = 1, question_cfg_item.option_num do
            local optionGo = UIHelper.GetChildObj(curContent, curItem, i)
            local optionBinder = CommonHelper.GetUIElemBinder(optionGo)
            
            if option_idx == i then
                optionBinder.text.color = txt_select_color
                survey_record.answer_idxs[i] = true
            else
                optionBinder.text.color = txt_normal_color
                survey_record.answer_idxs[i] = false
            end
            if question_cfg_item.input_option_idx == i then
                if option_idx == i then
                    self.questionBinder.otherNode:SetActive(true)
                    --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116 + 108)
                else
                    self.questionBinder.otherNode:SetActive(false)
                    --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116)
                end
            else
                self.questionBinder.otherNode:SetActive(false)
                --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116)
            end
            optionBinder.imgSelect.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySurvey, get_check_sprite_name(question_cfg_item.select_max_num, option_idx == i))
            optionBinder.imgSelect:SetNativeSize()
        end
    else
        if not survey_record.answer_idxs[option_idx] then
            --检测 是否达到最大选项
            local is_max_limit, select_num = self:CheckMaxOptionLimit(true, 1)
            if is_max_limit then
                return
            end
        else
            questionBinder.errorTips.text = nil
        end
        
        --多选
        survey_record.answer_idxs[option_idx] = not survey_record.answer_idxs[option_idx]
        local optionGo = UIHelper.GetChildObj(curContent, curItem, option_idx)
        local optionBinder = CommonHelper.GetUIElemBinder(optionGo)
        local is_select = survey_record.answer_idxs[option_idx]
        if is_select then
            optionBinder.text.color = txt_select_color
        else
            optionBinder.text.color = txt_normal_color
        end
        if question_cfg_item.input_option_idx == option_idx then
            self.questionBinder.otherNode:SetActive(is_select)
            if is_select then
                --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116 + 108)
                --optionBinder.space:SetActive(false)
                local content = self:GetCurViewport()
                csharp.Util.ForceRebuildLayoutImmediate(content)
                local scrollView = self:GetCurScrollView()
                scrollView.verticalNormalizedPosition = 0
            else
                --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116)
            end
        end
        optionBinder.imgSelect.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySurvey, get_check_sprite_name(question_cfg_item.select_max_num, is_select))
        optionBinder.imgSelect:SetNativeSize()
    end

    self:SaveSurveyCacheData()
end

function M:OnClickMatrixOption(go, row, col)
    self.isChange = true

    self:TrySetSurveyDefaultData(self.question_idx)
    local answer_idxs = self.survey_data[self.question_idx].answer_idxs
    --再次点击不取消
    if answer_idxs[row] == col then
        return
    end
    answer_idxs[row] = col

    local question_cfg_item = self:GetQuestionConfigItem(self.question_idx)
    local rowGo = UIHelper.GetChildObj(self:GetCurContent(), self:GetCurItem(), row)
    local rowBinder = CommonHelper.GetUIElemBinder(rowGo)
    for i = 1, question_cfg_item.col_num or 0 do
        local selectGo = UIHelper.GetChildObj(rowBinder.selectLayout, rowBinder.selectGo, i)
        local selectBinder = CommonHelper.GetUIElemBinder(selectGo)
        selectBinder.selected:SetActive(i == col)
    end
    self.questionBinder.errorTips.text = nil

    self:SaveSurveyCacheData()
end

function M:UpdateMatrixQuestion(question_cfg_item, curContent, curItem)
    local questionBinder = self.questionBinder
    questionBinder.scrollViewGo.gameObject:SetActive(true)
    questionBinder.inputField.gameObject:SetActive(false)

    self:TrySetSurveyDefaultData(self.question_idx)
    local answer_idxs = self.survey_data[self.question_idx].answer_idxs
    local question_id = question_cfg_item.id
    local row_num = question_cfg_item.option_num
    local col_num = question_cfg_item.col_num or 0

    --表头
    questionBinder.multipleDescText.text = self:GetMatrixDescText(question_id)
    local nameLayout = questionBinder.multipleNameLayout
    for col = 1, col_num do
        local colGo = UIHelper.GetChildObj(nameLayout, questionBinder.multipleSelectText, col)
        local colBinder = CommonHelper.GetUIElemBinder(colGo)
        colBinder.multipleSelectText.text = self:GetMatrixColText(question_id, col)
    end
    UIHelper.HideLeftObj(nameLayout, col_num)

    --评分行
    for row = 1, row_num do
        local rowGo = UIHelper.GetChildObj(curContent, curItem, row)
        local rowBinder = CommonHelper.GetUIElemBinder(rowGo)
        rowBinder.text.text = self:GetQuestionOptionText(question_id, row)
        rowBinder.line:SetActive(row < row_num)
        for col = 1, col_num do
            local selectGo = UIHelper.GetChildObj(rowBinder.selectLayout, rowBinder.selectGo, col)
            local selectBinder = CommonHelper.GetUIElemBinder(selectGo)
            selectBinder.selected:SetActive(answer_idxs[row] == col)
            UITools.RemoveSelfClickHandle(self, selectGo)
            UITools.AddSelfClickHandle(self, selectGo, self.OnClickMatrixOption, row, col)
        end
        UIHelper.HideLeftObj(rowBinder.selectLayout, col_num)
    end
    UIHelper.HideLeftObj(curContent, row_num)
end

-- 派生类重写矩阵题表头
function M:GetMatrixDescText(questionId)
    return i18NStr[string.format(Configuration.const_config.ActivitySurveyMatrixDescLan.str_value, questionId)]
end

-- 派生类重写矩阵题列标题
function M:GetMatrixColText(questionId, colId)
    return i18NStr[string.format(Configuration.const_config.ActivitySurveyMatrixColLan.str_value, questionId, colId)]
end

-- 派生类重写问题
function M:GetQuestionTitleText(questionId)
    return i18NStr[string.format(Configuration.const_config.ActivitySurveyTitleLan.str_value, questionId)]
end

-- 派生类重写选项
function M:GetQuestionOptionText(questionId, optionId)
    return i18NStr[string.format(Configuration.const_config.ActivitySurveyOptionLan.str_value, questionId, optionId)]
end

function M:IsLastQuestion()
    if self.question_idx == self.question_max_idx then
        return true
    end

    for i = self.question_idx + 1, self.question_max_idx do
        if self:CanShowQuestion(i) then
            return false
        end
    end

    return true
end

function M:GetCurScrollView()
    return self.questionBinder.scrollViewLsit[self.question_type]
end

function M:GetCurContent()
    return self.questionBinder.contentList[self.question_type]
end

function M:GetCurViewport()
    return self.questionBinder.viewportList[self.question_type]
end

function M:GetCurItem()
    return self.questionBinder.contentItemList[self.question_type]
end

function M:UpdateQuestion()
    self.isChange = false

    local questionBinder = self.questionBinder
    local question_idx = self.question_idx
    local question_cfg_item = self:GetQuestionConfigItem(question_idx)
    questionBinder.title.text = self:GetQuestionTitleText(question_cfg_item.id)
    questionBinder.slider.value = question_idx / self.question_max_idx
    self.question_type = question_cfg_item.type or 1
    for i,scrollView in pairs(questionBinder.scrollViewLsit) do
        scrollView.gameObject:SetActive(false)
    end
    local curScrollView = self:GetCurScrollView()
    local curContent = self:GetCurContent()
    local curItem = self:GetCurItem()
    local curViewport = self:GetCurViewport()

    curScrollView.gameObject:SetActive(true)
    questionBinder.otherNode.transform.parent = questionBinder.otherNodeConentList[self.question_type].transform
    local posX = 0
    local optionNum = question_cfg_item.option_num
    if self.question_type == 1 then
        posX = 0
    elseif self.question_type == 2 then
        if optionNum % 2 == 0 then
            posX = 480
        else
            posX = -480
        end
    elseif self.question_type == 3 then
        if optionNum % 3 == 0 then
            posX = 480
        elseif optionNum % 3 == 1 then
            posX = -480
        else
            posX = 0
        end
    end
    questionBinder.otherNodeArrow.localPosition = cache_vec3:Set(posX, 59.3, 0)
    questionBinder.otherNodeInputField.text = nil
    questionBinder.otherNodeInputField.placeholder.text = i18NStr.SURVEY_PLACEHOLDER
    questionBinder.otherNode:SetActive(false)

    local survey_record = self.survey_data[question_idx]

    --如果是选择喜欢的角色，那么打开特殊答题页
    if question_cfg_item.is_select_role == 1 then
        questionBinder.roleTestLaytout:SetActive(true)
        questionBinder.normalTestLaytout:SetActive(false)
        if survey_record == nil then
            survey_record = {
                questionId = question_cfg_item.id,
                answer_idxs = {},
            }
            self.survey_data[question_idx] = survey_record
        end
        self.curFavoriteRole = self.survey_data[question_idx].answer_idxs
        self:InitRoleShow()
        questionBinder.btnPre.gameObject:SetActive(question_idx ~= 1)
        local isLast = self:IsLastQuestion()
        questionBinder.btnNext.gameObject:SetActive(not isLast)
        questionBinder.btnSubmit.gameObject:SetActive(isLast)
        questionBinder.errorTips.text = ""
        self.is_update_scroll_arrow = false
        questionBinder.downImg:SetActive(false)
        questionBinder.upImg:SetActive(false)
        return
    end
    questionBinder.roleTestLaytout:SetActive(false)
    questionBinder.normalTestLaytout:SetActive(true)
    if self:IsMatrixQuestion(question_cfg_item) then
        self:UpdateMatrixQuestion(question_cfg_item, curContent, curItem)
    elseif question_cfg_item.option_num == 1 then
        --只有一个选项
        questionBinder.scrollViewGo.gameObject:SetActive(false)
        questionBinder.inputField.gameObject:SetActive(true)
        if survey_record == nil then
            survey_record = {
                questionId = question_cfg_item.id,
                answer_idxs = {},
            }
            self.survey_data[question_idx] = survey_record
        end
        survey_record.answer_idxs[1] = true
        questionBinder.inputField.text = survey_record.input_str
    else
        questionBinder.scrollViewGo.gameObject:SetActive(true)
        questionBinder.inputField.gameObject:SetActive(false)
        for i = 1, question_cfg_item.option_num do
            local optionGo = UIHelper.GetChildObj(curContent, curItem, i)
            local optionBinder = CommonHelper.GetUIElemBinder(optionGo)
            UITools.RemoveSelfClickHandle(self, optionGo)
            UITools.AddSelfClickHandle(self, optionGo, self.OnClickOption, question_cfg_item, i)
           --[[ UITools.RemoveSelfInputValueChangeHandle(self, optionBinder.inputField.gameObject)
            UITools.AddSelfInputValueChangeHandle(self, optionBinder.inputField.gameObject, self.OnInputValueChange)]]
            optionBinder.text.text = self:GetQuestionOptionText(question_cfg_item.id, i)
            --optionBinder.otherNode:SetActive(false)
            --optionBinder.space:SetActive(true)
            --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116)
            --optionBinder.inputField.text = nil
            --optionBinder.inputField.placeholder.text = i18NStr.SURVEY_PLACEHOLDER
            optionBinder.text.color = txt_normal_color
            optionBinder.image.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySurvey, get_checkbg_sprite_name(question_cfg_item.select_max_num, false))
            optionBinder.imgSelect.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySurvey, get_check_sprite_name(question_cfg_item.select_max_num, false))
            if survey_record ~= nil and survey_record.answer_idxs ~= nil then
                if survey_record.answer_idxs[i] then
                    optionBinder.image.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySurvey, get_checkbg_sprite_name(question_cfg_item.select_max_num, true))
                    optionBinder.imgSelect.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ActivitySurvey, get_check_sprite_name(question_cfg_item.select_max_num, true))
                    if i == question_cfg_item.input_option_idx then
                        self.questionBinder.otherNode:SetActive(true)
                        self.questionBinder.otherNodeInputField.text = survey_record.input_str
                        --optionBinder.otherNode:SetActive(true)
                        --optionBinder.inputField.text = survey_record.input_str
                        --optionBinder.item.sizeDelta = cache_vec2:Set(1390, 116 + 108)
                        --optionBinder.space:SetActive(false)
                    end
                    optionBinder.text.color = txt_select_color
                end
            end
            optionBinder.image:SetNativeSize()
            optionBinder.imgSelect:SetNativeSize()
            --[[if i == question_cfg_item.option_num then
                optionBinder.space:SetActive(false)
            end]]
        end
        UIHelper.HideLeftObj(curContent, question_cfg_item.option_num)
    end
    
    questionBinder.btnPre.gameObject:SetActive(question_idx ~= 1)
    local isLast = self:IsLastQuestion()
    questionBinder.btnNext.gameObject:SetActive(not isLast)
    questionBinder.btnSubmit.gameObject:SetActive(isLast)
    --questionBinder.downImg:SetActive(question_idx ~= self.question_max_idx)
    questionBinder.errorTips.text = ""
    --questionBinder.content:ForceUpdateRectTransforms()
    self.is_update_scroll_arrow = false
    if question_cfg_item.option_num == 1 then
        questionBinder.downImg:SetActive(false)
        questionBinder.upImg:SetActive(false)
    else
        questionBinder.downImg:SetActive(true)
        questionBinder.upImg:SetActive(false)
        self.timerTable:Append(function()
            --下一帧刷新
            local content_size = curContent.rect
            local view_size = curViewport.rect
            if content_size.height <= view_size.height then
                questionBinder.downImg:SetActive(false)
                questionBinder.upImg:SetActive(false)
                self.is_update_scroll_arrow = false
            else
                questionBinder.downImg:SetActive(true)
                questionBinder.upImg:SetActive(false)
                self.is_update_scroll_arrow = true
            end
            curScrollView.verticalNormalizedPosition = 1
        end, 0.1, 1, nil , true)
    end
end

function M:OnSubmitSurvey()
    --self:Close()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.homePage:SetActive(false)
    uiElemsBinder.questionPage:SetActive(false)
    uiElemsBinder.thanksPage:SetActive(true)
    local award = self.activity_data.award
    if award ~= nil and #award > 0 then
        CommonHelper.ShowReward(award)
    end
end

function M:InitRoleShow()
    local question_cfg_item = self:GetQuestionConfigItem(self.question_idx)
    local role_config = Configuration.role_config

    self.role_config_data = {}
    for i,heroId in ipairs(question_cfg_item.show_heros) do
        table.insert(self.role_config_data, role_config[heroId])
    end

    --排序
    table.sort(self.role_config_data,function(a,b)
        if a.sort ~= nil and b.sort ~= nil and a.sort ~= b.sort then
            return a.sort < b.sort
        else
            return a.id < b.id
        end
    end)
    self.role_list_view:UpdateListData(self.role_config_data)
end

function M:UpdateRoleShow()
    self.role_list_view:UpdateListData(self.role_config_data)
end

function M:OnInitRoleItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.headItemClickGo, self.OnClickRole,item_info)
    return item_info
end

function M:OnUpdateRoleItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleHead.sprite = UIHelper.LoadHeadSimple(data.id, 0,0, self.uiResLoaderCmptCache)
    elemsBinder.roleNameText.text = i18NStr["role_name_" .. data.id]

    local selectIndex = self:GetSelectIdByRoleId(data.id)
    if nil == selectIndex then
        elemsBinder.selectFlag.gameObject:SetActive(false)
    else
        elemsBinder.selectFlag.gameObject:SetActive(true)
        elemsBinder.selectFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySurvey", self:GetSelectFarmePath(selectIndex))
    end
end

function M:GetSelectFarmePath(index)
    return "activity_survey_sel_"..index
end

function M:GetSelectIdByRoleId(roleId)
    local selectIndex
    for index,id in pairs(self.curFavoriteRole) do
        if roleId == id then
            selectIndex = index
        end
    end
    return selectIndex
end

function M:OnClickRole(_,item_info)
    local isSelected = false
    local selectIndex
    for index,roleId in pairs(self.curFavoriteRole) do
        if item_info.data.id == roleId then
            isSelected = true
            selectIndex = index
        end
    end
    if isSelected then
        --取消选择，并且刷新
        table.remove(self.curFavoriteRole,selectIndex)
    else
        --如果没有选择这个角色而且已经选了三个角色了
        if #self.curFavoriteRole >= 3 then
            CommonHelper.ShowTips(string.format(i18NStr.SURVEY_ERROR_TIPS_2, 3))
            return
        end
        --添加，并且刷新
        table.insert(self.curFavoriteRole,item_info.data.id)
    end
    self:UpdateRoleShow()
    self.survey_data[self.question_idx].answer_idxs = self.curFavoriteRole
    self:SaveSurveyCacheData()
end

-- 派生类重写声明
function M:GetDeclearText()
    return i18NStr[Configuration.const_config.ActivitySurveyDeclearLan.str_value]
end

function M:UpdateLanguage()
    local homePageBinder = self.homePageBinder
    local questionPageBinder = self.questionPageBinder

    LocalizationUtil.UpdateUILanguage(homePageBinder, self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(questionPageBinder, self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(self.thanksPageBinder, self.uiResLoaderCmptCache)

    local declareBinder = self.declareBinder
    local questionBinder = self.questionBinder
    LocalizationUtil.UpdateUILanguage(declareBinder, self.uiResLoaderCmptCache)
    LocalizationUtil.UpdateUILanguage(questionBinder, self.uiResLoaderCmptCache)
    questionBinder.inputField.placeholder.text = i18NStr.SURVEY_PLACEHOLDER
    declareBinder.contentTxt.text = self:GetDeclearText()
    -- local lan = LocalizationUtil.GetLanguage()
    -- local privacyBtn_trans = self.declareBinder.privacyBtn.transform
    -- if lan == LanguageType.English then
    --     privacyBtn_trans.anchoredPosition = Vector2.New(-219, -184)
    -- elseif lan == LanguageType.Japanese then
    --     privacyBtn_trans.anchoredPosition = Vector2.New(-229, -113)
    -- elseif lan == LanguageType.ChineseTraditional then
    --     privacyBtn_trans.anchoredPosition = Vector2.New(29, 87)
    -- elseif lan == LanguageType.Korean then
    --     privacyBtn_trans.anchoredPosition = Vector2.New(-333, -120)
    -- else
    --     privacyBtn_trans.anchoredPosition = Vector2.New(-219, -184)
    -- end
end

return M
