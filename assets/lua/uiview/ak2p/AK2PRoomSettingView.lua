local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"

local FMAction = EnumDefine.FriendMatchPlayerAction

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
    Time = 1,
    Think = 2,
    Guess = 3,
    MoQie = 4,
    Chat = 5,
}

local TabConf = {
    [SettingType.Time] = {
        getLans = function()
            return {"8"..i18NStr.act_ak_2p_mins, "15"..i18NStr.act_ak_2p_mins, "30"..i18NStr.act_ak_2p_mins}
        end,
        tabsKey = "timeTabs",
        settingName = "timeSetting",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { RoomTime = 480 } },
            [2] = { rule = { RoomTime = 900 } },
            [3] = { rule = { RoomTime = 1800 } },
        },
    },

    [SettingType.Think] = {
        getLans = function()
            return {"5+20"..i18NStr.COMMON_NAME_SECOND, "30+0"..i18NStr.COMMON_NAME_SECOND, "60+0"..i18NStr.COMMON_NAME_SECOND}
        end,
        tabsKey = "thinkTabs",
        settingName = "thinkSetting",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { operFixedTime = 5, operVarTime = 20 } },
            [2] = { rule = { operFixedTime = 30, operVarTime = 0 } },
            [3] = { rule = { operFixedTime = 60, operVarTime = 0 } },
        },
    },

    [SettingType.Guess] = {
        getLans = function()
            return {"30+0"..i18NStr.COMMON_NAME_SECOND, "60+0"..i18NStr.COMMON_NAME_SECOND, "300+0"..i18NStr.COMMON_NAME_SECOND}
        end,
        tabsKey = "guessTabs",
        settingName = "guessSetting",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { defenseFixedTime = 30, defenseVarTime = 0 } },
            [2] = { rule = { defenseFixedTime = 60, defenseVarTime = 0 } },
            [3] = { rule = { defenseFixedTime = 300, defenseVarTime = 0 } },
        },
    },
}

local ToggleConf = {
    [SettingType.MoQie] = {
        toggleKey = "moQieToggle",
        toggleName = "moQieToggle",
        defaultValue = 1,
        ruleConf = {
            [1] = { rule = { IsNotHandFondle = false } },
            [2] = { rule = { IsNotHandFondle = true } },
        },
    },

    [SettingType.Chat] = {
        toggleKey = "chatToggle",
        toggleName = "chatToggle",
        defaultValue = 2,
        ruleConf = {
            [1] = { rule = { IsOpenVoice = true } },
            [2] = { rule = { IsOpenVoice = false } },
        },
    },
}

local OpenType = {
    Create = 1,
    Edit = 2,
    Check = 3,
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type AK2PModel
    self.ak2pModel = GameModules.ModelMgr:GetModel(EModelType.AK2PModel)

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

    self.rule = nil
    self.roomId = nil
end

function M:OnShow(isOwner, rule, roomId)
    local uiElemsBinder = self.uiElemsBinder
    self.roomId = roomId

    local openType
    if isOwner then
        openType = rule == nil and OpenType.Create or OpenType.Edit
    else
        openType = OpenType.Check
    end

    for k, v in pairs(TabConf) do
        local setting = self[v.settingName]
        setting:DisableEditor(openType == OpenType.Check)
    end

    for k, v in pairs(ToggleConf) do
        local toggle = self[v.toggleName]
        toggle:DisableEditor(openType == OpenType.Check)
    end

    uiElemsBinder.resetBtn:SetActive(isOwner)
    uiElemsBinder.createBtn:SetActive(openType == OpenType.Create)
    uiElemsBinder.editBtn:SetActive(openType == OpenType.Edit)

    self:SetRule(rule)
end

function M:UpdateTabName()
    for k, v in pairs(TabConf) do
        self[v.settingName]:UpdateName(v.getLans())
    end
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

    -- 固定为公共房间
    rule.RoomType = 1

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
    if not rule then
        rule = {}
    end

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

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.mask, self.OnClickClose)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.resetBtn, self.OnResetBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.createBtn, self.OnCreateBtnClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.editBtn, self.OnEditBtnClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.timeTips, self.OnTipsClick, "act_ak_2p_setting_time")
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.chatTips, self.OnTipsClick, "FRIEND_ROOM_CREATE_TIP_7")
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnEditBtnClick()
    if not self.roomId then
        return
    end

    local rule = self:GetRule()
    self.ak2pModel:friendAkPlayerAction(self.roomId, FMAction.ChangeRule, nil, rule)
    CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
    self:Close()
end

function M:OnCreateBtnClick()
    local rule = self:GetRule()
    self.ak2pModel:createAkFriendRoom(rule)
end

function M:OnResetBtnClick()
    self:SetRule()
end

function M:OnTipsClick(go, lanKey)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr[lanKey], go.transform.position)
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
end

return M