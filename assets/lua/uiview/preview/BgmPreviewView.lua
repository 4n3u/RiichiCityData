--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/7/13 16:41:49
    Comment: 
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local get_time_desc = function(time)
    local minutes = math.floor((time / 60 % 60))
    local seconds = math.floor((time % 60))
    return string.format("%.2d:%.2d", minutes, seconds)
end

local get_time_step = function(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d, h, m, s
end

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.buyBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.btnLayout)
    uiElemsBinder.stopBtn:SetActive(false)
    uiElemsBinder.playBtn:SetActive(true)
    self.cur_play_time = 0
    self.is_playing = false
    self.playing_timer = nil
    self.own_product_info = nil
    self.delay_timer = nil
    self.buyNum = 1
    self.isDowning = false
end

function M:OnShow(id, product_info)
    self.isDowning = false
    local item_cfg = Configuration.item_config[id]
    self.sound_res = "bg_match_win"
    if item_cfg then
        self.sound_res = item_cfg.res_name
    end
    log("the product_info is %s", TableUtil.ToString(product_info))

    self:OnClickUncycle()

    self.product_info = product_info
    self.timerTable = TimerTable.new()
    local uiElemsBinder = self.uiElemsBinder
    local sound_clip = SoundManager.GetSound(self.sound_res)
    self.clip_time = sound_clip.length
    local sprite = self.uiResLoaderCmptCache:LoadItem("icon_record_"..id)
    local spriteBg = self.uiResLoaderCmptCache:LoadItem("icon_record_bg_"..id)
    uiElemsBinder.bgmIcon.sprite = sprite
    uiElemsBinder.bgmBg.sprite = spriteBg
    self:RefreshPlayingTime()
    uiElemsBinder.bgmName.text = i18NStr["item_name_" .. id]
    uiElemsBinder.bgmDesc.text = i18NStr["item_des_" .. id]
    if product_info then
        CommonHelper.GameFlowLog("bgm_play_shop_pop_display", product_info.productID)
        self.shopModel:getProductInfo(product_info.productID)
    else
        CommonHelper.GameFlowLog("bgm_play_bag_pop_display", id)
    end

    self.uiElemsBinder.iocnAnim.enabled = false
    self:RefreshBagInfo()
    self:OnClickPlay()
end

function M:RefreshBagInfo()
    local data = self.product_info
    if data == nil then
        self.uiElemsBinder.btnLayout:SetActive(false)
        return
    end
    self.uiElemsBinder.btnLayout:SetActive(true)
    local buyBinder = self.buyBinder
    --有礼包信息
    if data.discountBag and data.discountBag[1] and data.discountBag[1].discountGiftBagInfo and data.discountBag[1].discountGiftBagInfo[1] then
        local discountGiftBagInfo = data.discountBag[1].discountGiftBagInfo[1]
        buyBinder.buyGiftPrice1.text = discountGiftBagInfo.realCurrencyNum
        buyBinder.buyGiftPrice2.text = discountGiftBagInfo.fullCurrencyNum
        buyBinder.onlyBuyDes.text = i18NStr.SHOP_BUY_TIPS_ONLYBGM
        buyBinder.buyBtn:SetActive(false)
        --确定有礼包存在了
        if data.isExchangeLimit then
            buyBinder.ownBtn:SetActive(true)
        else
            local has_discount = #discountGiftBagInfo.hasItemList <= 0
            buyBinder.buyGiftPriceDes.text = i18NStr.SHOP_BUY_TIPS_PACK
            buyBinder.onlyBuyPrice.text = data.currencyNum
            buyBinder.discountGo:SetActive(has_discount)
            buyBinder.onlyBuyBtn:SetActive(true)
            buyBinder.buyGiftBtn:SetActive(true)
        end

        if discountGiftBagInfo.endTime > 0 then
            local leftTime = discountGiftBagInfo.endTime - CommonHelper.GetCurrSrvTime()
            if leftTime > 0 then
                local d, h, m = get_time_step(leftTime)
                local time_str = ""
                if d > 0 then
                    --显示天数
                    time_str = string.format(i18NStr.SHOP_SKIN_LESS_1, d, h, m)
                else
                    --显示小时
                    time_str = string.format(i18NStr.SHOP_SKIN_LESS_2, h, m)
                end
                buyBinder.offTime.text = time_str
            end
        end
        buyBinder.tips:SetActive(discountGiftBagInfo.endTime > 0)
    else
        --没有礼包信息
        buyBinder.buyGiftBtn:SetActive(false)
        buyBinder.onlyBuyBtn:SetActive(false)
        if data.isExchangeLimit then
            buyBinder.buyBtn:SetActive(false)
            buyBinder.ownBtn:SetActive(true)
        else
            buyBinder.buyBtn:SetActive(true)
            buyBinder.ownBtn:SetActive(false)
            buyBinder.price.text = data.currencyNum
        end
    end

    --刷新货币显示
    local spr = UIHelper.LoadCostIcon(data.currencyID, self.uiResLoaderCmptCache)
    buyBinder.icon.sprite = spr
    buyBinder.buyGifticon.sprite = spr
    buyBinder.onlyBuyIcon.sprite = spr

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.playBtn, self.OnClickPlay)
    UITools.AddSelfClickHandle(self, uiElemsBinder.stopBtn, self.OnClickStop)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cycleBtn, self.OnClickCycle)
    UITools.AddSelfClickHandle(self, uiElemsBinder.uncycleBtn, self.OnClickUncycle)

    local buyBinder = self.buyBinder
    UITools.AddSelfClickHandle(self, buyBinder.buyBtn, self.OnClickBuy)
    UITools.AddSelfClickHandle(self, buyBinder.buyGiftBtn, self.OnClickBuyGif)
    UITools.AddSelfClickHandle(self, buyBinder.onlyBuyBtn, self.OnClickBuy)
    Event.AddSelfListener(self, NetEvt.getProductInfo, self.OnGetProductInfo)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)

    UITools.AddSelfPointerDown(self, uiElemsBinder.playScrollbar.gameObject, self.OnPointEventDown)
    UITools.AddSelfPointerUp(self, uiElemsBinder.playScrollbar.gameObject, self.OnPointEventUp)
    UITools.AddSelfSliderListener(self, self.uiElemsBinder.playScrollbar.gameObject, self.OnSliderUpdate)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self:PlayHallBgm()
