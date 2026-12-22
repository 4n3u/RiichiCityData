local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local firstEnterGuideKey = "kj_game_first_enter_guide"

-- 绑定小游戏入口预设。
function M:OnBindVariable()
    self.uiElemsBinder = self.uiElemsBinder
end

-- 初始化入口模型、奖励组件及资源加载器。
function M:OnInit()
    ---@type KJGameModel
    self.model = GameModules.ModelMgr:GetModel(EModelType.KJGameModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.kjModel = GameModules.ModelMgr:GetModel(EModelType.KJModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.goods = {}
    for index, go in ipairs(self.uiElemsBinder.goods) do
        self.goods[index] = CommonHelper.GetUIElemBinder(go)
    end
    self.awardEle = CommonHelper.GetUIElemBinder(self.uiElemsBinder.awardTip)
end

-- 显示入口，查询活动进度和玩法开放信息，并检查首次引导。
function M:OnShow(activityId, startMatching)
    self.activityId = activityId or self.model:ResolveActivityId()
    self.model.activityId = self.activityId
    self.waitSign = startMatching == true
    self.uiElemsBinder.startBtn:SetActive(false)
    self.awardEle.go:SetActive(false)
    self:RefreshCurrency()
    self:RefreshMatch()
    -- 活动列表可能尚未到达，不能发送缺失 activityId 的活动请求。
    if self.activityId then
        self.model:kjGameInfo(self.activityId)
    end
    self.model:purgatoryGameInfo()
end

-- 注册入口交互及服务端事件。
function M:OnInitEvent()
    local ui = self.uiElemsBinder
    UITools.AddSelfClickHandleSafe(self, ui.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.homeBtn, self.OnClickClose)
    UITools.AddSelfClickHandleSafe(self, ui.rankBtn, self.OnClickRank)
    UITools.AddSelfClickHandleSafe(self, ui.startBtn, self.OnClickStart)
    UITools.AddSelfClickHandleSafe(self, ui.currencyBg, self.OnClickCurrency)
    for index, item in ipairs(self.goods) do
        UITools.AddSelfClickHandleSafe(self, item.go, self.OnClickGoods, index)
    end
    ui.rayCastMask.onPointEvent = function()
        if self.awardEle.go.activeSelf then
            self.awardEle.go:SetActive(false)
        end
    end
    UITools.AddSelfClickHandleSafe(self, ui.tipBtn, self.OnClickGuide)
    UITools.AddSelfClickHandleSafe(self, ui.helpBtn, self.OnClickRule)
    Event.AddSelfListener(self, NetEvt.kjPurgatoryGameInfo, self.OnKjGameInfo)
    Event.AddSelfListener(self, NetEvt.kjPurgatoryReceiveTask, self.OnKjReceiveTask)
    Event.AddSelfListener(self, NetEvt.purgatoryGameInfo, self.OnPurgatoryGameInfo)
    Event.AddSelfListener(self, NetEvt.purgatoryGameSign, self.RefreshMatch)
    Event.AddSelfListener(self, NetEvt.purgatoryGameCancel, self.OnPurgatoryGameCancel)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.NET_CMD_LOGIN_BACK, self.OnLoginBack)
end

-- 打开玩法引导。
function M:OnClickGuide()
    UIHelper.ShowView(UIViewDef.KJGameGuide)
end

-- 打开玩法规则。
function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.KJGameRule)
end

-- 解除事件监听。
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    self.uiElemsBinder.rayCastMask.onPointEvent = nil
end

-- 短线重连后服务端已取消匹配，清除本地状态并刷新入口信息。
function M:OnLoginBack()
    self.model:ResetMatching()
    self.waitSign = false
    self:RefreshMatch()
    self.model:purgatoryGameInfo()
end

-- 更新多语言资源。
function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

-- 关闭入口。
function M:OnClickClose()
    self.kjModel:Request_KJActivityInfo(self.activity_id)
    self:Close()
end

-- 打开当前活动的排行榜。
function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.KJGameRank, self.activityId)
end

