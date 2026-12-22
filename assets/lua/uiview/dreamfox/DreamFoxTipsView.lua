--[[
    %@des
]]
--local TimerTable = require "Common/TimerTable"

--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local cache_vec3 = Vector3.New(0, 0, 0)

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DreamFoxTipsViewBinder
---@field closeBtn UnityEngine.GameObject
---@field sureBtn UnityEngine.GameObject
---@field cancleBtn UnityEngine.GameObject
---@field rewardItem UnityEngine.GameObject
---@field sureText UnityEngine.UI.Text
---@field cancleText UnityEngine.UI.Text
---@field titleText UnityEngine.UI.Text
---@field passDescText UnityEngine.UI.Text
---@field rewardLayout UnityEngine.RectTransform
function M:OnBindVariable()
    ---@type DreamFoxTipsViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DreamFoxModel
    self.dreamFoxModel =  GameModules.ModelMgr:GetModel(EModelType.DreamFoxModel)

    self.item_list_view = SimpleListView.new(self.uiElemsBinder.rewardLayout, self.uiElemsBinder.rewardItem, self.OnInitItem, self.OnUpdateItem, self)
end

---@param battleData DreamFoxPlotInfo
function M:OnShow(battleData)
    local plotCfgData = self.dreamFoxModel:GetPlotCfg(battleData.id)
    local titleName = string.format("Stage %s %s",plotCfgData.stageLevel,i18NStr[plotCfgData.plotName])
    self.uiElemsBinder.titleText.text = titleName
    self.uiElemsBinder.passDescText.text = i18NStr.act_3anniv_plot_tips_001
    self.isRewarded = battleData.status == EnumDefine.DreamFoxPlotStatu.Rewarded
    self.item_list_view:UpdateListData(battleData.awardList)
    self.plotCfgData = plotCfgData
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.OnClickSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickSureBtn()
    local data = self.dreamFoxModel:GetBattlePlotCfg(self.plotCfgData.stageLevel)
    --进入战斗
    UIHelper.ShowView(UIViewDef.RogueLikeGameMain,data.roleId,data.level,data.map_idx,data.difficulty,data.shop_addition_list,function()
        UIHelper.ShowView(UIViewDef.DreamFoxMain)
        UIHelper.ShowView(UIViewDef.DreamFoxPlot)
        --self.dreamFoxModel:anniversary3DoneLevel(self.plotCfgData.id)
    end)
    self:Close()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:OnInitItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.icon.gameObject, self.OnClickItem, item_info)
end

function M:OnUpdateItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local category = data.category
    if category == EnumDefine.Category.Title then
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadTitle(data.itemId)
        elemsBinder.icon:SetNativeSize()
        elemsBinder.icon.transform.localScale = cache_vec3:Set(0.8, 0.8, 0.8)
    else
        local item_cfg = Configuration.item_config[data.itemId]
        elemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
        elemsBinder.icon:SetNativeSize()
        elemsBinder.icon.transform.localScale = cache_vec3:Set(1, 1, 1)
    end

    elemsBinder.getedFlag:SetActive(self.isRewarded)
end


function M:OnClickItem(go, item_info)
    local data = item_info.data
    local category = data.category
    if category == EnumDefine.Category.Item then
        UIHelper.ShowView(UIViewDef.ItemTips, data, go.transform.position)
    else
        UIHelper.ShowView(UIViewDef.TitleTipsPanel, data.itemId, go.transform.position)
    end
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
