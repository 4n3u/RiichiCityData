local FormatUtil = FormatUtil
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

--UI的位置
EnumDefine.TopCurrencyPos = {
    Hall = "Hall",
    Shop = "Shop",
    Draw = "Draw",
}

function M:OnInit(go)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.customerSystemModel  = GameModules.ModelMgr:GetModel(EModelType.CustomerSystemModel)
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.coinBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.coinBtn, self.OnClickCoinBtn)
    end
    if uiElemsBinder.ticketBtn then
        UITools.AddSelfClickHandle(self, uiElemsBinder.ticketBtn, self.OnClickTicketBtn)
    end
    if uiElemsBinder.setBtnGo then
        UITools.AddSelfClickHandle(self, uiElemsBinder.setBtnGo, self.OnClickSetBtn)
    end
    if uiElemsBinder.tournamentScoreBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.tournamentScoreBtn, self.OnClickTournamentScoreBtn)
    end
    if uiElemsBinder.outfitBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.outfitBtn, self.OnClickOutfitBtn)
    end
    if uiElemsBinder.mailBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.mailBtn, self.OnClickMail)
    end
    if uiElemsBinder.noticeBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.noticeBtn, self.OnClickNotice)
    end
    if uiElemsBinder.helpBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    end
    if uiElemsBinder.mounthBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.mounthBtn, self.OnClickMounthBtn)
    end

    if uiElemsBinder.drawExBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.drawExBtn, self.OnClickDrawEx)
    end

    if uiElemsBinder.drawExGoBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.drawExGoBtn, self.OnClickDrawExGo)
    end

    if uiElemsBinder.ticketBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.ticketBg, self.OnClickTicketBg)
    end
   
    if uiElemsBinder.coinBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.coinBg, self.OnClickCoinBg)
    end
    if uiElemsBinder.drawBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.drawBg, self.OnClickDrawBg)
    end
    if uiElemsBinder.giftBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.giftBg, self.OnClickGiftBg)
    end
    if uiElemsBinder.stampBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.stampBg, self.OnClickStampBg)
    end
    if uiElemsBinder.outfitBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.outfitBg, self.OnClickOutfitBg)
    end

    if uiElemsBinder.drawExBg ~= nil then
       UITools.AddSelfClickHandle(self, uiElemsBinder.drawExBg, self.OnClickDrawExBg)
    end

    if uiElemsBinder.galleryBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.galleryBg, self.OnClickGalleryBg)
    end

    if uiElemsBinder.tournamentScoreBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.tournamentScoreBg, self.OnClickTournamentScoreBg)
    end

    if uiElemsBinder.studyBg ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.studyBg, self.OnClickStudyBg)
    end

    --抽卡券
    if uiElemsBinder.drawBtn ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.drawBtn, self.OnClickDraw)
    end

      --印章
    if uiElemsBinder.stampBtn  ~= nil then
        UITools.AddSelfClickHandle(self, uiElemsBinder.stampBtn, self.OnClickStamp)
    end

    --碎片
    if uiElemsBinder.giftBtn ~= nil  then
        UITools.AddSelfClickHandle(self, uiElemsBinder.giftBtn, self.OnClickGift)
    end

    --智雀学院
    if uiElemsBinder.studyAddBtn ~= nil  then
        UITools.AddSelfClickHandle(self, uiElemsBinder.studyAddBtn, self.OnClickStudy)
    end

    Event.AddSelfListener(self, NetEvt.userItemList, self.OnUserItemList)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnCMDRefreshCurrency)
    Event.AddSelfListener(self, NetEvt.homeUserData, self.RefreshVIPMounth)
    if self.position == EnumDefine.TopCurrencyPos.Hall then
        --邮箱通知
        Event.AddSelfListener(self, NetEvt.userMessage, self.OnUserMessage)
        Event.AddSelfListener(self, NetEvt.markMailRead, self.OnMarkMailRead)
        Event.AddSelfListener(self, NetEvt.receiveAward, self.OnRecevieAward)
        Event.AddSelfListener(self, NetEvt.markNoticeRead, self.OnMarkNoticeRead)
        Event.AddSelfListener(self, NetEvt.cmd_new_message_notice, self.OnCMDNewMessageNotice)
    end
end

function M:OnShow()
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self:OnCMDRefreshCurrency()
    if self.position == EnumDefine.TopCurrencyPos.Hall then
        --请求邮件红点信息
        --self:OnUserMessage()

        --注册邮件红点信息
        self:RegisterRed(RedEnumDefine.RedName.HallMailEnter,self.uiElemsBinder.mailRedDot)
    end