-- 刷新玩法信息后报名，匹配中则取消报名。
function M:OnClickStart()
    if self.model.matchID then
        self.model:purgatoryGameCancel()
    else
        self.waitSign = true
        self.model:purgatoryGameInfo()
    end
end

-- 显示活动货币数量。
function M:RefreshCurrency()
    local count = self.bagpackModel:GetItemNum(EnumDefine.ItemID.KJActCoin)
    self.uiElemsBinder.currecnyNum.text = FormatUtil.FormatAmout7(count)
end

-- 显示活动货币说明。
function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_" .. EnumDefine.ItemID.KJActCoin], pos)
end

-- 刷新报名按钮状态。
function M:RefreshMatch()
    local isMatching = self.model.matchID ~= nil
    self.uiElemsBinder.startTxt.text = isMatching and i18NStr.Kj_Game_Entrance_Match or i18NStr.Kj_Game_Entrance_Button
end

-- 展示进度奖励状态。
---@param data commonGameInfo
function M:RefreshProgress(data)
    self.progressData = data
    local list = data.progressList
    local maxTimes = list[#list] and list[#list].awardTimes or 0
    local ratio = maxTimes > 0 and math.min(1, data.allTimes / maxTimes) or 0
    self.uiElemsBinder.progress.text = string.format("%.1f%%", math.floor(ratio * 1000) / 10)
    self.uiElemsBinder.fill.fillAmount = ratio
    for index, item in ipairs(self.goods) do
        local reward = list[index]
        local status = reward and reward.status
        item.normal:SetActive(status ~= EnumDefine.TaskStatus.Finish and status ~= EnumDefine.TaskStatus.Received)
        item.finish:SetActive(status == EnumDefine.TaskStatus.Finish)
        item.rewarded:SetActive(status == EnumDefine.TaskStatus.Received)
        item.redPoint:SetActive(status == EnumDefine.TaskStatus.Finish)
        --item.spark_FX:SetActive(status == EnumDefine.TaskStatus.Finish)
    end
end

-- 可领取奖励直接领取，其余状态展示奖励详情。
function M:OnClickGoods(go, index)
    local reward = self.progressData and self.progressData.progressList[index]
    if not reward then return end
    if reward.status == EnumDefine.TaskStatus.Finish then
        self.model:kjReceiveTask(self.activityId, reward.id)
        return
    end
    local award = reward.awardList[1]
    local cfg = award and Configuration.item_config[award.itemId]
    if not cfg then return end
    self.awardEle.go.transform.position = go.transform.position
    self.awardEle.go:SetActive(true)
    self.awardEle.tipsText2.text = tostring(reward.rate) .. "%"
    local goods = CommonHelper.GetUIElemBinder(self.awardEle.goodsItem)
    goods.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
    goods.icon:SetNativeSize()
    goods.numTxt.text = tostring(award.count)
end

-- 入口活动进度响应。
---@param data commonGameInfo
---@param request commonReq
function M:OnKjGameInfo(data, request)
    if request.activityId == self.activityId then
        self:RefreshProgress(data)
    end
end

-- 领取奖励后重新获取进度。
---@param data Award[]|nil
---@param request commonReceiveTaskAwardReq
function M:OnKjReceiveTask(data, request)
    if request.activityId == self.activityId then
        self.awardEle.go:SetActive(false)
        self.model:kjGameInfo(self.activityId)
        self.activityModel:activityList()
        self.kjModel:Request_KJActivityInfo(self.activity_id)
    end
end

-- 获取玩法开放状态，并处理待报名操作。
---@param data purgatoryGameInfoData|nil 未开放时没有 data。
function M:OnPurgatoryGameInfo(data)
    self.uiElemsBinder.startBtn:SetActive(data ~= nil)
    if self.waitSign then
        self.waitSign = false
        if data then
            self.model:purgatoryGameSign(data.configId)
        end
    end
end

-- 匹配期间活动可能结束，取消后重新确认玩法是否开放。
function M:OnPurgatoryGameCancel()
    self:RefreshMatch()
    self.model:purgatoryGameInfo()
end

return M
