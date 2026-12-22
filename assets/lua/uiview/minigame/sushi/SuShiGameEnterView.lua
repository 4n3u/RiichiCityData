--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/18 18:20:11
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
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.sushiGameModel = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    ---@type GHLycorisModel
    self.gHLycorisModel = GameModules.ModelMgr:GetModel(EModelType.GHLycorisModel)
    self.activity_id = 351001
    self.is_rec_reward = false
    self.show_award = nil
end

function M:OnShow(activity_id)
    self.sushiGameModel:InitCfg()
    self.activity_id = activity_id or self.activity_id
    self.sushiGameModel:gameCanteenInfo(self.activity_id)
    self.sushiGameModel:gameCanteenUserItemInfo(self.activity_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.tipBtn,self.OnClickTip)
    -- UITools.AddSelfClickHandle(self,uiElemsBinder.helpBtn,self.OnClickHelp)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.rankBtn,self.OnClickRank)
    UITools.AddSelfClickHandle(self,uiElemsBinder.startBtn,self.OnClickStart)
    UITools.AddSelfClickHandle(self,uiElemsBinder.shopBtn,self.OnClickShop)
    UITools.AddSelfClickHandle(self,self.awardEle.goodsItem,self.OnClickGoodsTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.currencyBg,self.OnClickRtip)

    uiElemsBinder.rayCastMask.onPointEvent = function()
        if self.awardEle.go.activeSelf  then
            self.awardEle.go:SetActive(false)
        end
    end
    --物体goods
    for idx,ele in pairs(self.goods or {}) do
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickGoods,idx)
    end
    --网络事件
    Event.AddSelfListener(self, NetEvt.gameCanteenReceiveTaskAward, self.OnGameCanteenReceiveTaskAward)
    Event.AddSelfListener(self, NetEvt.gameCanteenInfo, self.OnGameCanteenInfo)
    Event.AddSelfListener(self, NetEvt.gameCanteenUserItemInfo, self.OnGameCanteenUserItemInfo)
    Event.AddSelfListener(self, InternalEvt.on_sushi_game_ctrl, self.OnSuShiGameExit)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.SuShiGameGuide)
end

function M:OnClickHelp()
 
end

function M:OnClickClose()
    self.gHLycorisModel:ghActivityInfo()
    self.activityModel:activityList()
    self:Close()
end

function M:OnClickRank()
    UIHelper.ShowView(UIViewDef.SuShiGameRank,self.activity_id)
end

function M:OnClickStart()
    local shop_data = self.sushiGameModel:GetShopData()
    if shop_data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.SuShiGameMain,self.activity_id)
end

function M:OnClickShop()
    UIHelper.ShowView(UIViewDef.SuShiLevelUp,self.activity_id)
end

function M:OnClickGoodsTip(go)
    if self.show_award then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = self.show_award, num = 1}, go.transform.position)
    end
end

function M:OnClickRtip(go)
    
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    -- UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.activity_3anniv_game_item_explain_002, pos)
end

function M:OnClickGoods(go,idx)
    local game_data = self.sushiGameModel:GetGameInfoData()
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
        for _, award_data in ipairs(award_data.award) do
            awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
        end
        self.sushiGameModel:gameCanteenReceiveTaskAward(self.activity_id,award_data.id,2,awards)
        return
    end


    local award = award_data.award[1]
    if award == nil then
        return 
    end

    self.show_award = award.itemId
    local cfg = Configuration.item_config[award.itemId]
    if cfg then
        local awardEle = self.awardEle
        local pos =  go.transform.position
        pos.x = pos.x - 0.06
        awardEle.go.transform.position = pos
        awardEle.go:SetActive(true)
        awardEle.pgName.text = 25 * idx .."%"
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

function M:OnSuShiGameExit(state)
    if state == 5 then
        self.sushiGameModel:gameCanteenInfo(self.activity_id) 
    elseif state == 3 then
        UIHelper.HideView(UIViewDef.SuShiGameMain)
        UIHelper.ShowView(UIViewDef.SuShiGameMain,self.activity_id)
    end
end

function M:OnGameCanteenUserItemInfo()
    local uiElemsBinder = self.uiElemsBinder
    local shop_data = self.sushiGameModel:GetShopData()
    if shop_data == nil then
        return
    end
    local game_data = self.sushiGameModel:GetGameInfoData()
    if game_data == nil then
        return
    end
    local redPoint = false
    local curreny = game_data.coins
    for k,v in pairs(shop_data.itemList or {}) do
        if v.itemId ~= 101 and v.level < v.maxLevel and curreny >= v.nextUpgradeNeed then
            redPoint = true
            break
        end
    end
    uiElemsBinder.redPoint:SetActive(redPoint)
end

function M:OnGameCanteenInfo(data,req_data)

    local game_data = self.sushiGameModel:GetGameInfoData()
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
    uiElemsBinder.currecnyNum.text = game_data.coins
    uiElemsBinder.progress.text = math.floor(prcent * 100).."%"

    for idx,ele in pairs(self.goods or {}) do
        local item = progressList[idx]
        if item.status == EnumDefine.TaskStatus.Received then
            ele.normal:SetActive(false)
            ele.finish:SetActive(false)
            ele.rewarded:SetActive(true)
            ele.redPoint:SetActive(false)
            ele.spark_FX:SetActive(false)
        elseif item.status == EnumDefine.TaskStatus.Finish then
            ele.normal:SetActive(false)
            ele.finish:SetActive(true)
            ele.rewarded:SetActive(false)
            ele.redPoint:SetActive(true)
            ele.spark_FX:SetActive(true)
        else
            ele.normal:SetActive(true)
            ele.finish:SetActive(false)
            ele.rewarded:SetActive(false)
            ele.redPoint:SetActive(false)
            ele.spark_FX:SetActive(false)
        end
    end

    self:OnGameCanteenUserItemInfo()
end

function M:OnGameCanteenReceiveTaskAward(data,req_data,rewards)
    --刷新数据
    self.sushiGameModel:gameCanteenInfo(self.activity_id)
    self.gHLycorisModel:ghActivityInfo()
    self.activityModel:activityList()
    self.is_rec_reward = true
end

function M:PlayActBgm()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.highestTxt.text = i18NStr.act_gh_cook_tips_01
    uiElemsBinder.pgName.text = i18NStr.act_gh_cook_tips_02
    local awardEle = self.awardEle
    awardEle.pgTitle.text = i18NStr.activity_2_5anniv_tip_013
end

return M
