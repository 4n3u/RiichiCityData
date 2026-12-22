--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/12/13 15:26:21
    Comment: 抽卡界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local TimerTable = require "Common/TimerTable"
local SimpleListView = require "UIView.Common.SimpleListView"
local DrawPoolTabsCmp = require "UIView/Draw/DrawPoolTabsCmp"
local PrefabLoader = require "Modules/Resource/PrefabLoader"

local CardPoolNormal = require "UIView/Draw/CardPoolNormal"
local CardPoolMo = require "UIView/Draw/CardPoolMo"
local CardPoolNewBe = require "UIView/Draw/CardPoolNewBe"
local CardPoolDRFemale = require "UIView/Draw/CardPoolDRFemale"
local CardPoolDRMale = require "UIView/Draw/CardPoolDRMale"
local CardPoolYuZhu = require "UIView/Draw/CardPoolYuZhu"
local CardPoolEnomiyaMio = require "UIView/Draw/CardPoolEnomiyaMio"

local IN_CLASS = {
    ["CardPoolDRFemale"]   = CardPoolDRFemale,
    ["CardPoolDRMale"]     = CardPoolDRMale,
    ["CardPoolNormal"]     = CardPoolNormal,
    ["CardPoolMo"]         = CardPoolMo,
    ["CardPoolNewBe"]      = CardPoolNewBe,
    ["CardPoolYuZhu"]      = CardPoolYuZhu,
    ["CardPoolEnomiyaMio"] = CardPoolEnomiyaMio,
}

local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiCamera = GameModules.UIMgr:GetCamera()
    self.prefabLoader = PrefabLoader.new()
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.poolTabs = DrawPoolTabsCmp.new(uiElemsBinder.scrollView,self.uiResLoaderCmptCache,self.prefabLoader,self)
    self.bodys= {} --所有卡池的实例
    self.cur_pool_ins = nil --上一个打开的卡池
    self.cur_pool_type = nil --当前播放的卡池类型
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.redDotModel = GameModules.ModelMgr:GetModel(EModelType.RedDotModel)
    ---@type ResourceLoadModel
    self.resourceLoadModel = GameModules.ModelMgr:GetModel(EModelType.ResourceLoadModel)
    self.payModel = GameModules.ModelMgr:GetModel(EModelType.Pay)
    self.jump_pool_type = nil
    self.start_mouse_pos = nil
    self.is_point_down = false
    self.ten_draw_shop_data = nil
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topCurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.rTPanel)
    self.topCurrencyView.position = EnumDefine.TopCurrencyPos.Draw
end

function M:OnShow(is_show_review,is_open_exchange,jump_pool_type)
    self.timerTable = TimerTable.new()
    self.shopModel:getDraw()
    self.topCurrencyView:Show()

    --抽卡結果界面過來的
    if is_show_review then
        CommonHelper.OpenReview(EnumDefine.GreatEvaluateType.Draw)
    end

    if is_open_exchange then
        self:OnClickExchange()
    end

    ---进来如果没有缓存数据是不知道要显示哪一个tab的，最新的在第一个
    if jump_pool_type then
        self.jump_pool_type = jump_pool_type
    end

    --存在缓存
    local clean_cache_key = true
    local pool_list = self.shopModel:GetPoolList(true)
    if pool_list and pool_list[1] and jump_pool_type == nil then
        --默认选第一个
        local last_draw_pool = self.shopModel:GetLastDrawPool()
        if last_draw_pool then
            local has_pool = self:GetAimPool(last_draw_pool)--判断跳转的卡池存不存在
            if not has_pool then
                self.shopModel:CleanLastDrawPool();
                last_draw_pool = nil
                self.jump_pool_type = pool_list[1].pool
            else
                self.jump_pool_type = last_draw_pool
                clean_cache_key = false
            end
        else
            self.jump_pool_type = pool_list[1].pool
        end
    end
    if pool_list then
        self.poolTabs:InitTabs(pool_list)
    end
    
    if clean_cache_key then
        self.poolTabs:CleanCacheKey()
    end

    ---引导（必选常驻卡池）
    local pre_proce_type = GameModules.ProceMgr:GetCurrProceType()
    if pre_proce_type == EProceStateType.Guide then
        SoundManager.StopBgMusic()
        self.jump_pool_type = EnumDefine.CardPoolType.CommonGril
    end

    
    if self.jump_pool_type then
        local cfg = Configuration.draw_pool_config[self.jump_pool_type]
        if cfg then
            self:OnPoolTabChange(self.jump_pool_type,cfg)
            self.poolTabs:SetSelect(self.jump_pool_type)
        end
    end
    --这是一个很奇葩的表现
    self.shopModel:SetAchCanPop(true)

    --这里获取一下商品信息
    if not self.payModel:IsIAPInit() and CommonHelper.IsOtherPay() == false then
        self.payModel:InitIAP()
    end
    self.shopModel:getProductList(EnumDefine.storeFirst.giftBag, 0, true)
    if self.shopModel:GetOptionPoolResult() then
        self.shopModel:ClearOptionPoolResultFinish()
        CommonHelper.ShowMessageBoxBtn1(i18NStr.selfpick_gacha_end)
    end
    if self.shopModel:GetDualUpPoolResult() then
        self.shopModel:ClearDualUpPoolResultFinish()
        CommonHelper.ShowMessageBoxBtn1(i18NStr.activity_45rd_selfpick_gacha_pop_get_all_char)
    end
    CommonHelper.GameFlowLog("aciton_gacha_display")
