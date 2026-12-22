--[[
    %@des
]]
local SimpleListView = require "UIView/Common/SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local cache_vec3 = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DreamFoxShopViewBinder
---@field roleClick UnityEngine.GameObject
---@field msgBg UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field fireCurrency UnityEngine.GameObject
---@field shopItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field msgContent UnityEngine.UI.Text
---@field activityTimeText UnityEngine.UI.Text
---@field refershTimeText UnityEngine.Component
---@field fireCurrencyCount UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DreamFoxShopViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------


local role_sound_map = {
    [1] = "sound_content_10029_8005",
    [2] = "sound_content_10029_8006",
    [3] = "sound_content_10029_8003",
}

local role_sound_id_map = {
    [1] = 8005,
    [2] = 8006,
    [3] = 8003,
}

---物品名字去掉前缀
local get_goods_short_name= function(origin_name,split_char)
    if origin_name == nil  then
        return
    end
    local names = string.split(origin_name, split_char)
    if #names > 1 then
        local res = names[2]
        for i = 3,#names do
            res = res..split_char..names[i]
        end
        return  FormatUtil.Trim(res)
    end
    return names[1]
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DreamFoxModel
    self.dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.normalShopList = SimpleListView.new(self.uiElemsBinder.content, self.uiElemsBinder.shopItem, self.OnInitShopItem, self.OnUpdateShopItem, self)
end

function M:OnShow()
    self.showRoleId = 10029
    self.curConentIndex = math.random(1,3)
    self.timerTable = TimerTable.new()
    self.dreamFoxModel:anniversary3ShopInfo()
    self:CheckPlayMsg()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fireCurrency, self.OnClickFireCurrency)
    UITools.AddSelfClickHandle(self, uiElemsBinder.roleClick, self.OnClickRole)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnFireNumChange)
    Event.AddSelfListener(self, NetEvt.anniversary3ShopInfo, self.RefershView)
    Event.AddSelfListener(self, NetEvt.anniversary3ShopBuy, self.OnRefershShop)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:CheckPlayMsg()
    self:ShowMsgConent(7001,"sound_content_10029_7001")
end


function M:ShowMsgConent(voiceId,conentStrs)
    local roleId = self.showRoleId
    local voiceId = voiceId or role_sound_id_map[self.curConentIndex]
    SoundManager.StopAudioByType(SoundType.Voice)
    SoundManager.PlayWithRole(roleId,0,0, voiceId, SoundType.Voice)

    local strConent = conentStrs or role_sound_map[self.curConentIndex]
    local conentStr = i18NStr[strConent]
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
    self.hide_msg_timer = self.timerTable:Append(function()
        self.uiElemsBinder.msgBg:SetActive(false)
    end, 5, -1)
    local msg_content = conentStr
    if msg_content ~= nil then
        self.uiElemsBinder.msgBg:SetActive(true)
        self.uiElemsBinder.msgContent.text = msg_content
    else
        self.uiElemsBinder.msgContent.text = ""
    end
end


function M:OnClickRole()
    self.curConentIndex = self.curConentIndex and self.curConentIndex or 1
    self.curConentIndex = self.curConentIndex + 1
    local conentStr = role_sound_map[self.curConentIndex]
    if not conentStr then
        self.curConentIndex = 1
    end
    self:ShowMsgConent()
end

function M:RefershView()
    ---@type DreamFoxShopInfo[]
    self.dreamFoxShopInfos = self.dreamFoxModel:GetDreamFoxShopInfos()

    local sortShopList = self:SortShopList(self.dreamFoxShopInfos)
    self.normalShopList:UpdateListData(sortShopList)

    --货币刷新
    self:OnFireNumChange()
end


function M:SortShopList(shopList)
    ---@param a DreamFoxShopInfo
    ---@param b DreamFoxShopInfo
    table.sort(shopList,function(a, b)
        local aLeftNone = a.leftNum == 0
        local bLeftNone = b.leftNum == 0
        if aLeftNone then
            if bLeftNone then
                return a.id < b.id
            end
            return false
        end
        if bLeftNone then
            return true
        end
        if b.product.itemId == 34005 then
            if a.product.itemId == 34005 then
                return a.id < b.id
            end
            return true
        elseif a.product.itemId == 34005 then
            return false
        end
        local paymentCountA = a.payment.count
        local paymentCountB = b.payment.count
        if paymentCountA ~= paymentCountB then
            return paymentCountA > paymentCountB
        end
        return a.id < b.id
    end)
    return shopList
end

function M:OnRefershShop()
    self.dreamFoxModel:anniversary3ShopInfo()
end

