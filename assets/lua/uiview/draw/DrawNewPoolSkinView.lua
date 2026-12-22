local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
---@class DrawNewPoolSkinView
local M = class(UIViewBase)

local roleIdToImgPath = {}
roleIdToImgPath[10006] = "card_xinshou_shop_skin_tianhaixiyue"
roleIdToImgPath[10004] = "card_xinshou_shop_skin_jiuguilianxin"
roleIdToImgPath[10003] = "card_xinshou_shop_skin_dongfangzhi"
roleIdToImgPath[10005] = "card_xinshou_shop_skin_wushilanshazi"

local BuyState = {}
BuyState.notHaveRole = 1
BuyState.haveRoleNotSkin = 2
BuyState.haveRoleHaveSkin = 3


local get_time_step = function(nTime)
    local d, h, m, s
    d = math.floor(nTime / 3600 / 24)
    nTime = nTime - 3600 * 24 * d
    h = math.floor(nTime / 3600)
    nTime = nTime - 3600 * h
    m = math.floor(nTime / 60)
    s = nTime - 60 * m
    return d,h,m,s
end

local greyColor = Color.New(1, 1, 1, 1)
local lightColor = Color.New(72 / 255,23 / 255, 45 / 255, 1)


function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(countDownLeftTimer,notClickRed)
    self.countDownLeftTimer = countDownLeftTimer or 1
    self.uiElemsBinder.layoutRoot:SetActive(false)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.closeShopTimeText.text = ""
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.shopModel:newerPoolShop()
    if not notClickRed then
        self.shopModel:SetNewPoolSkinOpended(1)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    for i=1,4 do
        UITools.AddSelfClickHandle(self, uiElemsBinder.itemBtns[i], function()
            self:OnClickBuySkinBtn(i)
        end)
    end
    for i=1,4 do
        UITools.AddSelfClickHandle(self, uiElemsBinder.itemImgs[i], function()
            self:OnClickWatch(i)
        end)
    end
    Event.AddSelfListener(self, NetEvt.newerPoolShop, self.OnOpenNewerPoolShop)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable ~= nil then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateSkinItems()
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    local newPoolDrawed = self.shopModel:IsNewPoolDrawed()
    for i=1,4 do
        ---@type OpenNewerPoolData
        local skinItemData = self.shopProducts[i]
        local skinItem = self.uiElemsBinder.skinItemList[i]
        local isShowItem = true
--[[        if not newPoolDrawed then
            skinItemData.roleExist = false
        end]]
        --[[if (newPoolDrawed and not skinItemData.roleExist) or skinItemData == nil then
            isShowItem = false
        end]]
        skinItem:SetActive(isShowItem)
        if isShowItem then
            local skinItemUIElemBinder = CommonHelper.GetUIElemBinder(skinItem)
            skinItemUIElemBinder.roleNameText.text = i18NStr["role_name_" .. skinItemData.roleID]
            skinItemUIElemBinder.skinNameText.text = i18NStr["skin_name_" .. skinItemData.skinId]
            skinItemUIElemBinder.haveText.text = i18NStr.SHOP_ALD_HAVE
            skinItemUIElemBinder.notHaveText.text = i18NStr.title_display_owned_not
            skinItemUIElemBinder.noneText.text = i18NStr.SOLD_OUT
            skinItemUIElemBinder.costText.text = skinItemData.currencyNum
            skinItemUIElemBinder.roleSkinImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DrawNewPool", roleIdToImgPath[skinItemData.roleID])
            local buyState = self:GetRoleSkinBuyState(skinItemData)
            local isHaveRoleHaveSkin = buyState == BuyState.haveRoleHaveSkin
            skinItemUIElemBinder.buySkinBtn:SetState(buyState == BuyState.haveRoleNotSkin and 0 or 1)
            skinItemUIElemBinder.haveShow:SetActive(skinItemData.skinExist)
            skinItemUIElemBinder.notHaveShow:SetActive(not skinItemData.skinExist)
            skinItemUIElemBinder.canDrawGo:SetActive(not skinItemData.skinExist)
            skinItemUIElemBinder.noneText.gameObject:SetActive(skinItemData.skinExist)
            skinItemUIElemBinder.costText.color = buyState == BuyState.haveRoleNotSkin and lightColor or greyColor
        end
    end
    if newPoolDrawed then
        self:StartCountTimer()
    else
        self.uiElemsBinder.closeShopTimeText.text = ""
    end