end

function M:OnRefresh(is_show_review,is_open_exchange,jump_pool_type)
    self.topCurrencyView:RefreshDrawTip()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exchangeBtn, self.OnClickExchange)
    UITools.AddSelfClickHandle(self, uiElemsBinder.detailBtn, self.OnClickDetailBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.oneDrawBtn, self.OnClickOneDrawBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tenDrawBtn, self.OnClickTenDrawBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.skinJumpBtn, self.OnClickSkinJumpBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.shopBtn, self.OnClickShopBtn)

   --抽卡劵按钮
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local skip_type = shopModel:GetSkipCardEffect()
    UIToggleComp.new(uiElemsBinder.skipToggle, skip_type, nil, function(is_select,idx)
        self:OnClickSkipEffectToggle(is_select,idx)
    end,self)
  
    ---------------------拖拽-----------------------------
    UpdateBeat:Add(self.OnUpdate, self)
    --保证这个界面处于最上层才会触发
    uiElemsBinder.vrEventMask.onPointEvent = function() 
        self.is_point_down = true
    end
    -------------------------------------------NET_EVENT-----------------------------
    Event.AddSelfListener(self, NetEvt.getDraw, self.OnCheckDraw)
    Event.AddSelfListener(self, NetEvt.userDraw, self.OnUserDraw)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnRefershMsg)
    Event.AddSelfListener(self, NetEvt.cmd_pay_success, self.OnRefershMsg)
    Event.AddSelfListener(self, NetEvt.drawRed, self.OnRefershNewPoolRed)
    Event.AddSelfListener(self, NetEvt.cmd_user_red_dot, self.UpdataShopRed)
    Event.AddSelfListener(self, NetEvt.getProductList, self.OnGetProductList)
    Event.AddSelfListener(self, InternalEvt.on_view_show, self.OnViewShow)
    Event.AddSelfListener(self, InternalEvt.draw_hide_drawbtns, self.OnHideDrawBtns)
    Event.AddSelfListener(self, InternalEvt.draw_show_drawbtns, self.OnShowDrawBtns)
end

--拖拽事件处理
function M:OnUpdate()
    if csharp.Application.isMobilePlatform then
        if csharp.Input.touchCount > 0 then
            local touch = csharp.Input.GetTouch(0)
            if touch.phase == csharp.TouchPhase.Began then
                self:OnTouchDown(touch.position)
            elseif touch.phase == csharp.TouchPhase.Canceled or touch.phase == csharp.TouchPhase.Ended then
                self:OnTouchUp(touch.position)
            end
        end
    else
        if csharp.Input.GetMouseButtonDown(0) then
            self:OnTouchDown(csharp.Input.mousePosition)
        elseif csharp.Input.GetMouseButtonUp(0) then
            self:OnTouchUp(csharp.Input.mousePosition)
        end
    end
end

function M:OnTouchDown(position)
    self.start_mouse_pos = position
end

function M:OnTouchUp(position)
    if not self.is_point_down then
        return
    end
    self.is_point_down = false
    if self.start_mouse_pos == nil then
        return
    end
    --上层播放动画忽略
    local is_playing_top = self.cur_pool_ins:GetIsPlayingInTop()
    if is_playing_top then
        return
    end
    local delta_pos = position - self.start_mouse_pos
     if math.abs(delta_pos.y) >= 15 then
        self:ChangeDrawPoolType(delta_pos.y) 
        SoundManager.Play(EnumDefine.SoundName.TabSwitch, SoundType.UI)
    end
end

function M:ChangeDrawPoolType(offset)
    
    local cur_select_idx = nil
    local pool_list = self.shopModel:GetPoolList(true)
    local cur_select_type = self.poolTabs:GetCurSelectPoolType()
    for idx,v in pairs(pool_list or {}) do
        if v.pool == cur_select_type then
            cur_select_idx = idx
            break
        end
    end
    if cur_select_idx == nil then
        return 
    end
    if offset > 0 then
        cur_select_idx = cur_select_idx + 1
    else
        cur_select_idx = cur_select_idx - 1
    end

    if #pool_list >= cur_select_idx and cur_select_idx > 0 then
        local aim = pool_list[cur_select_idx] 
        if aim then
            self.poolTabs:SetSelect(aim.pool)
        end
    end
end

