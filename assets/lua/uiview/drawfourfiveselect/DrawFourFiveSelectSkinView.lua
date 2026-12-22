--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MAX_UP_ROLE_COUNT = 2

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DrawFourFiveSelectSkinViewBinder
---@field closeBtn UnityEngine.GameObject
---@field titleTxt UnityEngine.UI.Text
---@field okTxt UnityEngine.UI.Text
---@field newPoolNotGetText UnityEngine.UI.Text
---@field okbtn ButtonAnimation
---@field useText UnityEngine.Component
---@field originPrice UnityEngine.UI.Text
---@field poster UnityEngine.UI.Image
---@field shopName UnityEngine.UI.Text
---@field shopDesc UnityEngine.UI.Text
---@field priceName UnityEngine.UI.Text
---@field costIcon UnityEngine.UI.Image
---@field pageNumberText UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field left_Button UnityEngine.GameObject
---@field right_Button UnityEngine.GameObject
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type DrawFourFiveSelectSkinViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    self.curPage = 1
end

function M:OnShow(optionSkinDatas)
    self.curPage = 1
    --self.timerTable = TimerTable.new()
    ---@type optionalSkinChooseInfo
    self.optionSkinDatas = optionSkinDatas or {}
    self.maxSkinSelect = #self.optionSkinDatas
    self.isLookAll = false
    if self.maxSkinSelect <= 1 then
        self.isLookAll = true
    end
    self:RefreshInfo()
    if self.maxSkinSelect > 1 then
        self.timerTable = TimerTable.new()
        self.timerTable:Append(function()
            self:OnClickRight()
        end,3,1)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfButtonClick(self,uiElemsBinder.okbtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.left_Button, self.OnClickLeft)
    UITools.AddSelfClickHandle(self, uiElemsBinder.right_Button, self.OnClickRight)
    Event.AddSelfListener(self,NetEvt.dualSkinStart,self.OnOptionalSkinChooseUp)
    Event.AddSelfListener(self,NetEvt.dualSkinChoose,self.OnOptionalSkinChooseUp)
end

function M:OnClickLeft()
    if self.curPage <= 1 then
        return
    end
    self.curPage = self.curPage - 1
    self:RefreshInfo()
end

function M:OnClickRight()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
    if self.curPage >= self.maxSkinSelect then
        return
    end
    self.curPage = self.curPage + 1
    if self.curPage >= self.maxSkinSelect then
        self.isLookAll = true
    end
    self:RefreshInfo()
end

function M:RefreshInfo()
    local uiElemsBinder = self.uiElemsBinder
    ---@type ShopModel
    self.shopModel = GameModules.ModelMgr:GetModel(EModelType.Shop)
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)
    local curSkinData = self.optionSkinDatas[self.curPage]

    uiElemsBinder.originPrice.text = curSkinData.currencyNum
    uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.ShopSkins, "shop_skin_big_" .. curSkinData.skinId)

    local skin_cfg_item = Configuration.role_skin_config[curSkinData.skinId]
    uiElemsBinder.shopName.text = i18NStr["skin_name_"..curSkinData.skinId]
    uiElemsBinder.shopDesc.text = i18NStr["role_name_"..skin_cfg_item.role_id]
    uiElemsBinder.costIcon.sprite = UIHelper.LoadCostIcon(curSkinData.currencyId, self.uiResLoaderCmptCache)
    uiElemsBinder.pageNumberText.text = string.format("%s/" .. MAX_UP_ROLE_COUNT, self.curPage)
    if curSkinData.skinId == 1001202 or curSkinData.skinId == 1001203 then
        uiElemsBinder.shopDesc.text =  string.format("<color=#FF464A>%s</color>",i18NStr.SPECIAL_SKIN_BUY_TIP_1001202)
    else
        uiElemsBinder.shopDesc.text = i18NStr["role_name_"..skin_cfg_item.role_id]
    end
    self:RefershBtnState()

    self.uiElemsBinder.posterAnimator:Play("ACPP_TaskItem",0,0)
    CommonHelper.GameFlowLog("activity_45rd_self_outfit_confirm_pop_show",self.curPage)
end

function M:RefershBtnState()
    local uiElemsBinder = self.uiElemsBinder
    if self.maxSkinSelect <= 1 then
        uiElemsBinder.down.gameObject:SetActive(false)
        self.uiElemsBinder.okbtn:SetState(EnumDefine.ButtonState.Normal)
    else
        uiElemsBinder.down.gameObject:SetActive(true)
        uiElemsBinder.left_Button.gameObject:SetActive(self.curPage > 1)
        uiElemsBinder.right_Button.gameObject:SetActive(self.curPage < self.maxSkinSelect)
        self.uiElemsBinder.okbtn:SetState(self.isLookAll and EnumDefine.ButtonState.Normal or EnumDefine.ButtonState.Gray)
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    CommonHelper.GameFlowLog("activity_45rd_self_outfit_pop_confirm_click")
    if not self.isLookAll then
        CommonHelper.ShowTips(i18NStr.activity_45rd_selfpick_outfit_toast1)
        return
    end
    local curSkinData = self.optionSkinDatas[self.curPage]
    local curSelectSkins = {}
    for i,v in pairs(self.optionSkinDatas) do
        table.insert(curSelectSkins,v.skinId)
    end
    ---@type SpecialBag
    local poolData =  self.activityModel:GetSpecialPackByType(EnumDefine.SpecialPackType.FourFiveSelectedSkin)
    if poolData.optionalSkin.isStart then
        self.shopModel:dualSkinChoose(poolData.optionalSkin.activityId,curSelectSkins)
    else
        self.shopModel:dualSkinStart(poolData.optionalSkin.activityId,0,curSelectSkins)
    end
end

function M:OnOptionalSkinChooseUp(data,req_data)
    self:Close()
    self.activityModel:specialBag()
    local names = {}
    for _, skinId in ipairs(req_data.skinIds) do
        table.insert(names, i18NStr["skin_name_"..skinId])
    end
    local tips
    if #names > 1 then
        tips = string.format(i18NStr.activity_45rd_selfpick_oufit_popup,names[1],names[2])
    else
        tips = string.format(i18NStr.activity_45rd_selfpick_oufit_popup_one,names[1] or " ")
    end
    UIHelper.ShowView(UIViewDef.Prompt, tips, nil, function()
        UIHelper.ShowView(UIViewDef.Shop, EnumDefine.storeFirst.skinFeatured,nil,nil,req_data.skinId)
        CommonHelper.GameFlowLog("activity_45rd_go_buy_pop_click")
    end, nil, i18NStr.selfpick_oufit_btn_buy, true, nil)
    CommonHelper.GameFlowLog("activity_45rd_go_buy_pop_show")
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M