end

--玩家拥有井票达到可兑换角色数量后，弹出一次提示
function M:RefreshDrawTip()
    local drawView = UIHelper.FindView(UIViewDef.Draw)
    if drawView and drawView.IsShow and self.uiElemsBinder.drawExBtn and self.uiElemsBinder.drawExBtn.activeSelf then
        local pop_ald = csharp.PlayerPrefs.GetInt(PrefsKey.draw_exchange_goods_use_tip,0)
        if pop_ald == 0 and self.position == EnumDefine.TopCurrencyPos.Draw then
            local select_card_pool = drawView:GetCurSelectPoolType()
            --常驻卡池不显示
            if select_card_pool ~= EnumDefine.CardPoolType.CommonGril and select_card_pool ~= EnumDefine.CardPoolType.CommonMale and select_card_pool ~= EnumDefine.CardPoolType.NewbePool then
                local target_pool = self.shopModel:GetAimPool(select_card_pool)
                if target_pool then
                    local cur_ex_goods_num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.DrawExchange)
                    local min_ex_num = target_pool.exchangeNum or 260
                    if cur_ex_goods_num >= min_ex_num then
                        local tip_content = string.format(i18NStr.DRAW_GACHA_STAMP_TIP,min_ex_num)
                        self:InvokeClickDrawExTip(tip_content)
                        csharp.PlayerPrefs.SetInt(PrefsKey.draw_exchange_goods_use_tip,1)
                    end
                end
            end
        end
    end   
end

function M:OnClose()
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnDestroy()
    UITools.RemoveSelfClickHandle(self)
end

function M:ShowOutfit(b)
    local uiElemsBinder = self.uiElemsBinder
    if uiElemsBinder.outfitBtn ~= nil then
        uiElemsBinder.outfitBtn:SetActive(b)
    end
end

function M:RefreshCoin()
    if self.uiElemsBinder.coinText then
        local coinNum = self.bagpackModel:GetCoinNum()
        self.uiElemsBinder.coinText.text = FormatUtil.FormatAmout7(coinNum)
    end
end

function M:RefreshTicket()
    if self.uiElemsBinder.ticketText then
        local ticketNum = self.bagpackModel:GetTicketNum()
        self.uiElemsBinder.ticketText.text = FormatUtil.FormatAmout7(ticketNum)
    end
end

function M:RefreshStudy()
    if self.uiElemsBinder.studyText then
        local ticketNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.MahjongStudyCoin)
        self.uiElemsBinder.studyText.text = FormatUtil.FormatAmout7(ticketNum)
    end

end

function M:RefreshVIPMounth()
    if self.uiElemsBinder.mounthBtnLayout and self.uiElemsBinder.mounthBtn then
        local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
        local homeData = playerModel:GetHomeUserData()
        local serverTime = CommonHelper.GetCurrSrvTime()
        --月卡在时限内就显示，过期不超过七天也显示
        if homeData.vipActiveAt and homeData.vipExpiredAt and serverTime >= homeData.vipActiveAt and serverTime < (homeData.vipExpiredAt + 7*24*60*60) then
            self.uiElemsBinder.mounthBtnLayout:SetActive(true)
            if serverTime < homeData.vipExpiredAt then
                self.uiElemsBinder.timeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("HallNew", "icon_yk_wgq")
                local remainTime = CommonHelper.GetRemainTime(homeData.vipExpiredAt)
                local date = DateUtil.Sec2DHMS(remainTime)
                local remainDay = date.day
                if remainDay <= 0 then
                    if date.hour and date.hour > 0 then
                        self.uiElemsBinder.mounthTimeText.text = string.format(i18NStr.MAIL_DELETE_HOUR,date.hour)
                    elseif date.min and date.min > 0 then
                        self.uiElemsBinder.mounthTimeText.text = string.format(i18NStr.MAIL_DELETE_MIN,date.min)
                    else
                        remainDay = 1
                        self.uiElemsBinder.mounthTimeText.text = string.format(i18NStr.VIP_COUNTDOWN,remainDay)
                    end
                else
                    self.uiElemsBinder.mounthTimeText.text = string.format(i18NStr.VIP_COUNTDOWN,remainDay)
                end
            elseif serverTime < homeData.vipExpiredAt + 7*24*60*60 then
                self.uiElemsBinder.timeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("HallNew", "icon_yk_ygq")
                self.uiElemsBinder.mounthTimeText.text = i18NStr.MONTHLY_PASS_MAINPAGE_EXPIRED
            end
        else
            self.uiElemsBinder.mounthBtnLayout:SetActive(true)
            self.uiElemsBinder.timeImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("HallNew", "icon_yk_ygq")
            self.uiElemsBinder.mounthTimeText.text = i18NStr.VIP_PURCHASE_ICON_STATE
        end
    end