function M:OnPoolTabChange(pool_type,cfg)
    if self.cur_pool_ins then 
        local cfg = self.cur_pool_ins:GetCfg() 
        if cfg.pool_type == pool_type then
            return
        end
        self.cur_pool_ins:SetActive(false)
        self.cur_pool_ins:UnTriggerRole()
    end
    local body_ins = self.bodys[pool_type]
    if not body_ins then
        --创建一个
        body_ins = self:CreatePoolBody(cfg)
        self.bodys[pool_type] = body_ins
    end

    self.cur_pool_ins = self.bodys[pool_type]
    self.cur_pool_type = pool_type

    local isPlayDisplay = false
    body_ins:SetActive(true)
    --判断有没有特殊表现动画
    local cfg = body_ins:GetCfg()
    if cfg.display_animation and cfg.display_animation ~= "" then
        local is_play_ald = csharp.PlayerPrefs.GetInt(cfg.cache_key,0)
        if is_play_ald == 0 then
            body_ins:PlayAnimation()
            isPlayDisplay = true
        end
    end

    local uiElemsBinder = self.uiElemsBinder
    if pool_type == EnumDefine.CardPoolType.NewbePool then
        self:RefershNewPoolBtns()
        uiElemsBinder.newPoolBtnGo:SetActive(true)
        uiElemsBinder.skinJumpBtn:SetActive(false)
    else
        uiElemsBinder.newPoolBtnGo:SetActive(false)
        uiElemsBinder.skinJumpBtn:SetActive(false)
    end

    --卡池数据,是否有跳转
    local pool_data = self:GetAimPool(pool_type)
    if pool_data and pool_data.poolSkinId and pool_data.poolSkinId > 0 then
        local skinId = pool_data.poolSkinId
        local roleId = 10001
        local skin_cfg = Configuration.role_skin_config[skinId]
        if skin_cfg then
            roleId = skin_cfg.role_id
        end
        self:ShowSkinJumpBtn(roleId,skinId,isPlayDisplay,false)
    end

    self:RefreshDrawCostInfo(self.draw_info)
    self:UpdataShopRed()
end

function M:OnGetProductList(data,req_data)

    if data == nil then
        return
    end
    for k,v in pairs(data.productList or {}) do
        if v.itemID == 31021 then --10连券
            self.ten_draw_shop_data = v
            break            
        end
    end
end

function M:CreatePoolBody(cfg)
    local uiElemsBinder = self.uiElemsBinder
    local body_ins = nil
    if cfg.pool_type == EnumDefine.CardPoolType.NewbePool then 
        body_ins = CardPoolNewBe.new(uiElemsBinder.newPoolRoot,cfg,self.uiResLoaderCmptCache,self)
    else
        local ins_class = IN_CLASS[cfg.ins_class]
        if ins_class == nil then
            ins_class = require ("UIView/Draw/"..cfg.ins_class)
            IN_CLASS[cfg.ins_class] = ins_class
        end
        local body_pf = self.prefabLoader:Load(EResType.CardPools,cfg.root)
        local body_go = FunctionUtil.newObject(body_pf,uiElemsBinder.bgparent.transform)
        body_ins = ins_class.new(body_go,cfg,self.uiResLoaderCmptCache,self)
    end
    body_ins:Init()
    body_ins:InitEvent()
    body_ins:UpdateLanguage()
    return body_ins
end

function M:GetFreeContainer()
    
    local uiElemsBinder = self.uiElemsBinder
    return uiElemsBinder.free.transform
end

function M:GetOriginContainer()
    local uiElemsBinder = self.uiElemsBinder
    return uiElemsBinder.bgparent.transform
end

function M:UpdataShopRed()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.shopRed:SetActive(false)
    uiElemsBinder.shopBtn:SetActive(true)
    --2025/6/10 此版本后暂时屏蔽该红点
    --[[
    local red = self.redDotModel:GetRedDotState(EnumDefine.RedPointEnum.DrawCardShopRed)
    uiElemsBinder.shopRed:SetActive(red)]]
end

function M:OnViewShow(viewName,isFullScreen)
    if viewName and isFullScreen then
        if self.cur_pool_ins then
            self.cur_pool_ins:UnTriggerRole()
        end
    end
end

function M:OnHideDrawBtns()
    self.uiElemsBinder.drawBtns:SetActive(false)
end

function M:OnShowDrawBtns()
    self.uiElemsBinder.drawBtns:SetActive(true)
end