end

function M:StartCountTimer()
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
    --[[local pool_list = self.shopModel:GetPoolList()
    for k,v in pairs(pool_list or {}) do
        if v and v.pool == EnumDefine.CardPoolType.NewbePool then
            self.countDownLeftTimer = v.leftTime
        end
    end]]

    self.countDownTimer = self.timerTable:Append(function()
        self.countDownLeftTimer = self.countDownLeftTimer - 1
        if  self.countDownLeftTimer <= 0 then
            self.countDownTimer:Stop()
            self.countDownTimer = nil
            self:OnClose()
        else
            --更新界面显示
            local d,h,m = get_time_step(self.countDownLeftTimer)
            local time_str = ""
            if d > 0  then
                --显示天数
                time_str = string.format(i18NStr.SHOP_LESS_TIME_1,d,h,m)
            else
                --显示小时
                if m > 0 then
                    time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,m)
                else
                    --不足一分钟
                    time_str = string.format(i18NStr.SHOP_LESS_TIME_2,h,1)
                end
            end
            self.uiElemsBinder.closeShopTimeText.text = string.format(i18NStr.DRAW_RECOMMENDED_SHOP_COUNTDOWN,time_str)
        end
    end,1,-1,nil,nil,true)
end

---@param skinItemData OpenNewerPoolData
function M:GetRoleSkinBuyState(skinItemData)
    local isHaveRole = skinItemData.roleExist
    local isHaveSkin = skinItemData.skinExist
    if not isHaveRole then
        return BuyState.notHaveRole
    end
    if isHaveSkin then
        return BuyState.haveRoleHaveSkin
    else
        return BuyState.haveRoleNotSkin
    end
end

function M:OnClickBuySkinBtn(index)
    ---@type OpenNewerPoolData
    local skinItemData = self.shopProducts[index]
    local buyState = self:GetRoleSkinBuyState(skinItemData)
    UIHelper.ShowView(UIViewDef.ActivityBuySkin,skinItemData,buyState,skinItemData)
    if buyState == BuyState.haveRoleHaveSkin then
        CommonHelper.GameFlowLog("tendrawtoken_outfitstore_buy_click",skinItemData.roleID,1);
    elseif buyState == BuyState.haveRoleNotSkin then
        CommonHelper.GameFlowLog("tendrawtoken_outfitstore_buy_click",skinItemData.roleID,3);
    elseif buyState == BuyState.notHaveRole then
        CommonHelper.GameFlowLog("tendrawtoken_outfitstore_buy_click",skinItemData.roleID,2);
    end
end

function M:OnClickWatch(index)
    ---@type OpenNewerPoolData
    local skinItemData = self.shopProducts[index]
    --UIHelper.ShowView(UIViewDef.Role, skinItemData.roleID, EnumDefine.RoleSubViewType.RoleSkin,skinItemData.skinId,skinItemData.skinId)
    print("OnClickWatch ");
    UIHelper.ShowView(UIViewDef.RoleSkin, skinItemData.skinId,skinItemData.roleID,0)
    CommonHelper.GameFlowLog("tendrawtoken_outfitstore_banner_click",skinItemData.roleID);
end

---@class OpenNewerPoolData
---@field roleID number 角色Id
---@field skinId number 皮肤Id
---@field currencyID number 货币ID
---@field currencyNum number 货币数量
---@field productID number 商品ID
---@field roleExist boolean 角色是否存在
---@field skinExist boolean 皮肤是否存在

function M:OnOpenNewerPoolShop(data, req_data)
    self.uiElemsBinder.layoutRoot:SetActive(true)
    ---@type OpenNewerPoolData[]
    self.shopProducts = data.products
    self:UpdateSkinItems()
end

function M:OnClickTipsBtn(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.DRAW_RECOMMENDED_SHOP_RULE, go.transform.position)
    CommonHelper.GameFlowLog("tendrawtoken_outfitstore_info_click");
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)

    self.uiElemsBinder.titleText.text = i18NStr.DRAW_RECOMMENDED_SHOP_NAME
    --SHOP_ALD_HAVE 已拥有
end


return M
