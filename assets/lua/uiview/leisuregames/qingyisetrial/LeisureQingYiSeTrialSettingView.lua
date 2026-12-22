local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"

local multi_toggle_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(52 / 255, 114 / 255, 159 / 255),
    [3] = Color.New(234 / 255, 234 / 255, 234 / 255, 51 / 255),
}

local single_toggle_colors = {
    [1] = Color.New(53 / 255, 115 / 255, 159 / 255),
    [2] = Color.New(110 / 255, 159 / 255, 196 / 255),
}

local SettingType = {
    Think = 1,
    Card = 2,
    StartPoint = 3,
    Effect = 4,
    GuYi = 5,
    LianZhuang = 6,
    ZiMoShun = 7,
}

-- 如有需要可以抽成通用配置进行动态生成界面
local TabConf = {
    [SettingType.Think] = {
        getLans = function()
            return {"3+5"..i18NStr.COMMON_NAME_SECOND, "5+10"..i18NStr.COMMON_NAME_SECOND, "5+20"..i18NStr.COMMON_NAME_SECOND, "60+0"..i18NStr.COMMON_NAME_SECOND, "300+0"..i18NStr.COMMON_NAME_SECOND}
        end,
        tabsKey = "thinkTabs",
        settingName = "thinkSetting",
        --onChangeFunc = "OnThinkSettingChange",
        defaultValue = 3,
        ruleConf = {
            [1] = { rule = { operFixedTime = 3, operVarTime = 5 } },
            [2] = { rule = { operFixedTime = 5, operVarTime = 10 } },
            [3] = { rule = { operFixedTime = 5, operVarTime = 20 } },
            [4] = { rule = { operFixedTime = 60, operVarTime = 0 } },
            [5] = { rule = { operFixedTime = 300, operVarTime = 0 } },
        },
    },

    [SettingType.Card] = {
        getLans = function()
            return {i18NStr.GUIDE_MJ_WANZI, i18NStr.GUIDE_MJ_SUOZI, i18NStr.GUIDE_MJ_TONGZI}
        end,
        tabsKey = "cardTabs",
        settingName = "cardSetting",
        --onChangeFunc = "OnCardSettingChange",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { CardType = 1 } },
            [2] = { rule = { CardType = 2 } },
            [3] = { rule = { CardType = 3 } },
        },
    },

    -- 做通用时考虑把自定义输入设置配进来
    [SettingType.StartPoint] = {
        getLans = function()
            return {"150000", i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6}
        end,
        tabsKey = "startPointTabs",
        settingName = "startPointSetting",
        onChangeFunc = "OnStartPointSettingChange",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { initialPoints = 150000 } },
            [2] = { rule = { initialPoints = { get="GetCustomStartPoint", set="SetCustomStartPoint" } }, isFunc = true },
        },
    },
}

-- 为了选项的顺序，1为true，2为false
local ToggleConf = {
    [SettingType.Effect] = {
        toggleKey = "effectToggle",
        toggleName = "effectToggle",
        --onChangeFunc = "OnEffectToggleSettingChange",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { IsNotEffect = false } },
            [2] = { rule = { IsNotEffect = true } },
        },
    },

    [SettingType.GuYi] = {
        toggleKey = "guYiToggle",
        toggleName = "guYiToggle",
        --onChangeFunc = "OnGuYiToggleSettingChange",
        defaultValue = 2,
        ruleConf = {
            [1] = { rule = { IsOpenGuFang = true } },
            [2] = { rule = { IsOpenGuFang = false } },
        },
    },

    [SettingType.LianZhuang] = {
        toggleKey = "lianZhuangToggle",
        toggleName = "lianZhuangToggle",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { IsNotKeepDealer = false } },
            [2] = { rule = { IsNotKeepDealer = true } },
        },
    },


    [SettingType.ZiMoShun] = {
        toggleKey = "ziMoShunToggle",
        toggleName = "ziMoShunToggle",
        defaultValue = 2,
        ruleConf = {
            [1] = { rule = { ThreeZiMoType = 0 } },
            [2] = { rule = { ThreeZiMoType = 1 } },
        },
    },
}

local startPointCustomMin = 50000
local startPointCustomMax = 1000000
local startPointCustomStep = 100

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    for k, v in pairs(TabConf) do
        self[v.settingName] = MultiToggleComp.new(self.uiElemsBinder[v.tabsKey], 1, multi_toggle_colors, function (isSelect, idx)
            local func = v.onChangeFunc and self[v.onChangeFunc]
            if func then
                func(self, isSelect, idx)
            end
        end)
        if v.defaultValue then
            self[v.settingName]:SetSelect(v.defaultValue)
        end
    end

    for k, v in pairs(ToggleConf) do
        local defaultValue = v.defaultValue == 1
        self[v.toggleName] = UIToggleComp.new(self.uiElemsBinder[v.toggleKey], defaultValue, single_toggle_colors, function(isSelect)
            local func = v.onChangeFunc and self[v.onChangeFunc]
            if func then
                func(self, isSelect)
            end
        end)
    end

    self.lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
