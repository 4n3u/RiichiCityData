--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/9/15 18:20:29
    Comment: 
]]
local UIToggleComp =  require "UIView.Common.UIToggleComp"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local giftItemsShow = {
    [1] = 10007,
    [2] = 15060,
    [3] = 14091,
    [4] = 10003,
    [5] = 10007,
    [6] = 15061,
    [7]= 14092,
    [8] = 10003,
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local curSelectValue = csharp.PlayerPrefs.GetInt(PrefsKey.special_giftbag_newPopWiondow, 1)
    if curSelectValue == 0 then
        self.show_not_pop = false
    else
        self.show_not_pop = true
    end
    self.selectToggle = UIToggleComp.new(self.uiElemsBinder.selectToggle, self.show_not_pop, nil, function(is_select,idx)
        self:OnSelectToggle(is_select,idx)
    end,self)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
end

function M:OnShow()
    --[[local uiElemsBinder = self.uiElemsBinder
    for i,itemId in pairs(giftItemsShow) do
        local iconImg = uiElemsBinder.icons[i]
        local cfg_item = Configuration.item_config[itemId]
        iconImg.sprite = self.uiResLoaderCmptCache:LoadItem(cfg_item.icon)
        iconImg:SetNativeSize()
    end]]

end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    for i,itemId in pairs(giftItemsShow) do
        local go = uiElemsBinder.rewardItemClickGos[i]
        UITools.AddSelfClickHandle(self, go, self.OnClickItemGo,itemId)
    end
    UITools.AddSelfClickHandle(self,uiElemsBinder.goToBuyButton, self.OnClickGoToBuyButton)
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickItemGo(go,itemId)
    UIHelper.ShowView(UIViewDef.ItemTips, {itemID = itemId, num = 1}, go.transform.position)
end

function M:OnClickGoToBuyButton()
    --检测当前是否有清美礼包，有优先跳清美
    local isHaveQM = self:IsCanHaveGiftByType(EnumDefine.SpecialPackType.NewGiftQM)
    --local isHaveHN = self:IsCanHaveGiftByType(EnumDefine.SpecialPackType.NewGiftHN)
    if isHaveQM then
        UIHelper.ShowView(UIViewDef.SpecialPack, false, EnumDefine.SpecialPackType.NewGiftQM)
        CommonHelper.GameFlowLog("feature_specialpack3_homepage_popup_click",nil,nil,1000105)
    else
        UIHelper.ShowView(UIViewDef.SpecialPack, false, EnumDefine.SpecialPackType.NewGiftHN)
        CommonHelper.GameFlowLog("feature_specialpack3_homepage_popup_click",nil,nil,1000205)
    end
    self.activityModel:clickPopWindows(1,self.show_not_pop)
    self:Close()
end

function M:IsCanHaveGiftByType(type)
    local giftData = self.activityModel:GetSpecialPackByType(type)
    local isHave = false
    if giftData then
        for i,v in pairs(giftData.nestedGifts) do
            if v.state ~= 3 then
                isHave = true
                break
            end
        end
    end
    return isHave
end

function M:OnSelectToggle(is_select)
    self.show_not_pop = is_select
    csharp.PlayerPrefs.SetInt(PrefsKey.special_giftbag_newPopWiondow, self.show_not_pop and 1 or 0)
end

function M:OnClickClose()
    self.activityModel:clickPopWindows(1,self.show_not_pop)
    self:Close()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.hNnameText.text = i18NStr["role_name_" .. 10002]
    uiElemsBinder.hNskinNameText.text = i18NStr["skin_name_" .. 1000205]
    uiElemsBinder.qMnameText.text = i18NStr["role_name_" .. 10001]
    uiElemsBinder.qMskinNameText.text = i18NStr["skin_name_" .. 1000105]
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
