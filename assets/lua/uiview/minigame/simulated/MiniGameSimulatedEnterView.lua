--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/02/17 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local cache_vec3 = Vector3.New(0, 0, 0)
local cache_vec2 = Vector2.New(0, 0)

--游戏阶段
local IconCfg = {
    [EnumDefine.TaskStatus.Finish] = "center_jiangli_jindu2_icon2",
    [EnumDefine.TaskStatus.Received] = "center_jiangli_jindu2_icon3",
    [EnumDefine.TaskStatus.Todo] = "center_jiangli_jindu2_icon"
}

local Lv2Spr = {
    [0] = "dengji5",
    [10111] = "dengji5",
    [10112] = "dengji4",
    [10113] = "dengji3",
    [10114] = "dengji2",
    [10115] = "dengji1",
}

local keepDecimalTest = function(num, n)
    if type(num) ~= "number" then
        return num    
    end
    if num - math.ceil(num) == 0 then
        return math.ceil(num)
    end
    n = n or 2
    if num < 0 then
        return -(math.abs(num) - math.abs(num) % 0.1 ^ n)
    else
        return num - num % 0.1 ^ n
    end
end

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.magicRealmModel = GameModules.ModelMgr:GetModel(EModelType.MagicRealmModel)
    self.simulatedModel = GameModules.ModelMgr:GetModel(EModelType.SimulatedModel)
    self.previewBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.rewardTipNode)
    local uiElemsBinder = self.uiElemsBinder
    self.reward_eles = {}
    for _,go in ipairs(uiElemsBinder.rewards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.reward_eles ,ele)
    end
    self.activity_id = nil
    self.is_rec_reward = false
    GameStage = self.simulatedModel:GetGameStage()
end

function M:OnShow(activityId)
    if activityId == nil then
       self:Close()
       return
    end
    self.activity_id = activityId
    self:OnGameSimsInfo()
    self.simulatedModel:gameSimsInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.homeBtn, self.OnClickHome)
    if uiElemsBinder.tipBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    end
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickStart)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rankBtn, self.OnClickRank)
    for idx,ele in ipairs(self.reward_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.item, self.OnClickGoods,idx)
    end
    
    uiElemsBinder.previewMaskEv.onPointEvent = function()
        self.uiElemsBinder.previewMask:SetActive(false)
    end
    ---------------------NET_EVENT--------------------
    Event.AddSelfListener(self, InternalEvt.gameSimsInfo, self.OnGameSimsInfo)
    Event.AddSelfListener(self, InternalEvt.gameSimsReceiveTaskAward, self.OnGameSimsReceiveTaskAward)
    Event.AddSelfListener(self, InternalEvt.simulated_settlement_close, self.OnSimulatedSettlementClose)
    Event.AddSelfListener(self, InternalEvt.gameSimsStartCareer, self.OnGameSimsStartCareer)
    Event.AddSelfListener(self, InternalEvt.simulated_game_close, self.OnSimulatedGameClose)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.magicRealmModel:xmasV2Info(self.activity_id)
end

--界面销毁
function M:OnDestroy()
  
end
--------------------------------------------------------------

function M:OnClickClose()
    self:Close()
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityMagicRealmTip,4)
end

function M:OnClickHome()
    self.magicRealmModel:ComeHome()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.MiniGameSimulatedRank,self.activity_id)
end

function M:OnClickStart()
    --判断当前所处的阶段
    local game_enter_data = self.simulatedModel:GetGameEnterData()
    if game_enter_data == nil then
        return
    end
    -- 阶段 0-4，0.开局 1.梦境的开始 2.天和之旅 3.雀士之路 4.总结
    local cur_stage = game_enter_data.stage
    if cur_stage == GameStage.GameStart then
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedStart)
    elseif cur_stage == GameStage.DreamStart then
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedStory,cur_stage)
    elseif cur_stage == GameStage.TianHeTravel then
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedBusiness)
    elseif cur_stage == GameStage.QueShiTravel then
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedStory,cur_stage)
    elseif cur_stage == GameStage.Settlement then
        --总结
        UIHelper.ShowView(UIViewDef.MiniGameSimulatedSettlement,cur_stage)
    end
    CommonHelper.GameFlowLog("activity_Xmas2023_start_click")
end

