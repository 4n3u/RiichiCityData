--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/01/02 18:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.goods = {}
    for idx,go in pairs(uiElemsBinder.goods or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.goods[idx] = ele
    end
    self.awardEle = CommonHelper.GetUIElemBinder(uiElemsBinder.awardTip)
    self.dreamFoxModel = GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    self.activity_id = nil
    self.is_rec_reward = false
    self.show_award = nil
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self:PlayActBgm()
    self.dreamFoxModel:anniversary3GameInfo()
    self.dreamFoxModel:anniversary3LevelInfo()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBtn,self.OnClickRank)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,self.awardEle.goodsItem,self.OnClickGoodsTip)
    uiElemsBinder.rayCastMask.onPointEvent = function()
        if self.awardEle.go.activeSelf  then
            self.awardEle.go:SetActive(false)
        end
    end
    UITools.AddSelfClickHandle(self,uiElemsBinder.bg1,self.OnClickRtip)

    --物体goods
    for idx,ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickGoods,idx)
    end
    --网络事件
    Event.AddSelfListener(self, NetEvt.anniversary3ReceiveTaskAward, self.OnAnniversary3ReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.anniversary3GameInfo, self.OnAnniversary3GameInfo)
    Event.AddSelfListener(self, NetEvt.anniversary3GameBuyAttr, self.OnAnniversary3GameBuyAttr)

end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.DreamFoxRule)
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
end

function M:OnClickClose()
    if self.is_rec_reward then


    end
    self:Close()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.RogueLikeGameRank,self.activity_id)
end

function M:OnClickStart()
    UIHelper.ShowView(UIViewDef.RogueLikeGameReady,1,true)
end

function M:OnClickGoodsTip(go)
    if self.show_award then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.show_award, num = 1}, go.transform.position)
    end
end

function M:OnClickRtip(go)
    
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.activity_3anniv_game_item_explain_002, pos)
end

function M:OnClickGoods(go,idx)
    local game_data = self.dreamFoxModel:GetGameInfoData()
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
        local awards = {}
        for _, award_data in ipairs(award_data.awardList) do
            awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
        end
        self.dreamFoxModel:anniversary3ReceiveTaskAward(award_data.id,2,awards)
        return
    end

    local award = award_data.awardList[1]
    if award == nil then
        return 
    end

    self.show_award = award.itemId

    local cfg = Configuration.item_config[award.itemId]
    if cfg then
        local awardEle = self.awardEle
        awardEle.go.transform.position = go.transform.position
        awardEle.go:SetActive(true)
        awardEle.progress.text = 25*idx.."%"
        local elemsBinder = CommonHelper.GetUIElemBinder(awardEle.goodsItem)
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
        elemsBinder.maskFlag:SetActive(status >= EnumDefine.TaskStatus.Received)
    end
end

function M:OnClose()
    
end

--界面销毁
function M:OnDestroy()
end

function M:OnAnniversary3GameInfo(data,req_data)

    local game_data = self.dreamFoxModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    local levelList = game_data.levelList
    local uiElemsBinder = self.uiElemsBinder
    local progressList = game_data.progressList
    uiElemsBinder.score.text = game_data.score
    local max_time = progressList[#progressList].awardTimes
    local cur_time = game_data.allTimes
    local prcent = cur_time / max_time
    uiElemsBinder.fill.fillAmount = prcent
    uiElemsBinder.currencyNum.text = game_data.coins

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
            ele.fX_Sparks:SetActive(true)
            ele.redPoint:SetActive(true)
        else
            ele.fX_Sparks:SetActive(false)
            ele.redPoint:SetActive(false)
        end
        ele.closeImg:SetNativeSize()
    end
end

function M:OnAnniversary3GameBuyAttr()
    self.dreamFoxModel:anniversary3GameInfo()
end

function M:OnAnniversary3ReceiveTaskAward(data,req_data,rewards)
    --刷新数据
    self.dreamFoxModel:anniversary3GameInfo()
    self.dreamFoxModel:anniversary3Info()
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    activityModel:activityList()
    self.is_rec_reward = true
end

function M:PlayActBgm()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.highestTxt.text = i18NStr.activity_3anniv_game_tip_002
    uiElemsBinder.pgName.text = i18NStr.activity_3anniv_game_tip_001
    uiElemsBinder.startTxt.text = i18NStr.activity_3anniv_game_btn_003


    local awardEle = self.awardEle
    awardEle.progressTxt.text = i18NStr.activity_3anniv_game_tip_004
end

return M