function M:ShowSkinJumpBtn(roleId,skinId,isPlayDisplay,isFanchang)

    self.isFanchang = isFanchang
    if skinId == 1001303 then
        CommonHelper.GameFlowLog("activity_gacha_baiyufeiniao_tab_display")
    end
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.skinJumpBtn:SetActive(true)
    if isPlayDisplay then
        uiElemsBinder.skinJumpAnimator:Play("SkinJumpBtn_Special",0,0)
    else
        uiElemsBinder.skinJumpAnimator:Play("SkinJumpBtn_Normal",0,0)
    end
    uiElemsBinder.skinDes.text = i18NStr.SHOP_TAB_NAME_6
    if self.isFanchang then
        uiElemsBinder.skinFlagText.text = i18NStr.outfit_return
    elseif skinId == 1001405 then
        uiElemsBinder.skinFlagText.text = i18NStr.activity_urstyling_title_001
    else
        uiElemsBinder.skinFlagText.text = i18NStr.SHOP_LIMIT_TIME
    end
    self.jumpPoolSkinId = skinId
    uiElemsBinder.skinName.text = i18NStr["skin_name_"..self.jumpPoolSkinId]
    uiElemsBinder.skinHeadImg.sprite = UIHelper.LoadBigHead(roleId, self.jumpPoolSkinId,0, self.uiResLoaderCmptCache)
    local skinCfg = Configuration.role_skin_config[self.jumpPoolSkinId]
    if skinCfg and skinCfg.skin_level and skinCfg.skin_level > 0 then
        uiElemsBinder.skinLevelFlag.gameObject:SetActive(true)
        uiElemsBinder.skinLevelFlag.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.Shop, "shop_skin_level_" .. skinCfg.skin_level)
        uiElemsBinder.skinLevelFlag:SetNativeSize()
    else
        uiElemsBinder.skinLevelFlag.gameObject:SetActive(false)
    end

    if skinCfg and skinCfg.limit_name and skinCfg.limit_name ~= "" then
        uiElemsBinder.skinFlagText.text = i18NStr[skinCfg.limit_name]
    else
        uiElemsBinder.skinFlagText.text = i18NStr.SHOP_LIMIT_TIME
    end
end

function M:OnClickClose()
    self:Close()
    GameHelper.PlayDefaultBGM()
    self.shopModel:CleanLastDrawPool()
    Event.Brocast(InternalEvt.playChargingBgm)
end

function M:CloseCurPoolPanel(aim_pool)
    if aim_pool == EnumDefine.CardPoolType.NewbePool then
        UIHelper.HideView(UIViewDef.DrawNewPoolSkin)
        UIHelper.HideView(UIViewDef.ActivityBuySkin)
    end
    self:OnClickClose()
end

function M:GetCurSelectPoolType()
    local select_pool_type = self.poolTabs:GetCurSelectPoolType()
    return select_pool_type
end

function M:GetAimPool(aim_pool)
    local pool_list = self.shopModel:GetPoolList(true)
    for k,v in pairs(pool_list or {}) do
        if v and v.pool == aim_pool  then
            return v
        end
    end
    return nil
end

function M:RefreshDrawCostInfo(data)
    if data == nil then
        return
    end
    local uiElemsBinder = self.uiElemsBinder

    if data.oneDrawItemID == nil or data.tenDrawItemID == nil then
        return
    end

    local isSpecial = false
    local drawTicket = data.drawTicket or 0
    local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.VirtualItemID.Ticket)
    if has_item_num < 1800 and drawTicket > 0 and (drawTicket < 10) then
        local needTicketNum = 10 - drawTicket
        local needDrawNum = needTicketNum * 200
        if has_item_num >= needDrawNum then
            isSpecial = true
        end
    end

    local tenIocnItemID = isSpecial and data.oneDrawItemID or data.tenDrawItemID
    local tenDrawNum = isSpecial and data.oneDrawNum * 10 or data.tenDrawNum
    uiElemsBinder.oneCostNum.text = data.oneDrawNum
    uiElemsBinder.tenCostNum.text = tenDrawNum
    uiElemsBinder.tenCostIcon.sprite =  UIHelper.LoadCostIcon(tenIocnItemID, self.uiResLoaderCmptCache)
    uiElemsBinder.oneCostIcon.sprite = UIHelper.LoadCostIcon(data.oneDrawItemID, self.uiResLoaderCmptCache)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    local isDraw = self.shopModel:GetUserDraw()
    if isDraw then
        GameHelper.PlayPoolDefaultBGM()
        self.shopModel:SetUserDraw(false)
    else
        GameHelper.PlayDefaultBGM()
    end
    if  self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end

    if self.cur_pool_ins and self.cur_pool_ins.Close then
        self.cur_pool_ins:Close()
    end
    UpdateBeat:Remove(self.OnUpdate, self)
end

--界面销毁
function M:OnDestroy()
    self.poolTabs:Destroy()
    for _,v in pairs(self.bodys or {}) do
        v:Destroy()
    end
end

function M:OnClickSkipEffectToggle(is_select)
    local skip_type = is_select and 1 or 0
    self.shopModel:SetSkipCardEffectType(skip_type)
end

function M:OnClickWatch(go,id,skin)
    if UIHelper.IsViewShow(UIViewDef.RoleDes) then
        UIHelper.HideView(UIViewDef.RoleDes)
    end
    UIHelper.ShowView(UIViewDef.RoleDes, nil,skin,id,nil,nil,0)
end

function M:OnClickExchange()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
end

