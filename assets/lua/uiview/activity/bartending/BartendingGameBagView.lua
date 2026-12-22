--[[
    %@des
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local lightColor = Color.New(0,0, 0, 1)
local greyColor = Color.New(1, 1, 1, 1)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class BartendingGameBagViewBinder
---@field ruleBtn UnityEngine.GameObject
---@field tipBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field currencyBtn UnityEngine.GameObject
---@field addBtn UnityEngine.GameObject
---@field drinkItem UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field materialText1 UnityEngine.UI.Text
---@field materialText2 UnityEngine.UI.Text
---@field materialText3 UnityEngine.UI.Text
---@field preDrinkIcon UnityEngine.UI.Image
---@field titleText UnityEngine.UI.Text
---@field drinkDesc UnityEngine.UI.Text
---@field drinkNameText UnityEngine.UI.Text
---@field materialNameText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type BartendingGameBagViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    ---@type UIResLoaderComponent
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type BartendingModel
    self.BartendingModel = GameModules.ModelMgr:GetModel(EModelType.BartendingModel)
    ---@type ActivityModel
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.item_listView = SimpleListView.new(self.uiElemsBinder.content,self.uiElemsBinder.drinkItem, self.OnInitWineItem, self.OnUpdateWineItem, self)
    self.memuItemBinderList = {}
    for i,itemGo in ipairs(self.uiElemsBinder.memuList) do
        local binder = CommonHelper.GetUIElemBinder(itemGo)
        table.insert(self.memuItemBinderList, binder)
    end
    self.curSelectId =  nil
end

function M:OnShow()
    self.BartendingModel:bunnyGirlUserWineCabinet()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTipBtn)

    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.RefreshCurrency)
    Event.AddSelfListener(self, NetEvt.bunnyGirlUserWineCabinet, self.OnBunnyGirlUserWineCabinet)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:RefreshCurrency()
    local currNum=self.bagpackModel:GetItemNum(EnumDefine.ItemID.BartendCoin)
    self.uiElemsBinder.currencyNum.text=FormatUtil.FormatAmout7(currNum)
end

function M:OnBunnyGirlUserWineCabinet()
    ---@type BunnyGirlWineData[]
    self.bartendBagDatas = self.BartendingModel:GetBunnyGirlWineDatas()
    table.sort(self.bartendBagDatas,function(a, b)
        return a.id < b.id
    end)
    self:OnSelectItem(self.bartendBagDatas[1])
    self.item_listView:UpdateListData(self.bartendBagDatas)
end

---@param bartendBagData BunnyGirlWineData
function M:OnSelectItem(bartendBagData)
    local wineId = bartendBagData.id
    self.curSelectId = wineId
    local wineCfg = Configuration.bartending_config[wineId]
    local formula = wineCfg.formula
    self.memuItemBinderList[1].materialText.text = i18NStr["activity_bunny_name_"..formula[1]]
    if bartendBagData.isUnlock then
        self.uiElemsBinder.preDrinkLockIcon.gameObject:SetActive(false)
        self.uiElemsBinder.titleText.text = i18NStr["activity_bunny_name_"..bartendBagData.id]
        self.uiElemsBinder.drinkDesc.text = i18NStr["activity_bunny_propst_"..bartendBagData.id]
        self.uiElemsBinder.preDrinkIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", "icon_jiweijiu_"..bartendBagData.id)
        for i=2,3 do
            self.memuItemBinderList[i].materialText.gameObject:SetActive(true)
            self.memuItemBinderList[i].materialText.text = i18NStr["activity_bunny_name_"..formula[i]]
            self.memuItemBinderList[i].locked:SetActive(false)
        end
    else
        self.uiElemsBinder.titleText.text = i18NStr.activity_bunny_tip_018
        self.uiElemsBinder.drinkDesc.text = i18NStr.activity_bunny_tip_019
        for i=2,3 do
            self.memuItemBinderList[i].materialText.gameObject:SetActive(false)
            self.memuItemBinderList[i].locked:SetActive(true)
        end
        local str1 = "left_zuo_cocktail_" .. wineId
        local wineStr = str1 .."_suo"
        self.uiElemsBinder.preDrinkIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", wineStr)
        self.uiElemsBinder.preDrinkLockIcon.gameObject:SetActive(true)
    end
    self.uiElemsBinder.preDrinkIcon:SetNativeSize()
end

function M:OnClickItem(go,itemInfo)
    self:OnSelectItem(itemInfo.data)
    self.item_listView:ReloadDatas()
end

function M:OnInitWineItem(itemInfo)
    local elemsBinder = itemInfo.elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.itemClick, self.OnClickItem, itemInfo)
end

---@param itemData BunnyGirlWineData
function M:OnUpdateWineItem(item_info, itemData, data_idx)
    local elemsBinder = item_info.elemsBinder
    local wineId = itemData.id
    local isSelected = wineId == self.curSelectId
    local isUnlock = itemData.isUnlock
    elemsBinder.lockIcon:SetActive(not isUnlock)
    local bgStr = isSelected and "left_zuo_mingcheng_xuanzhong_di" or "left_zuo_mingcheng_di"
    elemsBinder.titleBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", bgStr)
    local str1 = "left_zuo_cocktail_" .. wineId
    local wineStr = str1
    if isUnlock then
        if isSelected then
            wineStr = str1 .."_xuanzhong"
        end
    else
        wineStr = str1 .."_suo"
    end
    elemsBinder.drinkIcon.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("BartendingGameBag", wineStr)
    elemsBinder.drinkNameText.text = i18NStr["activity_bunny_name_"..wineId]
    elemsBinder.drinkNameText.color = isSelected and lightColor or greyColor
end

function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.BartendingRule)
end

function M:OnClickTipBtn()
    CommonHelper.GameFlowLog("activity_bunny_info_display")
    UIHelper.ShowView(UIViewDef.BartendingGuide)
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