end

function M:RefreshTournamentScore()
    if self.uiElemsBinder.tournamentScoreText then
        local scoreNum = self.bagpackModel:GetTournamentScore()
        self.uiElemsBinder.tournamentScoreText.text = FormatUtil.FormatAmout7(scoreNum)
    end
end

function M:RefreshOutfit()
    if self.uiElemsBinder.outfitText then
        local outfitNum = self.bagpackModel:GetItemNum(EnumDefine.VirtualItemID.OutfitTokens)
        self.uiElemsBinder.outfitText.text = FormatUtil.FormatAmout7(outfitNum)
    end
end

function M:RefreshDraw()

    if self.uiElemsBinder.drawTxt then
        local num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.DrawCoupon)
        self.uiElemsBinder.drawTxt.text = FormatUtil.FormatAmout7(num)
    end
end

function M:RefreshGift()
    if self.uiElemsBinder.giftTxt then
        local num = self.bagpackModel:GetItemNum(EnumDefine.VirtualItemID.GiftGold)
        self.uiElemsBinder.giftTxt.text = FormatUtil.FormatAmout7(num)
    end
end

function M:RefreshStamp()
    if self.uiElemsBinder.stampTxt then
        local num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.Stamp)
        self.uiElemsBinder.stampTxt.text = FormatUtil.FormatAmout7(num)
    end
end

function M:RefreshDrawEx()
    if self.uiElemsBinder.drawExText then
        local num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.DrawExchange)
        self.uiElemsBinder.drawExText.text = FormatUtil.FormatAmout7(num)
    end
end

function M:RefreshGallery()
    if self.uiElemsBinder.galleryText then
        local num = self.bagpackModel:GetItemNum(EnumDefine.ItemID.AwkenOptionalGift)
        self.uiElemsBinder.galleryText.text = FormatUtil.FormatAmout7(num)
    end
end

function M:OnClickCoinBtn()
    
     --父页面是不是主界面
     local parent = self:GetViewPanelName()
     if parent then
         if parent == "HallPanel" then
             CommonHelper.GameFlowLog("homepage3_topbar_bankroll_coin_click")
         elseif parent == "MatchingPanel" then
             CommonHelper.GameFlowLog("match_coin_add_click")
         end
     else
        local eventStr = UIHelper.CreateEventKey("coins_click");
        CommonHelper.GameFlowLog(eventStr);
     end
    if self.position == EnumDefine.TopCurrencyPos.Shop then
        CommonHelper.GameFlowLog("shop2_topbar_coin");
    end
     UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.owlCoin)
end

function M:OnClickTicketBtn()
      --父页面是不是主界面
      local parent = self:GetViewPanelName()
      if parent and  parent == "HallPanel" then
          CommonHelper.GameFlowLog("homepage3_topbar_bankroll_voucher_click")
      else
        local eventStr = UIHelper.CreateEventKey("vouchers_click");
        CommonHelper.GameFlowLog(eventStr);
      end

      if self.position == EnumDefine.TopCurrencyPos.Shop then
        CommonHelper.GameFlowLog("shop2_topbar_voucher");
      end
      UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
end

function M:OnClickSetBtn()
    local fromType = EnumDefine.SettingFromType.Other
    --父页面是不是主界面
    local parent = self:GetViewPanelName()
    if parent then
        if parent == "HallPanel" then
            fromType = EnumDefine.SettingFromType.Hall
            CommonHelper.GameFlowLog("homepage3_topbar_setting_click")
        elseif parent == "MatchingPanel" then
            fromType = EnumDefine.SettingFromType.Matching
            CommonHelper.GameFlowLog("match_setting_click")
        end
    else
        local eventStr = UIHelper.CreateEventKey("set_click");
        CommonHelper.GameFlowLog(eventStr);
    end
    UIHelper.ShowView(UIViewDef.GameSet, nil, nil, nil, fromType)
end

function M:OnClickTournamentScoreBtn()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.pointsShopExchange)
end

function M:OnClickOutfitBtn()
    UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.costumeCouponRecharge)
    if self.position == EnumDefine.TopCurrencyPos.Shop then
        CommonHelper.GameFlowLog("shop2_topbar_outfittoken")
    end
end

