local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class ActivityNormalSignViewBinder
---@field closeBtn UnityEngine.GameObject
---@field mask UnityEngine.GameObject
---@field content UnityEngine.RectTransform
---@field timeRefershText UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field goodsItem UnityEngine.GameObject
---@field goBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type ActivityNormalSignViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type NormalSignModel
    self.normalSignModel = GameModules.ModelMgr:GetModel(EModelType.NormalSignModel)
    self.listView = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.goodsItem, self.OnInitItem, self.OnUpdateItem, self)

    -- 去掉按钮
    uiElemsBinder.goButton:SetActive(false)
    uiElemsBinder.receiveButton:SetActive(false)
end

function M:OnShow()
    self.normalSignModel:commonSignPage()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.ruleBtn, self.OnClickRule)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.goButton, self.OnClickGo)

    Event.AddSelfListener(self, NetEvt.commonSignPage, self.OnUpdateSignPage)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    self.uiElemsBinder.timeTxt.text = DateUtil.TransLocalTimeByStr(i18NStr.Sign_ST_time_1)
    self.uiElemsBinder.timeTipsText.text = DateUtil.TransLocalTimeByStr("<#1722024000#6#>")
end

--region 注册事件

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
end

---@param data commonSignAward
function M:OnUpdateItem(item_info, data, data_idx)
    local item_cfg = Configuration.item_config[data.itemID]
    local elemsBinder = item_info.elemsBinder
    elemsBinder.numTxt.text = data.itemNum
    elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
    elemsBinder.icon:SetNativeSize()
    elemsBinder.receivedMask:SetActive(data.status == EnumDefine.AwardStatus.DoneReceive)
    elemsBinder.imgRed:SetActive(data.status == EnumDefine.AwardStatus.CanReceive)
    elemsBinder.frameIndex1:SetActive(data.status ~= EnumDefine.AwardStatus.CanReceive)
    elemsBinder.frameIndex2:SetActive(data.status == EnumDefine.AwardStatus.CanReceive)
    elemsBinder.bg1:SetActive(data.status ~= EnumDefine.AwardStatus.CanReceive)
    elemsBinder.bg2:SetActive(data.status == EnumDefine.AwardStatus.CanReceive)
    elemsBinder.imgIndex.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityNormalSign", string.format("items_number_index_%s",data_idx))
    elemsBinder.imgIndex:SetNativeSize()
    local isSpecial = data_idx == 3 or data_idx == 5 or data_idx == 7
    elemsBinder.frame1:SetActive(not isSpecial)
    elemsBinder.frame2:SetActive(isSpecial)
    LocalizationUtil.UpdateUILanguage(elemsBinder)
end

function M:OnClickItem(go, item_info)
    local pos = go.transform.position
    local data = item_info.data
    if data.status == EnumDefine.AwardStatus.CanReceive then
        self.normalSignModel:commonSignAward()
    else
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = data.itemID}, pos)
    end
end

function M:OnClickGo()
    self.normalSignModel:commonSignAward()
end

function M:OnClickRule()
    UIHelper.ShowView(UIViewDef.ActivityNormalSignRule)
end

--endregion

--region 网络事件

function M:OnUpdateSignPage()
    ---@type commonSignPage
    local signPageData = self.normalSignModel:GetSignPageData()
    self.listView:UpdateListData(signPageData.awards)
    local canReceive = false
    for k, v in ipairs(signPageData.awards) do
        if v.status == EnumDefine.AwardStatus.CanReceive then
            canReceive = true
            break
        end
    end
    self.uiElemsBinder.goButton:SetActive(false)
    self.uiElemsBinder.receiveButton:SetActive(false)
end

--endregion

return M
