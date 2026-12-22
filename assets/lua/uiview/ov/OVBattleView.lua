local UIViewBase = require "Modules/UIView/UIViewBase"
local dlist = require "Common/dlist"

local M = class(UIViewBase)

local LogType = {
    Enter = "msEnterDialogue", -- 进入
    Hp60G = "msHealthDialogue1", -- 血量大于60%
    Hp40GE = "msHealthDialogue2", -- 血量大于等于40%
    Hp40L = "msHealthDialogue3", -- 血量小于40%
    Attack = "msAttackDialogue", -- 攻击
    Harm10L = "msResultDialogue1", -- 伤害小于10%
    Harm10GE = "msResultDialogue2", -- 伤害大于等于10%
    Harm50GE = "msResultDialogue3", -- 伤害大于等于50%
    HarmMax = "msResultDialogue4", -- 伤害等于血量
    Dead = "msDefeatDialogue", -- 死亡
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

    ---@type OVModel
    self.ovModel = GameModules.ModelMgr:GetModel(EModelType.OVModel)

    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.grayMat = self.uiElemsBinder.grayImg.material

    self.logItems = {}
    for i, v in ipairs(self.uiElemsBinder.logItems) do
        self.logItems[i] = {
            itemGo = v,
            elemsBinder = CommonHelper.GetUIElemBinder(v),
            isShow = false,
        }
    end

    self.actionList = dlist.new()
    self.isIgnoreLogAction = false
    self.isAttack = false
end

function M:OnShow(data)
    self.data = data

    CommonHelper.GameFlowLog("activity_ov_challenge_battle_click", data.id)

    local monsterConfig = Configuration.ov_monster_config[data.bossId]
    local uiElemsBinder = self.uiElemsBinder

    uiElemsBinder.nameText.text = i18NStr[monsterConfig.monsterName]
    uiElemsBinder.monster.sprite = self.uiResLoaderCmptCache:LoadSingleSprite("OVBattleMonster", monsterConfig.monsterResources)
    uiElemsBinder.monster:SetNativeSize()

    uiElemsBinder.hpSlider.value = data.currentHp / data.bossHp
    uiElemsBinder.hpText.text = CommonHelper.SplitNumberByChar(data.currentHp,3,",")

    self:OnCurrencyChange()

    self:CacheAction(function()
        self:RandomAddLog(LogType.Enter)
    end)

    self:CacheAction(function()
        local logType = nil
        if data.currentHp < data.bossHp * 0.4 then
            logType = LogType.Hp40L
        elseif data.currentHp <= data.bossHp * 0.6 then
            logType = LogType.Hp40GE
        else
            logType = LogType.Hp60G
        end
        self:RandomAddLog(logType)
    end)

    self.ovModel:RefreshBGM()
end

function M:CacheAction(func)
    local isDoAction = #self.actionList <= 0
    self.actionList.pushBack(func)
    if isDoAction then
        self:DoAction()
    end
end

function M:DoAction()
    local func = self.actionList.peekFront()

    if func then
        func()
    end
end

function M:ActionDone()
    self.actionList.popFront()
    self:DoAction()
end

function M:RandomAddLog(logType, isIgnoreLogAction, value)
    local monsterConfig = Configuration.ov_monster_config[self.data.bossId]
    local logKeys = monsterConfig[logType]
    local index = math.random(1,#logKeys)
    local log = i18NStr[logKeys[index]]
    self:AddLog(log, isIgnoreLogAction, value)
end

function M:AddLog(text, isIgnoreLogAction, value)
    self.isIgnoreLogAction = isIgnoreLogAction == true

    local hideItem = nil
    for i, v in ipairs(self.logItems) do
        if not v.isShow then
            hideItem = v
            break
        end
    end

    if not hideItem then
        for i = 1, #self.logItems - 1 do
            local curItem = self.logItems[i]
            local nextItem = self.logItems[i + 1]
            curItem.elemsBinder.logText.text = nextItem.elemsBinder.logText.text
        end
        hideItem = self.logItems[#self.logItems]
    end

    if value then
        text = string.format(text, value)
    end

    hideItem.elemsBinder.logText.text = text
    hideItem.elemsBinder.animator:Play("OVBattleLog", 0, 0)
    hideItem.itemGo:SetActive(true)
    hideItem.isShow = true

    self.uiElemsBinder.scrollView.verticalNormalizedPosition = 0
end

function M:ClearLog()
    for i, v in ipairs(self.logItems) do
        v.itemGo:SetActive(false)
        v.isShow = false
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.winner, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.closeButton, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.helpButton, self.OnHelpButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.ruleButton, self.OnRuleButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.storyButton, self.OnStoryButtonClick)
    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.homeButton, self.OnHomeButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.attackButton, self.OnAttackButtonClick)

    UITools.AddSelfClickHandleSafe(self, uiElemsBinder.currency, self.OnCurrencyClick)

    for i, v in ipairs(self.logItems) do
        v.elemsBinder.animatorEventHelper.onNotArgEvent = function()
            if not self.isIgnoreLogAction then
                self:ActionDone()
            end
        end
    end
    uiElemsBinder.monsterEventHelper.onNotArgEvent = function()
        self:ActionDone()
    end

    uiElemsBinder.winnerEventHelper.onNotArgEvent = function()
        self:ActionDone()
    end

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)
    Event.AddSelfListener(self, NetEvt.ovFight, self.OnOVFight)
end