function M:OnClickDetailBtn()
    local select_pool_type = self.poolTabs:GetCurSelectPoolType()
    if select_pool_type == EnumDefine.CardPoolType.optionPool then
        CommonHelper.GameFlowLog("gacha_targeted_rules")
        UIHelper.ShowView(UIViewDef.DrawSelfSelectedContent,EnumDefine.CardPoolType.optionPool);
        return;
    elseif select_pool_type == EnumDefine.CardPoolType.FourFivethDoubleUP then
        CommonHelper.GameFlowLog("activity_45rd_pool_dir_recruit_preview_click")
        UIHelper.ShowView(UIViewDef.DrawFourFiveSelectedContent)
        return
    elseif select_pool_type == EnumDefine.CardPoolType.GHFemalePool or select_pool_type == EnumDefine.CardPoolType.GHMalePool then
        local poolData = self.shopModel:GetAimPool(select_pool_type)
        if poolData and poolData.ups and #poolData.ups == 0 then
            CommonHelper.ShowTips(i18NStr.DRAW_GH_POOL_TOAST_3)
            return
        end
    end
    local show_role_items = {}
    local show_prop_items = {}
    local show_equip_items = {}

    --限定集合
    local limit_role_ids = {}
    local limit_prop_ids = {}
    local limit_equip_ids = {}

    --up集合
    local up_role_ids = {}
    local up_prop_ids = {}
    local up_equip_ids = {}

    local cur_pool_cfg = self.poolTabs:GetCurSelectPoolCfg()
    local aim_pool = self:GetAimPool(select_pool_type)
    if aim_pool == nil  then
        return 
    end

    for k,v in ipairs(aim_pool.limits or {}) do
        if v.type == 1 then
            limit_role_ids[v.itemId] = true
        elseif v.type == 2 then
            limit_prop_ids[v.itemId] = true
        elseif v.type == 3 then
            limit_equip_ids[v.itemId] = true
        end
    end

    for k,v in ipairs(aim_pool.ups or {}) do
        if v.type == 1 then
            up_role_ids[v.itemId] = true
        elseif v.type == 2 then
            up_prop_ids[v.itemId] = true
        elseif v.type == 3 then
            up_equip_ids[v.itemId] = true
        end
    end
    for k,v in ipairs(aim_pool.drawProductList or {}) do
        if v.type == 1 then
            local item = {id = v.itemId,limit = limit_role_ids[v.itemId],up = up_role_ids[v.itemId] }
            table.insert(show_role_items,item)
        elseif v.type == 2 then
            local item = {id = v.itemId,limit = limit_prop_ids[v.itemId],up = up_prop_ids[v.itemId] }
            table.insert(show_prop_items,item)
        elseif v.type == 3 then
            local item = {id = v.itemId,limit = limit_equip_ids[v.itemId],up = up_equip_ids[v.itemId] }
            table.insert(show_equip_items,item)
        end
    end
    
    UIHelper.ShowView(UIViewDef.DrawContent,select_pool_type,show_role_items,show_prop_items,show_equip_items,cur_pool_cfg)
end

function M:OnClickOneDrawBtn()
    if self:CheckInMatching(true) then
        return
    end
    local draw_info = self.shopModel:GetDrawInfo()
    if draw_info == nil then
        return
    end
    if draw_info.oneDrawItemID == EnumDefine.VirtualItemID.Ticket then
        local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.VirtualItemID.Ticket)
        --一番劵抽卡或者抽卡劵抽卡
        if self.draw_info.oneDrawNum > has_item_num and (draw_info.drawTicket <= 0 )then
            CommonHelper.ShowConfirm(i18NStr.DRAW_CONFIRM_BUY_TICKET, function()
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
            end)
            return
        end
    end

    local cur_select_pool = self.poolTabs:GetCurSelectPoolType()
    if draw_info.oneDrawItemID == EnumDefine.VirtualItemID.Ticket then
        local pop_tip = self.shopModel:GetIsPopDrawTipToDay()
        if pop_tip then
            local item_info ={
                itemID = self.draw_info.oneDrawItemID,
                num = self.draw_info.oneDrawNum,
                times = 1
            }
            UIHelper.ShowView(UIViewDef.DrawConfirm,item_info,function ()
                self:OnDrawPoolMatch(EnumDefine.DrawType.oneDraw,cur_select_pool)
            end)
        else
            self:OnDrawPoolMatch(EnumDefine.DrawType.oneDraw,cur_select_pool)
        end
        return
    end
    self:OnDrawPoolMatch(EnumDefine.DrawType.oneDraw,cur_select_pool)
end

--设置单Up卡池角色id
function M:GetSingleUpRole(drawCount)
    --好评弹窗
    --单UP卡池 10抽内 抽到未持有的UP雀士后，播放完雀士动画需要弹出好评弹窗
    --判断是否为10抽内(包含10抽)
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    local key = playerModel:GetUserID()..PrefsKey.review_draw_one_up_role_count;
    local hasDrawCount=csharp.CryptoPrefs.GetInt(key, 0)

    if hasDrawCount + drawCount >10 then
        csharp.CryptoPrefs.SetInt(key, hasDrawCount + drawCount)
        return
    end

    --判断是否为单卡池
    local select_pool_type = self.poolTabs:GetCurSelectPoolType()
    local aim_pool = self:GetAimPool(select_pool_type)
    if aim_pool == nil  then
        return
    end
    local up_role_ids={}
    local index=1
    for k,v in ipairs(aim_pool.ups or {}) do
        if v.type == 1 then
            up_role_ids[index] = v.itemId
            index=index+1
        end
    end
    if #up_role_ids ~= 1 then
        return
    end
    self.singleUpRoleId=up_role_ids[1]

