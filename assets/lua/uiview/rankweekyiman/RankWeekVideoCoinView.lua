--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/6/12 19:52:39
    Comment: 
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type RankWeekYimanModel
    self.rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
    self.itemListBinder = {}
    for i,item in pairs(self.uiElemsBinder.coinLIst)do
        self.itemListBinder[i] = CommonHelper.GetUIElemBinder(item)
    end
end


function M:OnShow()
    ---@type RankYiManInfo
    self.rankYiManInfo = self.rankWeekYimanModel:GetCurVideoData()
    self:UpdataItemView()
    self:ForceRefreshLayer()
end

--订阅事件
function M:OnInitEvent()
    Event.AddSelfListener(self, NetEvt.rankYiManSendCoins, self.OnRankYiManSendCoins)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.sureBtn, self.OnClickSureBtn)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    for index,binder in pairs(self.itemListBinder)do
        UITools.AddSelfClickHandle(self, binder.coinItemGo, self.OnClickCoinImg,index)
    end
end

function M:OnRankYiManSendCoins()
    CommonHelper.ShowTips(i18NStr.RANK_YAKUMAN_COIN_REWARD_SUCCESS)
    --修改数据
    self.rankWeekYimanModel:ChangeCurVideoCoinData(self.curSendCoinNum)
    --通知视频弹窗修改投币数量
    Event.Brocast(InternalEvt.playCoinEff)
    self:Close()
end

function M:UpdataItemView()
    local curVideoSendCoins = self.rankYiManInfo.sendCoins
    if curVideoSendCoins >= 1 then
        self.uiElemsBinder.coinLIst[1]:SetActive(true)
        self.uiElemsBinder.coinLIst[2]:SetActive(false)
        self.isShowSingle = true
    else
        self.uiElemsBinder.coinLIst[1]:SetActive(true)
        self.uiElemsBinder.coinLIst[2]:SetActive(true)
        self.isShowSingle = false
    end
    self:SelectItemByIndex(1)
end

function M:SelectItemByIndex(index)
    self.curSendCoinNum = index
    if index == 1 then
        self:UpdataItemByIndex(1,true)
        self:UpdataItemByIndex(2,false)
    elseif index == 2 then
        self:UpdataItemByIndex(1,false)
        self:UpdataItemByIndex(2,true)
    end
    self.uiElemsBinder.tipsText.text = string.format(i18NStr.RANK_YAKUMAN_COIN_REWARD_TIPS,index)
end

function M:UpdataItemByIndex(index,isLight)
    local uiElemsBinder = self.itemListBinder[index]
    uiElemsBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite(self:GetItemCoinNameImg(index,isLight), "LeaderBoardWeekRank", self.uiResLoaderCmptCache)
    uiElemsBinder.iconImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", self:GetItemCoinImg(index,isLight))
    uiElemsBinder.roleNameImg:SetNativeSize()
    uiElemsBinder.iconImg:SetNativeSize()
    if isLight then
        uiElemsBinder.roleLikeDesText.text = string.format("<color=#e4ed54>"..i18NStr.RANK_YAKUMAN_COIN_NAME.." x %s</color>",index)
        uiElemsBinder.effctGo:SetActive(false)
        uiElemsBinder.effctGo:SetActive(true)
    else
        uiElemsBinder.roleLikeDesText.text = string.format("<color=#c9d1dc>"..i18NStr.RANK_YAKUMAN_COIN_NAME.." x %s</color>",index)
        uiElemsBinder.effctGo:SetActive(false)
    end
end

function M:GetItemCoinImg(index,isLight)
    if index == 1 then
        return isLight and "rankings_qban_toubi_4" or "rankings_qban_toubi_3"
    elseif index == 2 then
        return isLight and "rankings_qban_toubi_2" or "rankings_qban_toubi_1"
    end
end

function M:GetItemCoinNameImg(index,isLight)
    if index == 1 then
        return isLight and "rankings_toubi_zi_1" or "rankings_toubi_zi_1a"
    elseif index == 2 then
        return isLight and "rankings_toubi_zi_2" or "rankings_toubi_zi_2a"
    end
end

function M:OnClickCoinImg(go,index)
    self:SelectItemByIndex(index)
end

function M:OnClickSureBtn()
    local bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local coinNum = bagpackModel:GetCoinNum()
    if coinNum < self.curSendCoinNum then
        CommonHelper.ShowTips(i18NStr.SHOP_EXCHANGE_COIN_LACK)
        return
    end
    self.rankWeekYimanModel:rankYiManSendCoins(self.rankYiManInfo.id,self.curSendCoinNum)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
    for i,binder in pairs(self.itemListBinder)do
        Event.RemoveSelfListener(binder)
    end
end

function M:OnClickClose()
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

return M
