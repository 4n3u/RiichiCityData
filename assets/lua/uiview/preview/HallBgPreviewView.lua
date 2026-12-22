--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/9/25 17:27:18
    Comment:     背景预览
]]
local SwimBgSpineInteractive = require "UIView/Common/SwimBgSpineInteractive"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local offset_x = 0.2
function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.product_info = nil
    self.topcurrencyView = nil
    self.bg_id = nil
    self.res_name = nil
    self.show_day = true
    --判断，显示是白天还是晚上
    local curDateTime = csharp.DateTime.Now
    local Hour = curDateTime.Hour
    if Hour <= 7 or Hour >= 19 then
        self.show_day = false
    end
end

function M:OnInitChildView()
    local tmpUIElemsBinder = self.uiElemsBinder
    self.topcurrencyView = self:CreateChildView(nil, UISubViewDef.TopCurrency, tmpUIElemsBinder.currencyNode)
end


function M:OnShow(id,product_info)
    self.bg_id = id
    self.topcurrencyView:Show()
    self.product_info = product_info
    self.curLive2dBgState = 0
 
    local uiElemsBinder = self.uiElemsBinder
    local item_cfg = Configuration.item_config[id]
    if item_cfg then
        self:RefrshHallBg()
        if id ~= 25002 and id ~= 25001 and id ~= 25013 and id ~= 25014 then
            uiElemsBinder.bgName.gameObject:SetActive(true)
            uiElemsBinder.bgName.sprite = LocalizationUtil.GetLanSprite("bg_sale_name_big_"..id, EnumDefine.AtlasName.ShopNewBackGround, self.uiResLoaderCmptCache)
            uiElemsBinder.bgName:SetNativeSize()
        else
            uiElemsBinder.bgName.gameObject:SetActive(false)
        end
        uiElemsBinder.scrollView.horizontalNormalizedPosition = 0.5
    end

    if product_info then
        --是否已经拥有
        if product_info.isExchangeLimit then
            uiElemsBinder.ownBtn:SetActive(true)
            uiElemsBinder.buyBtn:SetActive(false)
        else
            uiElemsBinder.buyBtn:SetActive(true)
            uiElemsBinder.ownBtn:SetActive(false)
        end
        --价格
        uiElemsBinder.icon.sprite = UIHelper.LoadCostIcon(product_info.currencyID, self.uiResLoaderCmptCache)
        uiElemsBinder.price.text = product_info.currencyNum
    else
        uiElemsBinder.buyBtn:SetActive(false)
    end
    local isSpecial = GameHelper.IsLive2dBg(self.bg_id)
    self.uiElemsBinder.switchBtn:SetActive(not isSpecial or self.bg_id == 25017)
    self.uiElemsBinder.specialSwitchBtn:SetActive(isSpecial)
    self.uiElemsBinder.live2DFlag:SetActive(isSpecial)
    self.uiElemsBinder.limitBgFlag:SetActive(isSpecial)
    if isSpecial then
        uiElemsBinder.limitBgFlagImg.sprite = LocalizationUtil.GetLanSprite("bg_sale_limit" , "ShopNewBackGround", self.uiResLoaderCmptCache)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.buyBtn, self.OnClickBuy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.leftBtn, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.rightBtn, self.OnClickRight)
    UITools.AddSelfClickHandle(self, uiElemsBinder.switchBtn, self.OnClickSwitch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.specialSwitchBtn, self.OnClickSpecialSwitchBtn)
    Event.AddSelfListener(self, NetEvt.buyProduct, self.OnBuyProduct)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.swimBgSpineInteractive then
        self.swimBgSpineInteractive:Destroy()
        self.swimBgSpineInteractive = nil
    end
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickBuy()

    if self.product_info then
        UIHelper.ShowView(UIViewDef.ShopBuyHallBg,self.product_info)
    end
end

function M:OnClickLeft()
    local uiElemsBinder = self.uiElemsBinder
    local hor_val = uiElemsBinder.scrollView.horizontalNormalizedPosition
    local cur_val = math.max(hor_val - offset_x,0)
    uiElemsBinder.scrollView.horizontalNormalizedPosition = cur_val
end

