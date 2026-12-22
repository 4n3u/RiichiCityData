--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/01/02 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.goods = {}
    for idx,go in pairs(uiElemsBinder.rewards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.goods[idx] = ele
    end
    self.awardEle             = CommonHelper.GetUIElemBinder(uiElemsBinder.rewardTipNode)
    self.bagpackModel         = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.anniversary35rdModel = GameModules.ModelMgr:GetModel(EModelType.Anniversary35rdModel)
    self.bleedMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.BleedMahjongModel)
    self.lobbyModel           = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    self.activity_id          = nil
    self.is_rec_reward        = false
    self.show_award           = nil
    self.timerTable           = nil
    self.online_count         = 0
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.timerTable  = TimerTable.new()
    self.anniversary35rdModel:anniversary35GameInfo(self.activity_id)
    self:PlayActBgm()
    self:OnCurrencyChange()
    self:RefreshStartBtnState()
    self.bleedMahjongModel:readBleedingGame()
    self.timerTable:Append(function ()
        --5s刷新一次人数变化
        self.bleedMahjongModel:readBleedingGame()
    end,5,-1)

    local is_first_enter = self.anniversary35rdModel:IsFirstEnterGame()
    if is_first_enter then
        UIHelper.ShowView(UIViewDef.Anniversary35rdGuide)
        self.anniversary35rdModel:FirstEnterGameDone()
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyBg, self.OnClickCurrency)
    uiElemsBinder.previewMaskEv.onPointEvent = function()
        uiElemsBinder.previewMask:SetActive(false)
    end

    --物体goods
    for idx,ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self,ele.item,self.OnClickGoods,idx)
    end
    --网络事件
    Event.AddSelfListener(self, NetEvt.anniversary35ReceiveTaskAward, self.OnAnniversary35ReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.anniversary35GameInfo, self.OnAnniversary35GameInfo)
    Event.AddSelfListener(self, NetEvt.bleedingGameSign, self.OnBleedingGameSign)
    Event.AddSelfListener(self, NetEvt.bleedingGameCancel,self.OnBleedingGameCancel)
    Event.AddSelfListener(self, NetEvt.readBleedingGame, self.OnReadBleedingGame)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCurrencyChange)   
    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.Anniversary35rdRule)
    CommonHelper.GameFlowLog("activity_35rd_game_info_display")
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.Anniversary35rdGuide)
    CommonHelper.GameFlowLog("activity_35rd_info_display")
end

function M:OnClickClose()
    if self.is_rec_reward then
        self.anniversary35rdModel:anniversary35Info(self.activity_id)
    end
    self:Close()
end

function M:OnClickStart()
    local is_matching = self.lobbyModel:IsBleedMahjongMatch()
    if is_matching then
        --取消匹配
        self.bleedMahjongModel:readBleedingGame()
        local bleedMahjongMatchStatusData = self.lobbyModel:GetBleedMahjongStatus()
        if bleedMahjongMatchStatusData and bleedMahjongMatchStatusData.is_matching then
            self.bleedMahjongModel:bleedingGameCancel(bleedMahjongMatchStatusData.matchID, bleedMahjongMatchStatusData.configID)
        end
    else
        GameModules.ModelMgr:GetModel(EModelType.Broadcast):ClearOfficeMatchingChangeData()
        self.bleedMahjongModel:bleedingGameSign("bvgn113gm5c5il7c48bg1")
        self.bleedMahjongModel:readBleedingGame()
    end
    CommonHelper.GameFlowLog("activity_35rd_game_start")
    
end

function M:OnClickCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    pos.x = pos.x - 0.15
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.item_des_10090, pos)
end

function M:OnClickGoodsTip(go)
    
    if self.show_award then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.show_award, num = 1}, go.transform.position)
    end
end