function M:OnClickMail()
    CommonHelper.GameFlowLog("homepage3_topbar_mail_click");
    UIHelper.ShowView(UIViewDef.Mail)
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.HallMailEnter)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallNotice)
end

function M:OnClickNotice()
    CommonHelper.GameFlowLog("homepage2_topbar_announcement_click");
    UIHelper.ShowView(UIViewDef.Notice,nil,nil)
    CommonHelper.GameLogClickBtn(EnumDefine.LogBtnID.HallNotice)
end

function M:OnClickHelp()
    local fromType = EnumDefine.HelpFromType.Other
    local parent = self:GetViewPanelName()
    if parent and parent == "HallPanel" then
        fromType = EnumDefine.HelpFromType.Hall
    end
    UIHelper.ShowView(UIViewDef.GameHelp, fromType)
end

function M:OnClickMounthBtn()
    ---@type ActivityModel
    local activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    local state = activityModel:CheckVIPPayAlert();
    if state ~= nil then
        if state == 3 then
            state = 1
        elseif state == 4 then
            state = 2
        end
        CommonHelper.GameFlowLog("homepage3_monthlycard_click",state)
    else
        CommonHelper.GameFlowLog("homepage3_monthlycard_click",2)
    end
    UIHelper.ShowView(UIViewDef.SpecialPack,false, EnumDefine.SpecialPackType.VipPay)
end

function M:OnClickDrawEx()
    UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.draw)
end

function M:OnClickDrawExGo()
    UIHelper.ShowView(UIViewDef.Draw)
end

function M:OnClickDraw()
    --UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.sundryExchange)
    UIHelper.ShowView(UIViewDef.NewItemDetail, {itemID = EnumDefine.ItemID.DrawCoupon})
end

function M:OnClickStamp()


end

function M:OnClickTournamentScore()

end

function M:OnClickGift()


end

function M:OnClickStudy()

    UIHelper.ShowView(UIViewDef.MahjongStudyMain)
end

function M:OnClickTicketBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips,  i18NStr["item_des_"..EnumDefine.ItemID.FangCoupon], pos)
end

function M:OnClickCoinBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.OwlCoin], pos)

    local parent = self:GetViewPanelName()
    if parent and parent == "MatchingPanel" then
        CommonHelper.GameFlowLog("match_coin_info_click")
    end
end

function M:OnClickDrawBg(go)
    --[[local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.DrawCoupon], pos)]]
    UIHelper.ShowView(UIViewDef.NewItemDetail, {itemID = EnumDefine.ItemID.DrawCoupon})
end

function M:OnClickGiftBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips,i18NStr["item_des_"..EnumDefine.ItemID.RecycleGift], pos)
end

function M:OnClickStampBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.Stamp], pos)
end

function M:OnClickOutfitBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.OutfitTokens], pos)
end

function M:OnClickDrawExBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.DrawExchange], pos)
end

function M:OnClickGalleryBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.AwkenOptionalGift], pos)
end

function M:InvokeClickDrawExTip(tip_content)
    local pos = self.uiElemsBinder.drawExBg.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips,tip_content, pos)
end

function M:OnClickTournamentScoreBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.TournamentScore], pos)
end

function M:OnClickStudyBg(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..EnumDefine.ItemID.MahjongStudyCoin], pos)
end

function M:OnUserItemList(data, req_data)
    self:OnCMDRefreshCurrency()
end

function M:OnCMDRefreshCurrency()
    self:RefreshCoin()
    self:RefreshTicket()
    self:RefreshVIPMounth()
    self:RefreshTournamentScore()
    self:RefreshOutfit()
    self:RefreshDraw()
    self:RefreshGift()
    self:RefreshStamp()
    self:RefreshDrawEx()
    self:RefreshGallery()
    self:RefreshStudy()
end

function M:OnUserMessage()
    local data = GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):GetUserMessageData()
    if data ~= nil then
        --self.uiElemsBinder.mailRedDot:SetActive(data.mailUnread > 0)
        -- self.uiElemsBinder.noticeRedDot:SetActive(data.noticeUnread > 0)
        --self.uiElemsBinder.noticeRedDot:SetActive(false)
    end
end

function M:OnMarkMailRead()
    GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):userMessage()
end

function M:OnRecevieAward()
    GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):userMessage()
end

function M:OnMarkNoticeRead()
    GameModules.ModelMgr:GetModel(EModelType.MailAndNotice):userMessage()
end

function M:OnCMDNewMessageNotice()
    self.uiElemsBinder.mailRedDot:SetActive(true)
end

function M:UpdateLanguage()
    self:RefreshVIPMounth()
end


return M