end

function M:OnDrawPoolMatch(drawType,cur_select_pool)
    ---新手自选卡池特殊判断
    if cur_select_pool == EnumDefine.CardPoolType.optionPool then
        local isTips = csharp.CryptoPrefs.GetInt(PrefsKey.draw_option_own_role,0);
        local isTips1 = csharp.CryptoPrefs.GetInt(PrefsKey.draw_option_own_role_none,0);
        if isTips == 0 or isTips1 == 0 then
            local data = self.shopModel:GetAimPool(cur_select_pool)
            if data then
                local role_id = data.ups[1].itemId
                local isExist = self.playerModel:CheckRoleIsOwn(role_id);
                if isExist then
                    local isAll = self.shopModel:CheckOptionUpListAllOwn()
                    if isAll and isTips1 == 0 then
                        csharp.CryptoPrefs.SetInt(PrefsKey.draw_option_own_role_none,1);
                        local tips = string.format(i18NStr.selfpick_gacha_tips_2,i18NStr["role_name_" .. role_id])
                        CommonHelper.ShowMessageBoxBtn1(tips,function()
                            --self:OnDrawPoolMatch(drawType,cur_select_pool)
                        end,nil,nil, true)
                        return
                    elseif isTips == 0 and isAll == false then
                        csharp.CryptoPrefs.SetInt(PrefsKey.draw_option_own_role,1);
                        local tips = string.format(i18NStr.selfpick_gacha_tips_1,i18NStr["role_name_" .. role_id])
                        CommonHelper.ShowMessageBoxBtn2(tips,function()
                            --self:OnDrawPoolMatch(drawType,cur_select_pool)
                        end,function()
                            local role_cfg = Configuration.role_config[role_id]
                            local parentPool = role_cfg.gender == 1 and 5 or 4
                            UIHelper.ShowView(UIViewDef.DrawNewbieSelfSelectedRole,parentPool,1,role_id);
                        end,i18NStr.selfpick_gacha_tips_1_btn1,i18NStr.selfpick_gacha_tips_1_btn2,nil, true)
                        return
                    end
                end
            end
        end
    end
    ---@type LobbyModel
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local isNeedPopCancleMatch = lobbyModel:IsMatchingAll()
    local shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    if isNeedPopCancleMatch then
        CommonHelper.ShowMessageBoxBtn2(i18NStr.Interrupt_Match_Tips,nil,function()
            lobbyModel:CancleAllStage()
            shopModel:userDraw(drawType,cur_select_pool)
        end)
    else
        shopModel:userDraw(drawType,cur_select_pool)
    end
end

function M:OnClickShopBtn()

    local redDotModel = self.redDotModel
    if redDotModel:GetRedDotState(EnumDefine.RedPointEnum.DrawCardShopRed) then
        redDotModel:clearUserRedDot({EnumDefine.RedPointEnum.DrawCardShopRed})
        redDotModel:SetRedDot(EnumDefine.RedPointEnum.DrawCardShopRed,false)
    end
    self:UpdataShopRed()
    UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.draw)
    CommonHelper.GameFlowLog("gacha_exchange_click")
end

function M:OnClickSkinJumpBtn()
    local cur_select_pool = self.poolTabs:GetCurSelectPoolType()
    local aim_pool = self:GetAimPool(cur_select_pool)
    if aim_pool == nil  then
        return
    end
    
    CommonHelper.GameFlowLog("activity_gacha_baiyufeiniao_outfit_click")
    if self.jumpPoolSkinId == 1002904 or self.jumpPoolSkinId == 1000305 or self.jumpPoolSkinId == 1000706 then
        --通行证
       ItemHelper.router_294001()
    elseif self.jumpPoolSkinId == 1001405 then
        ItemHelper.router_275001()
    elseif self.jumpPoolSkinId == 1002107 then
        ItemHelper.router_311001()
    elseif self.jumpPoolSkinId == 1002206 then
        ItemHelper.router_361001()
    elseif self.jumpPoolSkinId == 1003406 then
        ItemHelper.router_448001()
    elseif self.jumpPoolSkinId == 1005005 then
        ItemHelper.router_517001()
    else
        UIHelper.ShowView(UIViewDef.Shop,EnumDefine.storeFirst.skin,0,0,self.jumpPoolSkinId)
    end
end