function M:OnFireNumChange()
    local expTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.DreamFoxFire)
    self.uiElemsBinder.fireCurrencyCount.text = expTextNum --self.dreamFoxModel:GetDreamFoxFireDesc(expTextNum)
end


function M:OnClickShopItem(go,item_info)
    --弹出购买弹窗
    ---@type DreamFoxShopInfo
    local data = item_info.data
    if data then
        if data.leftNum <= 0 then
            CommonHelper.ShowTips(i18NStr.SOLD_OUT)
        else
            UIHelper.ShowView(UIViewDef.ActivityShopBuy,data,function(num,item_id)
                local rewards = {}
                ---@type Award
                local reward = {}
                reward.count = num
                reward.itemId = data.product.itemId
                reward.category = data.product.category
                table.insert(rewards,reward)
                self.dreamFoxModel:anniversary3ShopBuy(data.id,num,rewards)
                UIHelper.HideView(UIViewDef.ActivityShopBuy)
            end)
        end
    end
end

function M:OnClickGoodsItem(go,item_info)
    ---@type DreamFoxShopInfo
    local data = item_info.data
    if data then
        local id = data.product.itemId
        local num = 1
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:OnInitShopItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.shopItem, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self,elemsBinder.prizeBtn, self.OnClickShopItem, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.previewBtn, self.OnClickPreview, item_info)
    --UITools.AddSelfClickHandle(self,elemsBinder.goodsItem,self.OnClickGoodsItem,item_info)
end

---@param data TransformerExchangeItemInfoData
function M:OnUpdateShopItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local itemId = data.product.itemId
    local item_cfg = Configuration.item_config[itemId]
    --data.payment.itemId = EnumDefine.ItemID.FLHSHelp
    local paymentItem_cfg = Configuration.item_config[data.payment.itemId]
    local goods = elemsBinder.goodsItem
    if item_cfg then
        elemsBinder.shopIcon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.shopIcon:SetNativeSize()
        --[[local item_type = item_cfg.type
        if item_type == EnumDefine.ItemType.Tablecloth then
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SpecialEffect or item_type == EnumDefine.ItemType.LiZhiEffect then
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        elseif item_type == EnumDefine.ItemType.SceneEffect or item_type == EnumDefine.ItemType.HallBg then
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(0.96, 0.96, 0.96)
        else
            elemsBinder.shopIcon.transform.localScale = cache_vec3:Set(1, 1, 1)
        end]]
        local item_type = item_cfg.type
        local short_name = item_cfg.name
        local split_char = LocalizationUtil.GetLanguage() == LanguageType.English and "-" or "・"
        if CommonHelper.IsEquip(item_type) then
            short_name = get_goods_short_name(item_cfg.name,split_char)
        end
        elemsBinder.name.text = short_name
        elemsBinder.price.text = data.payment.count

        --是否需要预览按钮
        local preview_type = CommonHelper.CheckPreviewType(item_type)
        elemsBinder.previewBtn:SetActive(preview_type == 2)
    end
    local remainValue = data.leftNum
    local remainStr = remainValue
    if remainValue <= 0 then
        remainStr = string.format("<color=#D22817>%s</color>",remainValue)
    end
    if data.monthRefresh then
        elemsBinder.remainiShowText.text = i18NStr.EXCHANGE_LEFT_MONTH_NUM..remainStr
    else
        elemsBinder.remainiShowText.text = i18NStr.THE_REMAINDER..remainStr
    end
    elemsBinder.paymentImg.sprite = self.uiResLoaderCmptCache:LoadItem(paymentItem_cfg.icon)
    elemsBinder.paymentImg:SetNativeSize()

    --是否已经兑换完了
    if remainValue <= 0 then
        --兑换完了
        elemsBinder.prizeBtn:SetActive(false)
        elemsBinder.lock:SetActive(true)
        elemsBinder.lockTxt.text = i18NStr.SOLD_OUT
    else
        elemsBinder.prizeBtn:SetActive(true)
        elemsBinder.lock:SetActive(false)
    end
end

function M:OnClickPreview(go,item_info)
    local data = item_info.data
    local itemId = data.product.itemId
    CommonHelper.ShowEquiPreview(itemId,data)
end


function M:OnClickClose()
    self.dreamFoxModel:anniversary3Info()
    self:Close()
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.RogueLikeGameGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DreamFoxRule)
end

function M:OnClickFireCurrency(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr.act_3anniv_help_001, pos)
end


function M:OnClose()
    if self.hide_msg_timer ~= nil then
        self.hide_msg_timer:Stop()
        self.hide_msg_timer = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.activityTimeText.text = DateUtil.TransLocalTimeByStr(i18NStr.act_3anniv_time)
    self.uiElemsBinder.activityTipsText.text = i18NStr.act_3anniv_title_sub
end

return M