function M:OnClickClose()
    if self.isAttack then
        return
    end

    self.ovModel:ovLevelInfo()
    self.ovModel:ovActivityInfo()
    self:Close()
end

function M:OnHelpButtonClick()
    UIHelper.ShowView(UIViewDef.OVHelp)
end

function M:OnRuleButtonClick()
    UIHelper.ShowView(UIViewDef.OVRule)
end

function M:OnStoryButtonClick()
    UIHelper.ShowView(UIViewDef.OVStory)
end

function M:OnHomeButtonClick()
    self.ovModel:CloseAllPanel(true)
end

function M:OnAttackButtonClick()
    if self.isAttack or self.data.currentHp <= 0 then
        return
    end

    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.OVCoin)
    if cnt <= 0 then
        CommonHelper.ShowTips(i18NStr.ov_monster_tips_1)
        return
    end

    self.actionList.clear()
    self:ClearLog()

    self.ovModel:ovFight(self.data.id)
    SoundManager.Play(EnumDefine.SoundName.OV_Attack, SoundType.GameAct)
    CommonHelper.GameFlowLog("activity_ov_challenge_battle_attack_click", self.data.id)
end

function M:OnCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15

    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10087, pos)
    CommonHelper.GameFlowLog("activity_ov_home_btn_token_info_click")
end

function M:OnCurrencyChange()
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.OVCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(cnt)
end

function M:OnOVFight(data)
    self:ClearLog()

    self.isAttack = true

    local damage = data.attackDamage
    local bossHp = self.data.bossHp
    local currentHp = self.data.currentHp
    if damage > bossHp then
        damage = damage % bossHp
    end
    if damage > self.data.currentHp then
        damage = damage - currentHp
        currentHp = bossHp - damage
    else
        currentHp = currentHp - damage
    end
    self.data.currentHp = currentHp

    local uiElemsBinder = self.uiElemsBinder

    self:KillTween()

    self:CacheAction(function()
        uiElemsBinder.monsterRoot:Play("OVBattleAttack", 0, 0)
        self:RandomAddLog(LogType.Attack, true)
    end)

    local startValue = uiElemsBinder.hpSlider.value
    local endValue = currentHp / bossHp

    if endValue > startValue then
        local start = startValue
        self:CacheAction(function()
            self:KillTween()

            self.hpTween = csharp.Util.DOTweenFloatTo(function(value)
                uiElemsBinder.hpSlider.value = value
                local hp = math.floor(Mathf.Clamp(bossHp * value, 0, bossHp))
                uiElemsBinder.hpText.text = CommonHelper.SplitNumberByChar(hp,3,",")
            end, start, 0, 0.5)

            self.hpTween:OnComplete(function()
                uiElemsBinder.hpSlider.value = 0
                uiElemsBinder.hpText.text = CommonHelper.SplitNumberByChar(0,3,",")
                self:ActionDone()
            end)
        end)

        startValue = 1
    end

    self:CacheAction(function()
        self:KillTween()

        self.hpTween = csharp.Util.DOTweenFloatTo(function(value)
            uiElemsBinder.hpSlider.value = value
            local hp = math.floor(Mathf.Clamp(bossHp * value, 0, bossHp))
            uiElemsBinder.hpText.text = CommonHelper.SplitNumberByChar(hp,3,",")
        end, startValue, endValue, 0.5)

        self.hpTween:OnComplete(function()
            uiElemsBinder.hpSlider.value = endValue
            uiElemsBinder.hpText.text = CommonHelper.SplitNumberByChar(currentHp,3,",")
            self:ActionDone()
        end)
    end)

    if currentHp <= 0 then
        self:CacheAction(function()
            self:RefreshAttackBtnState()
            self:ActionDone()
        end)
    end

    self:CacheAction(function()
        local logType = nil
        local harm = data.attackDamage
        if harm >= bossHp then
            logType = LogType.HarmMax
        elseif harm >= bossHp * 0.5 then
            logType = LogType.Harm50GE
        elseif harm >= bossHp * 0.1 then
            logType = LogType.Harm10GE
        else
            logType = LogType.Harm10L
        end

        self:RandomAddLog(logType, false, harm)
    end)

    if currentHp <= 0 then
        self:CacheAction(function()
            self:ClearLog()
            self:RandomAddLog(LogType.Dead)
        end)

        self:CacheAction(function()
            uiElemsBinder.winner:SetActive(true)
        end)
    end

    if currentHp <= 0 and self.data.id == 7 then
        self:CacheAction(function()
            self.ovModel:PlayStory(3, true, function()
                self:ActionDone()
            end)
        end)
    end

    if not FunctionUtil.IsLuaNil(data.award) and #data.award > 0 then
        self:CacheAction(function()
            CommonHelper.ShowReward(data.award)
            self:ActionDone()
        end)
    end

    self:CacheAction(function()
        self.isAttack = false
        self:RefreshAttackBtnState()
        self:ActionDone()
    end)
end

function M:RefreshAttackBtnState()
    local coinCnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.OVCoin)
    local isGray = self.data.currentHp <= 0 or coinCnt <= 0
    self.uiElemsBinder.attackButtonIcon.material = isGray and self.grayMat or nil
    self.uiElemsBinder.attackBtnEffect:SetActive(not isGray)
end

function M:KillTween()
    if self.hpTween then
        self.hpTween:Kill()
    end
    self.hpTween = nil
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:KillTween()
    self.ovModel:RefreshBGM()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M