function M:OnClickRight()
    local uiElemsBinder = self.uiElemsBinder
    local hor_val = uiElemsBinder.scrollView.horizontalNormalizedPosition
    local cur_val = math.min(hor_val + offset_x,1)
    uiElemsBinder.scrollView.horizontalNormalizedPosition = cur_val
end

function M:OnClickSwitch()
    self.show_day = not self.show_day
    self:RefrshHallBg()
end

function M:OnClickSpecialSwitchBtn()
    local isSpecial = GameHelper.IsLive2dBg(self.bg_id)
    if not isSpecial then
        return
    end
    if self.curLive2dBgState == 0 then
        self.curLive2dBgState = 1
    elseif self.curLive2dBgState == 1 then
        self.curLive2dBgState = 0
    end
    if self.bg_id == 25010 then
        local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
        local isShowXianShi = self.curLive2dBgState == 0
        ele.mingtanBg:SetActive(not isShowXianShi)
        ele.xianshiBg:SetActive(isShowXianShi)
    elseif self.bg_id == 25017 then
        self.swimBgSpineInteractive:SetBgState(self.curLive2dBgState == 0,not self.show_day)
    end
    self:RefrshSpecialHallBtn()
end

function M:RefrshSpecialHallBtn()
    self.curLive2dBgState = self.curLive2dBgState or 0
    if self.bg_id == 25010 then
        self.uiElemsBinder.specialSwitchIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNewBackGround",self.curLive2dBgState == 0 and "bg_sale_change2" or "bg_sale_change")
    elseif self.bg_id == 25017 then
        self.uiElemsBinder.specialSwitchIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ShopNewBackGround",self.curLive2dBgState == 0 and "bg_sale_change_25017_1" or "bg_sale_change_25017_2")
    end
end

function M:RefrshHallBg()
    if self.swimBgSpineInteractive then
        self.swimBgSpineInteractive:Destroy()
        self.swimBgSpineInteractive = nil
    end
    if GameHelper.IsLive2dBg(self.bg_id) then
        if self.live2dHallBg then
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end
        if self.bg_id == 25010 then
            local prefab = GameModules.ResMgr:LoadPrefab(EResType.HallBgPrefabs,"MintanSpecialHallBg")
            local go = FunctionUtil.newObject(prefab,self.uiElemsBinder.content.transform)
            self.live2dHallBg = go
            local ele =  CommonHelper.GetUIElemBinder(self.live2dHallBg)
            local isShowXianShi = self.curLive2dBgState == 0
            ele.mingtanBg:SetActive(not isShowXianShi)
            ele.xianshiBg:SetActive(isShowXianShi)
        elseif self.bg_id == 25017 then
            self.swimBgSpineInteractive = SwimBgSpineInteractive.new(self.uiElemsBinder.content.transform,nil,self,true)
            self.swimBgSpineInteractive:SetBgState(self.curLive2dBgState == 0,not self.show_day)
            self:RefershSwitchBtn()
        end
        self:RefrshSpecialHallBtn()
        return
    else
        if self.live2dHallBg then
            FunctionUtil.destroy(self.live2dHallBg)
            self.live2dHallBg = nil
        end
    end

    if self.res_name == nil and self.bg_id ~= nil then
        local item_cfg = Configuration.item_config[self.bg_id]
        if item_cfg and item_cfg.res_name ~= "" then
            self.res_name = item_cfg.res_name
        end
    end
    local res_name = self.res_name or "homepage_img_bg"
    if not self.show_day then
        res_name = res_name.."_night"
    end
    self.uiElemsBinder.content.sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EnumDefine.AtlasName.HallBg, res_name)
    self:RefershSwitchBtn()
end

function M:RefershSwitchBtn()
    --刷新按钮显示
    local spr_name = self.show_day and "chess_day_switch_btn" or "chess_night_switch_btn"
    local spr = self.uiResLoaderCmptCache:LoadAtlasSpr("RoleNewSkin",spr_name)
    self.uiElemsBinder.switchIcon.sprite = spr
end

function M:OnBuyProduct()
    self:Close()
end

--界面销毁
function M:OnDestroy()
  
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.ownTxt.text = i18NStr.SHOP_ALD_HAVE
end


return M