function M:OnClickTenDrawBtn()
    if self:CheckInMatching(true) then
        return
    end
    local needTicket = 10
    local has_item_num = GameModules.ModelMgr:GetModel(EModelType.Bagpack):GetItemNum(EnumDefine.VirtualItemID.Ticket)
    if self.draw_info.tenDrawNum > has_item_num and (self.draw_info.drawTicket < needTicket) then
        local needTicketNum = needTicket - self.draw_info.drawTicket
        local needDrawNum = needTicketNum * 200
        if has_item_num >= needDrawNum then
            local select_pool_type = self.poolTabs:GetCurSelectPoolType()
            local item_info ={
                needTicketNum = needTicketNum,
                needDrawNum = needDrawNum,
                isExtra = true
            }
            UIHelper.ShowView(UIViewDef.DrawConfirm,item_info,function ()
                self:OnDrawPoolMatch(EnumDefine.DrawType.tenDraw,select_pool_type)
            end)
        else
            CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10001, function()
                UIHelper.ShowView(UIViewDef.MoneyBanking, EnumDefine.storeFirst.fangCouponRecharge)
            end)
        end
        return
    else

        local select_pool_type = self.poolTabs:GetCurSelectPoolType()
        local pop_tip = self.shopModel:GetIsPopDrawTipToDay()
        if pop_tip then
            local item_info ={
                itemID = self.draw_info.tenDrawItemID,
                num = self.draw_info.tenDrawNum,
                times = 10
            } 
            UIHelper.ShowView(UIViewDef.DrawConfirm,item_info,function ()
                --self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,select_pool_type)
                self:OnDrawPoolMatch(EnumDefine.DrawType.tenDraw,select_pool_type)
            end)
        else
            --self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,select_pool_type)
            self:OnDrawPoolMatch(EnumDefine.DrawType.tenDraw,select_pool_type)
        end
    end
end

function M:CheckInMatching(is_tip)
    local lobbyModel = GameModules.ModelMgr:GetModel(EModelType.Lobby)
    local matching_status = lobbyModel:GetMatchingStatus()
    if matching_status == nil or #matching_status <= 0 then
        return false
    end
    local is_matching = false
    for player_count, status in pairs(matching_status) do
        for _, matching_info in ipairs(status) do
            if matching_info.is_matching then
                is_matching = true
                break
            end
        end
    end
    if is_matching then
        if is_tip then
            CommonHelper.ShowTips(i18NStr.DISABLE_DRAW_IN_MATHING)
        end
        return true
    else
        return false
    end
end

function M:OnCheckDraw(data)
    self.resourceLoadModel:CheckNewDrawCardLoad(function(isSuccess)
        if isSuccess then
            self.shopModel:SetPrePoolData();
            self:OnGetDraw(data);
        else
        end
    end)
end

function M:OnGetDraw(data)
    self.draw_info = data
    self:RefreshDrawCostInfo(data)


    --刷新tabs
    local pool_list = self.shopModel:GetPoolList(true)

    self.poolTabs:InitTabs(pool_list)
    local to_select_type = self.poolTabs:GetCurSelectPoolType()
    if self.jump_pool_type then
        local has_pool = self:GetAimPool(self.jump_pool_type) 
        if has_pool then
            to_select_type = self.jump_pool_type
        end
        self.jump_pool_type = nil
    end
    if to_select_type then
        local has_pool = self:GetAimPool(to_select_type)
        if has_pool == nil then
            to_select_type = nil;
        end
    end
    if to_select_type == nil then
        if pool_list and pool_list[1] then
            to_select_type = pool_list[1].pool
        end
    end

    if to_select_type then
        self.poolTabs:SetSelect(to_select_type,true)
    end
end

function M:OnUserDraw(data, req_data)
    --展示抽卡特效，因为是单独场景做的， 需要转到场景
    local shopModel = self.shopModel
    local is_get_role = false
    local draw_datas = shopModel:GetFilterUserDrawResult()
    for _, draw_data in ipairs(draw_datas) do
        if draw_data.type == EnumDefine.DrawItemType.role then
            is_get_role = true
            if self.singleUpRoleId ==draw_data.ItemID then
                --抽到了单Up卡池角色
                local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
                local key = playerModel:GetUserID()..PrefsKey.review_draw_one_up_role_count;
                local hasDrawCount=csharp.CryptoPrefs.GetInt(key, 0)
                if hasDrawCount <=10then
                  --弹出好评弹窗
                    self.showReview=true
                    return
                end
            end
        end
    end
    
    if is_get_role then
        self.timerTable:Append(function()
            self.playerModel:getRoleInfo(0)
        end,0.5,1)
    end
    UIHelper.HideView(UIViewDef.DrawResult)
    if shopModel:GetSkipCardEffect() then
        --跳过的情况下， 如果有抽到任务 则还是依次展示任务获得界面动画
        if #draw_datas > 0 then
            UIHelper.ShowView(UIViewDef.DrawCard,draw_datas,function ()
                UIHelper.ShowView(UIViewDef.DrawResult)
            end)
        else
            UIHelper.ShowView(UIViewDef.DrawResult)
        end
        return
    end
    SoundManager.StopBgMusic()
    GameModules.ProceMgr:ChangeProce(EProceStateType.Lottery, UIViewDef.DrawResult)
end

function M:OnRefershMsg(data, req_data)
    self.shopModel:getDraw()
end