function M:OnClickGoods(go,idx)
    local game_enter_data = self.simulatedModel:GetGameEnterData()
    if game_enter_data == nil then
        return
    end
    local task_data = game_enter_data.progressList[idx]
    if task_data.status == EnumDefine.TaskStatus.Finish then
        --领奖
        self.simulatedModel:gameSimsReceiveTaskAward(task_data.id,0)
        return
    end
    local award = task_data.award[1]
    if award then
        local itemId = award.itemId
        local count = award.count
        local previewBinder = self.previewBinder
        local item_cfg = Configuration.item_config[itemId]
        if item_cfg then
            local item_type = item_cfg.type
            if item_type == EnumDefine.ItemType.Tablecloth or item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg  then
                previewBinder.icon.gameObject:SetActive(true)
                previewBinder.avatar:SetActive(false)
                previewBinder.icon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
                previewBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                previewBinder.icon:SetNativeSize()
            elseif item_type == EnumDefine.ItemType.AvatarFrame then
                --头像框
                previewBinder.avatar:SetActive(true)
                previewBinder.icon.gameObject:SetActive(false)
                CommonHelper.SetAvatarFrame(itemId,previewBinder.avatar.transform)
            else
                previewBinder.icon.gameObject:SetActive(true)
                previewBinder.avatar:SetActive(false)
                previewBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
                previewBinder.icon.transform.localScale = cache_vec3:Set(0.5, 0.5, 0.5)
                previewBinder.icon:SetNativeSize()
            end
            previewBinder.numTxt.text = count
            self.uiElemsBinder.previewMask:SetActive(true)
            local pos = go.transform.position
            pos.y = pos.y + 0.2
            previewBinder.frame.transform.position = pos
        end
    end
end
--------------------------------------------------------------

function M:OnGameSimsInfo(data,req_data)
    local game_enter_data = self.simulatedModel:GetGameEnterData()
    if game_enter_data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.scoreNum.text = game_enter_data.score
    if game_enter_data.scoreTitle and game_enter_data.scoreTitle > 0 then
        uiElemsBinder.titleImg2.gameObject:SetActive(true)
        if uiElemsBinder.scoreDf then
            uiElemsBinder.scoreDf.gameObject:SetActive(false)
        end
        local spr = LocalizationUtil.GetLanSprite(Lv2Spr[game_enter_data.scoreTitle], "ActivityMagicRealmGame", self.uiResLoaderCmptCache)
        uiElemsBinder.titleImg2.sprite = spr
        uiElemsBinder.titleImg2:SetNativeSize()
    else
        if uiElemsBinder.scoreDf then
            uiElemsBinder.scoreDf.gameObject:SetActive(true)
        end
        uiElemsBinder.titleImg2.gameObject:SetActive(false)
    end
    --修改进度显示
    local precent = math.min(game_enter_data.allTimes / game_enter_data.progressList[4].awardTimes,1)
    precent = math.min(precent,1)
    if precent > 0 and precent < 0.0001 then
        precent = 0.0001
    end
    if precent > 0 then
        uiElemsBinder.progressVal.sizeDelta = cache_vec2:Set(math.max(precent,0.01) * 909,28)  
    else
        uiElemsBinder.progressVal.sizeDelta = cache_vec2:Set(0,28)
    end

    local show_precent = precent * 100
    if  show_precent > 0 and show_precent <= 0.01 then
        show_precent = 0.01
    else
        show_precent = keepDecimalTest(precent * 100)
    end

    uiElemsBinder.serverProgressVal.text = show_precent.."%"
    self:RefreshRewards()
end

function M:OnGameSimsReceiveTaskAward(data,req_data,show_rewards)
    if show_rewards then
        CommonHelper.ShowReward(show_rewards)
    end
    self.is_rec_reward = true
    self:OnGameSimsInfo()
end

--重新请求最新的数据
function M:OnSimulatedSettlementClose()
    self.simulatedModel:gameSimsInfo()
end

function M:OnGameSimsStartCareer()
    self.simulatedModel:gameSimsInfo()
end

function M:OnSimulatedGameClose()
    self.simulatedModel:gameSimsInfo()
end

function M:RefreshRewards()
    local game_data = self.simulatedModel:GetGameEnterData()
    if game_data == nil then
        return
    end
    for idx,ele in pairs(self.reward_eles or {}) do
        local task_data = game_data.progressList[idx]
        local can_rec = task_data.status == EnumDefine.TaskStatus.Finish
        ele.icon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityMagicRealmGame",IconCfg[task_data.status])
        ele.icon:SetNativeSize()
        ele.redPoint:SetActive(can_rec)
    end
end

--------------------------------------------------------------
function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.startTxt.text = i18NStr.act_xmas2023_game_btn_001
    uiElemsBinder.serverProgressTxt.text = i18NStr.act_xmas2023_game_tip_001
    uiElemsBinder.scoreTxt.text = i18NStr.act_xmas2023_game_mark
    if uiElemsBinder.scoreDf then
        uiElemsBinder.scoreDf.text = i18NStr.act_xmas2023_game_rate_001
    end
end

return M