end

function M:OnShow(rule)
    self:SetRule(rule)
end

function M:OnStartPointSettingChange(isSelect, idx)
    local maxCnt = #TabConf[SettingType.StartPoint].getLans()
    self.uiElemsBinder.startPointCustom:SetActive(maxCnt == idx)
    self:FixStartPoint()
end

function M:UpdateTabName()
    for k, v in pairs(TabConf) do
        self[v.settingName]:UpdateName(v.getLans())
    end
end

function M:FixStartPoint(str)
    str = str or self.uiElemsBinder.startPointInput.text
    local num = tonumber(str) or startPointCustomMin
    num = math.floor(num / startPointCustomStep) * startPointCustomStep
    if num < startPointCustomMin then
        num = startPointCustomMin
    elseif num > startPointCustomMax then
        num = startPointCustomMax
    end
    self.uiElemsBinder.startPointInput:SetTextWithoutNotify(num)
end

function M:GetCustomStartPoint()
    return tonumber(self.uiElemsBinder.startPointInput.text)
end

function M:SetCustomStartPoint(value)
    self:FixStartPoint(value)
    return value
end

function M:GetRule()
    local rule = TableUtil.CloneTable(self.rule)

    for k, v in pairs(TabConf) do
        local setting = self[v.settingName]
        local conf = v.ruleConf[setting:GetSelectIdx()]
        self:InnerGetRule(conf, rule)
    end

    for k, v in pairs(ToggleConf) do
        local toggle = self[v.toggleName]
        local idx = toggle:IsSelect() and 1 or 2
        local conf = v.ruleConf[idx]
        self:InnerGetRule(conf, rule)
    end

    return rule
end

function M:InnerGetRule(conf, rule)
    if conf.isFunc then
        for k, v in pairs(conf.rule) do
            rule[k] = self[v.get](self)
        end
    else
        for k, v in pairs(conf.rule) do
            rule[k] = v
        end
    end
end

function M:SetRule(rule)
    self.rule = rule

    for k, v in pairs(TabConf) do
        local setting = self[v.settingName]
        local value = self:RuleToValue(v.ruleConf, rule) or v.defaultValue
        setting:SetSelect(value)
        local func = v.onChangeFunc and self[v.onChangeFunc]
        if func then
            func(self, true, value)
        end
    end

    for k, v in pairs(ToggleConf) do
        local toggle = self[v.toggleName]
        local value = (self:RuleToValue(v.ruleConf, rule) or v.defaultValue) == 1
        toggle:SetSelect(value)
        local func = v.onChangeFunc and self[v.onChangeFunc]
        if func then
            func(self, value)
        end
    end
end

function M:RuleToValue(ruleConf, rule)
    for value, conf in ipairs(ruleConf) do
        local isMathcing = true
        if conf.isFunc then
            for k, v in pairs(conf.rule) do
                if rule[k] ~= self[v.set](self, rule[k]) then
                    isMathcing = false
                    break
                end
            end
        else
            for k, v in pairs(conf.rule) do
                if rule[k] ~= v then
                    isMathcing = false
                    break
                end
            end
        end
        if isMathcing then
            return value
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.okBtn, self.OnOkBtnClick)

    UIEventListener.AddInputEventEnd(uiElemsBinder.startPointInput, self.OnStartPointInputValueChange, self)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.effectTips, self.OnTipsClick, 2)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.guYiTips, self.OnTipsClick, 14)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ziMoShunTips, self.OnTipsClick, 16)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.lianZhuangTips, self.OnTipsClick, 15)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnOkBtnClick()
    self.lobbyModel:updateRobotMatchRule(EnumDefine.GameModeType.QingYiSeTrial, self:GetRule())
    CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
    self:Close()
end

function M:OnStartPointInputValueChange(str)
    self:FixStartPoint(str)
end

function M:OnTipsClick(go, index)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr["FRIEND_ROOM_CREATE_TIP_" .. index], go.transform.position)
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

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self:UpdateTabName()

    local fontSize = LocalizationUtil.GetLanguage() == LanguageType.English and 33 or 38
    for k,v in pairs(self.uiElemsBinder.setting_lans) do
        v.fontSize = fontSize
    end

    local step = CommonHelper.SplitNumberByChar(startPointCustomStep,3,",")
    local min = CommonHelper.SplitNumberByChar(startPointCustomMin,3,",")
    local max = CommonHelper.SplitNumberByChar(startPointCustomMax,3,",")
    self.uiElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP, step, min, max)
end

return M