function M:OnClickNewPoolSkinBtn()
    local  newerPoolDrawRoleId=self.shopModel.newerPoolDrawRoleId
    if newerPoolDrawRoleId and newerPoolDrawRoleId>0 then
        self.shopModel:SetJumpToPack(nil)
    else
        self.shopModel:SetJumpToPack(3)
    end
    self.shopModel:SetNewPoolSkinOpended(1)
    UIHelper.ShowView(UIViewDef.SpecialPack,false,EnumDefine.SpecialPackType.NewPoolGift)
    Event.Brocast(NetEvt.drawRed)
end

function M:OnRefershNewPoolRed()
    self:RefershNewPoolBtns()
    self:CheckNewPoolDrawRed()
end

function M:OnClickNewPoolDrawBtn()
    if self.shopModel:IsNewPoolDrawed() then
        CommonHelper.ShowTips(i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN_LIMIT)
        return
    end
    if self.draw_info.newerPoolCoupon <= 0 then
        CommonHelper.ShowConfirm(i18NStr.JUMP_BUY_TIP_10027, function()
            UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.giftBag)
        end)
        return
    end
    local select_pool_type = self.poolTabs:GetCurSelectPoolType()
    self:OnDrawPoolMatch(EnumDefine.DrawType.tenDraw,select_pool_type)
    --self.shopModel:userDraw(EnumDefine.DrawType.tenDraw,select_pool_type)
end


function M:RefershNewPoolBtns(rootNameStr)
    local root = self.uiElemsBinder[rootNameStr or "newPoolRoot"]
    if root then
        local root_ele = CommonHelper.GetUIElemBinder(root)
        local isNewPoolOpened = self.shopModel:IsNewPoolDrawed()
        root_ele.newPoolSkinBtnTxt.text = i18NStr.DRAW_RECOMMENDED_SHOP_BTN
        root_ele.tenDrawBtnTxt.text = i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN
        root_ele.maxDrawBtnTxt.text = i18NStr.DRAW_RECOMMENDED_TEN_DRAW_BTN_LIMIT
        root_ele.timeShow:SetActive(isNewPoolOpened)
        root_ele.canDrawGo:SetActive(not isNewPoolOpened)
        root_ele.maxDrawBtnTxt.gameObject:SetActive(isNewPoolOpened)
        if isNewPoolOpened then
            root_ele.newPoolDrawBtn:SetState(EnumDefine.ButtonState.Gray)
        else
            root_ele.newPoolDrawBtn:SetState(EnumDefine.ButtonState.Normal)
        end
        local isNewPoolSkinOpened = self.shopModel:IsNewPoolSkinOpened()
        root_ele.newPoolSkinBtnReddot:SetActive(not isNewPoolSkinOpened)
        for i=1,4 do
            root_ele.rolesTexts[i].text = i18NStr.AWAKEN
        end
    end
end

function M:GetPoolBgm()
    if self.cur_pool_ins then
        return self.cur_pool_ins:GetCustomBgm()
    end
    return nil
end

function M:CheckNewPoolDrawRed()
    local uiElemsBinder = self.uiElemsBinder
    local redClicked = self.shopModel:IsNewPoolCheckRed()
    uiElemsBinder.newPoolReddot1:SetActive(not redClicked)
    uiElemsBinder.newPoolReddot2:SetActive(not redClicked)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.detailBtnName.text = i18NStr.DRAW_DETIAL_BTN
    uiElemsBinder.shopBtnName.text = i18NStr.DRAW_REDEEM_BTN
    uiElemsBinder.oneDrawBtnTxt.text = i18NStr.DRAW_ONE_DRAW_BTN
    uiElemsBinder.tenDrawBtnTxt.text = i18NStr.DRAW_TEN_DRAW_BTN
    uiElemsBinder.tenDrawBtnTxt.text = i18NStr.DRAW_TEN_DRAW_BTN
    uiElemsBinder.title.text = i18NStr.DRAW_NEW_TIT
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.skipText.text = i18NStr.SKIP_EFFECT_TIP
    uiElemsBinder.skinDes.text = i18NStr.SHOP_TAB_NAME_6
    if self.jumpPoolSkinId then
        if self.isFanchang then
            uiElemsBinder.skinFlagText.text = i18NStr.outfit_return
        else
            local skin_cfg = Configuration.role_skin_config[self.jumpPoolSkinId]
            if skin_cfg.limit_name and skin_cfg.limit_name ~= "" then
                uiElemsBinder.skinFlagText.text = i18NStr[skin_cfg.limit_name]
            else
                uiElemsBinder.skinFlagText.text = i18NStr.SHOP_LIMIT_TIME
            end
        end
        uiElemsBinder.skinName.text = i18NStr["skin_name_"..self.jumpPoolSkinId]
    else
        uiElemsBinder.skinName.text = ""
        uiElemsBinder.skinFlagText.text = ""
    end
    self.poolTabs:UpdateLanguage()
    for _,v in pairs(self.bodys or {}) do
        v:UpdateLanguage()
    end
    self:RefershNewPoolBtns()
end

return M