function M:OnClickGoods(go,idx)

    local uiElemsBinder = self.uiElemsBinder
    local game_data = self.anniversary35rdModel:GetGameData()
    if game_data == nil then
        return
    end
    local progressList = game_data.progressList

    local award_data = progressList[idx]
    if award_data == nil then
        return 
    end

    --是否可以领取
    local status = award_data.status
    if status == EnumDefine.TaskStatus.Finish then
        self.anniversary35rdModel:anniversary35ReceiveTaskAward(self.activity_id,award_data.id,1)
        return
    end

    local award = award_data.awardList[1]
    if award == nil then
        return 
    end

    self.show_award = award.itemId

    local cfg = Configuration.item_config[award.itemId]
    if cfg and award.category == 0 then
        uiElemsBinder.previewMask:SetActive(true)
        local awardEle = self.awardEle
        awardEle.go.transform.position = go.transform.position
        awardEle.go:SetActive(true)

        local elemsBinder = awardEle
        if cfg.type == EnumDefine.ItemType.AvatarFrame then
            if elemsBinder.avatarFrame ~= nil then
                local scale = Vector3.New(0.7,0.7, 0.7)
                CommonHelper.SetAvatarFrame(award.itemId,elemsBinder.avatarFrame.transform,nil,scale)
            end
            elemsBinder.icon.gameObject:SetActive(false)
        else
            elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.numTxt.text = award.count
        if cfg.frame == nil or cfg.frame == "" then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
        else
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg.frame)
        end
    elseif  award.category == 4 then
        local title_cfg = Configuration.title_config[award.itemId]
        if title_cfg then
            UIHelper.ShowView(UIViewDef.TitleTipsPanel, award.itemId, go.transform.position)
        end     
    end
end

function M:OnClose()
    
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

--刷新货币数量
function M:OnCurrencyChange()
    local uiElemsBinder = self.uiElemsBinder
    local cnt = self.bagpackModel:GetItemNum(EnumDefine.ItemID.Anni35rdAct)
    uiElemsBinder.currencyNum.text = FormatUtil.FormatThreeNum(cnt)
end


function M:OnAnniversary35GameInfo(data,req_data)

    local game_data = self.anniversary35rdModel:GetGameData()
    if game_data == nil then
        return
    end
    local levelList = game_data.levelList
    local uiElemsBinder = self.uiElemsBinder
    local progressList = game_data.progressList

    local max_time = progressList[#progressList].awardTimes
    local cur_time = game_data.allTimes
    local prcent = cur_time / max_time
    uiElemsBinder.progressVal.fillAmount = prcent
    uiElemsBinder.serverProgressVal.text = math.floor((prcent * 100)).."%"
    for idx,ele in pairs(self.goods or {}) do
        local item = progressList[idx]
        if item.status == EnumDefine.TaskStatus.Received then
            ele.open:SetActive(true)
            ele.close:SetActive(false)
        else
            ele.open:SetActive(false)
            ele.close:SetActive(true)
        end
        if item.status == EnumDefine.TaskStatus.Finish then
            ele.redPoint:SetActive(true)
            ele.spark_fx:SetActive(true)
        else
            ele.redPoint:SetActive(false)
            ele.spark_fx:SetActive(fale)
        end
    end
end

function M:OnAnniversary35ReceiveTaskAward(data,req_data,rewards)
    --刷新数据
    self.is_rec_reward = true
    if rewards then

        local has_title = false
        for k,v in pairs(rewards or {}) do
            if v.category == EnumDefine.Category.Title then
                has_title = true  
                break
            end
        end
        if not has_title then
           CommonHelper.ShowReward(rewards)
        end
    end
    self:OnAnniversary35GameInfo()
end

function M:OnBleedingGameSign()
    self:RefreshStartBtnState()
end

function M:OnBleedingGameCancel()
    self.bleedMahjongModel:readBleedingGame()
    self:RefreshStartBtnState()
end

function M:OnReadBleedingGame(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    if data == nil then
        return
    end
    local sdata = data[1]
    self.online_count = sdata.onlineNum
    uiElemsBinder.numbers.text = self.online_count
end

function M:RefreshStartBtnState()
    local uiElemsBinder = self.uiElemsBinder
    local is_matching = self.lobbyModel:IsBleedMahjongMatch()
    if is_matching then
        uiElemsBinder.startTxt.text = i18NStr.activity_3_5anniv_btn_010
    else
        uiElemsBinder.startTxt.text = i18NStr.activity_3_5anniv_btn_009
    end
end

function M:PlayActBgm()


end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
