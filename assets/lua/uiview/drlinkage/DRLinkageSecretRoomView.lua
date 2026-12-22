--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"
--local SimpleListView = require "UIView.Common.SimpleListView"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

local roleInfoCfg = {
    [1] = {nameImgPath = "center_mingcheng_1_mingzi",yandanImgPath = "center_zidan_zidan1_zi",roleImgPath = "center_renwu_renwu1"},
    [2] = {nameImgPath = "center_mingcheng_2_mingzi",yandanImgPath = "center_zidan_zidan2_zi",roleImgPath = "center_renwu_renwu2"},
    [3] = {nameImgPath = "center_mingcheng_3_mingzi",yandanImgPath = "center_zidan_zidan3_zi",roleImgPath = "center_renwu_renwu3"},
    [4] = {nameImgPath = "center_mingcheng_4_mingzi",yandanImgPath = "center_zidan_zidan4_zi",roleImgPath = "center_renwu_renwu4"},
    [5] = {nameImgPath = "center_mingcheng_2_mingzi",yandanImgPath = "center_zidan_zidan2_zi",roleImgPath = "center_renwu_renwu2-2"},
}

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DRLinkageSecretRoomViewBinder
---@field closeBtn UnityEngine.GameObject
---@field ruleBtn UnityEngine.GameObject
---@field tipsBtn UnityEngine.GameObject
---@field currencyClick UnityEngine.GameObject
---@field drawBtn UnityEngine.GameObject
---@field currencyText UnityEngine.UI.Text

function M:OnBindVariable()
    ---@type DRLinkageSecretRoomViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)


    ---@type DRLinkageModel
    self.DRLinkageModel = GameModules.ModelMgr:GetModel(EModelType.DRLinkageModel)
    ---@type BagpackModel
    self.bagpackModel = GameModules.ModelMgr:GetModel(EModelType.Bagpack)

    self.roleBinders = {}
    for i,go in pairs(self.uiElemsBinder.roleStateList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.roleBinders,binder)
    end
    self.itemBinders = {}
    for i,go in pairs(self.uiElemsBinder.giftList) do
        local binder = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemBinders,binder)
    end
end

function M:OnShow()
    self.DRLinkageModel:drBackRoomInfo()
    local data = self.DRLinkageModel:GetdrInfoData()
    self.uiElemsBinder.drawRed:SetActive(data.redPointBackRoom)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRuleBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipsBtn, self.OnClickTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.drawBtn, self.OnClickDrawBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.currencyClick, self.OnClickCurrencyClick)

    for index,bindr in pairs(self.roleBinders) do
        UITools.AddSelfClickHandle(self, bindr.roleClick, self.OnClickRoleItem,index)
    end
    for index,bindr in pairs(self.itemBinders) do
        UITools.AddSelfClickHandle(self, bindr.itemClick, self.OnClickGiftItem,index)
    end

    Event.AddSelfListener(self, NetEvt.userItemList, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.cmd_refresh_currency, self.OnExpNumChange)
    Event.AddSelfListener(self, NetEvt.drBackRoomInfo, self.OndrBackRoomInfo)
    Event.AddSelfListener(self, InternalEvt.redfershDRRed, self.OnRefershRed)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickDrawBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageDraw)
end

function M:OnRefershRed()
    local data = self.DRLinkageModel:GetdrInfoData()
    self.uiElemsBinder.drawRed:SetActive(data.redPointBackRoom)
end

function M:OndrBackRoomInfo()
    self:OnRefershView()
end

function M:OnClickGiftItem(go,index)
    local giftList = self.DRLinkageModel:GetGiftList()
    if giftList[index] then
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = giftList[index], num = 1}, go.transform.position)
    end
end

function M:OnClickRoleItem(go,index)
    UIHelper.ShowView(UIViewDef.DRLinkageGift,index)
end

function M:OnRefershView()
    ---@type drBackRoomInfo
    local drChapterInfoData = self.DRLinkageModel:GetdrBackRoomInfoData()
    local uiElemsBinder = self.uiElemsBinder
    local roleDatas = drChapterInfoData.roleExploreList
    for i,bindr in pairs(self.roleBinders) do
        self:SetRoleData(bindr,roleDatas[i],i)
    end
    self:OnExpNumChange()
end

function M:RefershGiftNum()
    local giftList = self.DRLinkageModel:GetGiftList()
    for index,giftItemId in ipairs(giftList) do
        local itemBinder = self.itemBinders[index]
        itemBinder.giftNum.text = self.bagpackModel:GetItemNum(giftItemId)
    end
end

---@param roleData drRoleExplore
function M:SetRoleData(roleBinder,roleData,index)
    roleBinder.roleImg.gameObject:SetActive(true)
    if index == 2 then
        local isShowExtraRole = self.DRLinkageModel:CheckIsShowExraRole()
        if isShowExtraRole then
            roleBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRLinkageSecretRoom", "center_renwu_renwu2-2")
            roleBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite("center_mingcheng_5_mingzi", "DRLinkageSecretRoom", self.uiResLoaderCmptCache)
        else
            roleBinder.roleImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("DRLinkageSecretRoom", "center_renwu_renwu2")
            roleBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite("center_mingcheng_2_mingzi", "DRLinkageSecretRoom", self.uiResLoaderCmptCache)
        end
    else
        roleBinder.roleNameImg.sprite = LocalizationUtil.GetLanSprite("center_mingcheng_"..index.."_mingzi", "DRLinkageSecretRoom", self.uiResLoaderCmptCache)
    end
    roleBinder.roleNameImg:SetNativeSize()
    roleBinder.lightImg.sprite = LocalizationUtil.GetLanSprite("center_zidan_zidan"..index.."_zi", "DRLinkageSecretRoom", self.uiResLoaderCmptCache)
    roleBinder.lightImg:SetNativeSize()
    roleBinder.precentNum.text = roleData.value.."%"
    local itemNum = self.bagpackModel:GetItemNum(roleData.bulletItemId)
    roleBinder.lightGo:SetActive(itemNum > 0)
end

function M:OnExpNumChange()
    local heiBaiXiongTextNum = self.bagpackModel:GetItemNum(EnumDefine.ItemID.HeiBaiXiongCoin)
    self.uiElemsBinder.currencyText.text = FormatUtil.FormatAmout7(heiBaiXiongTextNum)
    self:RefershGiftNum()
end


function M:OnClickRuleBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageGuide)
end

function M:OnClickTipsBtn()
    UIHelper.ShowView(UIViewDef.DRLinkageRule,3)
end

function M:OnClickCurrencyClick(go)
    local pos = go.transform.position
    pos.y = pos.y - 0.05
    UIHelper.ShowView(UIViewDef.RTDirectTips, i18NStr["item_des_"..10059], pos)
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