end

--界面销毁
function M:OnDestroy()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    self:CleanPlayingTimer()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickPlay()
    if self.sound_res == nil then
        return
    end

    self:StopDelayTimer()
    self:StartPlayAnim()
    self.delay_timer = self.timerTable:Append(function()
        self.uiElemsBinder.iocnAnim.enabled = true
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.stopBtn:SetActive(true)
        uiElemsBinder.playBtn:SetActive(false)
        self.is_playing = true
        SoundManager.PlayPreMusic(self.sound_res)
        self.curAudioSource = SoundManager.getAudioSourceByAudioName(self.sound_res)
        self.curAudioSource.time = self.cur_play_time
        self:OnPlayMusic()
    end, 0.5, 1)
end

function M:OnPlayMusic()
    self:CleanPlayingTimer()
    self.playing_timer = self.timerTable:Append(function()
        self.cur_play_time = self.cur_play_time + 1
        if self.cur_play_time >= self.clip_time then
            if self.isCycle then
                self.cur_play_time = 0
                self:RefreshPlayingTime()
                self:OnPlayMusic()
            else
                self:OnClickStop()
            end
        else
            self:RefreshPlayingTime()
        end
    end, 1, self.clip_time)
end

function M:OnClickStop()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.stopBtn:SetActive(false)
    uiElemsBinder.playBtn:SetActive(true)
    self.is_playing = false
    self.cur_play_time = 0
    self:PlayHallBgm()
    self:CleanPlayingTimer()
    self:RefreshPlayingTime()
    self:StopPlayAnim()
end

function M:PlayHallBgm()
    SoundManager.StopAudioByType(SoundType.PreVoice)
    --重新播回正常bgm
    local drawView = UIHelper.FindView(UIViewDef.Draw)
    if drawView and drawView.IsShow then
        if drawView:GetCurSelectPoolType() == EnumDefine.CardPoolType.LycorisRecoil then
            drawView:PlayLycoriBGM()
        else
            GameHelper.PlayPoolDefaultBGM()
        end
        return
    end
    local shopView = UIHelper.FindView(UIViewDef.Shop)
    if shopView and shopView.IsShow then
        local bg_name = "bgm_shop"
        if not SoundManager.IsPlayBgMusic(bg_name) then
            SoundManager.PlayBgMusic(bg_name)
        end
        return
    end
    GameHelper.PlayDefaultBGM()

end

