--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/01/02 10:48:42
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.moGameModel = GameModules.ModelMgr:GetModel(EModelType.MOGameModel)
    self.bagPackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.shop_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
    self.activityId = nil
    self.data = nil
    self.call_back = nil
    self.ald_buy = false
end

function M:OnShow(activityId,data,call_back)
    self.activityId = activityId
    self.data = data
    self.call_back = call_back
    self.shop_list_view:UpdateListData(data)
    self.trigger_call = false
    self.moGameModel:SetShopState(false)

    for k,v in pairs(data or {}) do
        if v.leftNum == 0 then
            self.ald_buy = true
            break
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.rainMemGameShopBuy, self.OnRainMemGameShopBuy)
    Event.AddSelfListener(self, InternalEvt.rainMemGameDoneGrid,self.OnRainMemGameDoneGrid)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.call_back and self.trigger_call then
        self.call_back()
    end
end

--界面销毁
function M:OnDestroy()

end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.buyBtn,self.OnClickBuy,item_info)
end

function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if elemsBinder.animator then
        elemsBinder.animator:Update(-0.1 * data_idx)
    end
    if data.product then
        local product = data.product
        local item_cfg = Configuration.item_config[product.itemId]
        if item_cfg then
            elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            elemsBinder.icon:SetNativeSize()
            elemsBinder.num.text = product.count
            elemsBinder.name.text = item_cfg.name
            CommonHelper.SetQualitySprite(elemsBinder.frame,item_cfg,self.uiResLoaderCmptCache)
            elemsBinder.frame:SetNativeSize()
        end
    end
    if data.payment then
        local payment = data.payment
        local item_cfg = Configuration.item_config[payment.itemId]
        if item_cfg then
            elemsBinder.currency.text = payment.count
            elemsBinder.cnIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        end
    end

    if data.leftNum == 0 then
        elemsBinder.mask:SetActive(true)
    else
        elemsBinder.mask:SetActive(false)
    end
end

function M:OnClickClose()
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    if self.ald_buy then
        self.moGameModel:rainMemGameDoneGrid(self.activityId)
    else
        self.trigger_call = true
        self.uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    end
end

function M:OnClickBuy(go,item_info)
    SoundManager.PlayWithPath(EResType.Audios_mo, "mo_common", SoundType.UI)
    local data = item_info.data
    if data == nil then
        return
    end
    local game_data = self.moGameModel:GetGameData()
    if game_data == nil then
        return
    end
    local cur_num = self.bagPackModel:GetItemNum(data.payment.itemId)
    if data.payment.count > cur_num then

        local is_ex_time = false
        local act_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.RainMem)
        if act_data then
            local cur_time = act_data.currentTime
            local pass_time = Time.realtimeSinceStartup - act_data.recv_time
            if cur_time + pass_time >= act_data.endTime then
                is_ex_time = true
            end
        end
        if is_ex_time then
            CommonHelper.ShowTips(i18NStr.act_mor_hint_llp_2)
        else
            local tip = i18NStr.act_mor_hint_llp
            CommonHelper.ShowConfirm(tip,function ()
                UIHelper.ShowView(UIViewDef.Matching,false,4)
            end)
        end
        return
    end
    UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
        self.moGameModel:rainMemGameShopBuy(self.activityId,data.id,num)
    end)
end

function M:OnRainMemGameShopBuy(data,req_data)

    if UIHelper.IsViewShow(UIViewDef.ActivityShopBuy) then
        UIHelper.HideView(UIViewDef.ActivityShopBuy)
    end
    local item_id = nil
    local count = 1
    local shop_data = self.data
    for k,v in pairs(shop_data or {}) do
        if v and v.id == req_data.id then
            item_id = v.product.itemId
            count = v.product.count
            if v.leftNum > 0 then
                v.leftNum = v.leftNum - 1
            end
        end
    end
    if item_id then
        local awards = {}
        awards[1] = {itemID = item_id, num = count * req_data.num, category = 0}
        CommonHelper.ShowReward(awards)
        self.shop_list_view:ReloadDatas()
    end
    self.ald_buy = true
    self.moGameModel:SetShopState(true)
end

function M:OnRainMemGameDoneGrid()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    self.trigger_call = true
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