function M:RefreshPlayingTime()
    if not self.isDowning then
        local beft = get_time_desc(self.cur_play_time)
        local endt = get_time_desc(self.clip_time)
        self.uiElemsBinder.playTime.text = string.format("%s/%s", beft, endt)
        self.uiElemsBinder.playScrollbar.value = self.cur_play_time / self.clip_time
    end
end

function M:CleanPlayingTimer()
    if self.playing_timer ~= nil then
        self.playing_timer:Stop()
        self.playing_timer = nil
    end
end

function M:OnClickBuy()
    if self.own_product_info == nil then
        return
    end
    if self.own_product_info.isExchangeLimit and self.own_product_info.leftExchange <= 0 then
        CommonHelper.ShowTips(i18NStr.EXCHANGE_LEFT_NUM_LIMIT)
        return
    end
    local total_cost_num = 1 * self.product_info.currencyNum
    if self.own_product_info.ownCurrencyNum < total_cost_num then
        local ownCurrencyID = self.own_product_info.ownCurrencyID
        CommonHelper.JumpBuyItem(ownCurrencyID, function()
            self:Close()
        end)
        return
    end
    self.shopModel:buyProduct(self.product_info.productID, self.buyNum)
    CommonHelper.GameFlowLog("bgm_play_shop_pop_buy_item_click", self.product_info.productID)
end

function M:OnClickBuyGif()
    local data = self.product_info
    if data.discountBag and data.discountBag[1] and data.discountBag[1].bagType then
        if data.discountBag[1].bagType == EnumDefine.SpecialPackType.MichiyukiAndShiotsukiIntegrate or data.discountBag[1].bagType == EnumDefine.SpecialPackType.SpeedFastIntegrate then
            UIHelper.ShowView(UIViewDef.SpecialPack, true, data.discountBag[1].bagType, data.itemID)
        elseif data.discountBag[1].bagType == EnumDefine.SpecialPackType.NewPoolGift then
            UIHelper.ShowView(UIViewDef.SpecialPack, true, data.discountBag[1].bagType, data.itemID)
        else
            UIHelper.ShowView(UIViewDef.SpecialPack, true, data.discountBag[1].bagType)
        end
        CommonHelper.GameFlowLog("bgm_play_shop_pop_buy_pack_click", self.product_info.productID)
        self:Close()
    end
end

function M:OnClickCycle()
    self.isCycle = true
    self.uiElemsBinder.cycleBtn:SetActive(false)
    self.uiElemsBinder.uncycleBtn:SetActive(true)
end

function M:OnClickUncycle()
    self.isCycle = false
    self.uiElemsBinder.cycleBtn:SetActive(true)
    self.uiElemsBinder.uncycleBtn:SetActive(false)
end

function M:OnPointEventDown()
    self.isDowning = true
end

function M:OnPointEventUp()
    self.isDowning = false
    if not FunctionUtil.IsNil(self.curAudioSource) then
        local time = self.uiElemsBinder.playScrollbar.value * self.clip_time
        if time >= self.clip_time then
            time = self.clip_time - 0.1
        end
        self.cur_play_time = time
        if self.is_playing then
            self.curAudioSource.time = time
        else
            self:OnClickPlay()
        end
        self:RefreshPlayingTime()
    end
end

function M:OnSliderUpdate()
    local time = self.uiElemsBinder.playScrollbar.value * self.clip_time
    local beft = get_time_desc(time)
    local endt = get_time_desc(self.clip_time)
    self.uiElemsBinder.playTime.text = string.format("%s/%s", beft, endt)
end

function M:StartPlayAnim()
    self.uiElemsBinder.arrowAnim:Play("Bgm_Arrow")
end

function M:StopPlayAnim()
    self.uiElemsBinder.arrowAnim:Play("Bgm_Arrow_Stop")
    self.uiElemsBinder.iocnAnim.enabled = false
end

function M:StopDelayTimer()
    if self.delay_timer ~= nil then
        self.delay_timer:Stop()
        self.delay_timer = nil
    end
end

function M:OnGetProductInfo(ret, req)
    self.own_product_info = ret
    local currencySprite = UIHelper.LoadCostIcon(ret.ownCurrencyID, self.uiResLoaderCmptCache)
    local buyBinder = self.buyBinder
    buyBinder.icon.sprite = currencySprite
    buyBinder.onlyBuyIcon.sprite = currencySprite
    buyBinder.buyGifticon.sprite = currencySprite
end

function M:OnBuyProduct(data, req_data)
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    local buyBinder = self.buyBinder
    buyBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
end

return M
