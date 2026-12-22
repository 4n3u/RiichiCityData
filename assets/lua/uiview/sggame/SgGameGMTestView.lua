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

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SgGameGMTestViewBinder
---@field roleIdText UnityEngine.UI.InputField
---@field skinIdText UnityEngine.UI.InputField
---@field modelText UnityEngine.UI.InputField
---@field preValueText UnityEngine.UI.InputField
---@field nowValueText UnityEngine.UI.InputField
---@field changeValueText UnityEngine.UI.InputField
---@field preOathValueText UnityEngine.UI.InputField
---@field nowOathValueText UnityEngine.UI.InputField
---@field changeOathValueText UnityEngine.UI.InputField
---@field preExpValueText UnityEngine.UI.InputField
---@field nowExpValueText UnityEngine.UI.InputField
---@field changeExpValueText UnityEngine.UI.InputField
---@field maxExpValueText UnityEngine.UI.InputField
---@field nowGiftScoreText UnityEngine.UI.InputField
---@field preGiftScoreText UnityEngine.UI.InputField
---@field changeGiftScoreText UnityEngine.UI.InputField
---@field curGiftScoreMaxText UnityEngine.UI.InputField
---@field preCultivateStatusText UnityEngine.UI.InputField
---@field nowCultivateStatusText UnityEngine.UI.InputField
---@field giftNumText UnityEngine.UI.InputField
---@field animator UnityEngine.Animator
---@field sureBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type SgGameGMTestViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    --self.timerTable = TimerTable.new()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.moveSpeedSureBtn, self.OnClickMoveSpeedSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.downSpeedSureBtn, self.OnClickDownSpeedSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.upSpeedSureBtn, self.OnClickUpSpeedSureBtnSureBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.exraTimeSureBtn, self.OnClickExraTimeSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exraSorceSureBtn, self.OnClickExraSorceSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exraFeverSureBtn, self.OnClickExraFeverSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.exraWeightSureBtn, self.OnClickExraWeightSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.maxTimeSureBtn, self.OnClickMaxTimeSureBtn)

    UITools.AddSelfClickHandle(self, uiElemsBinder.clearSureBtn, self.OnClickClearSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickExraTimeSureBtn()
    local value = self.uiElemsBinder.exraTimeText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GachaTimeReward = value
    end
end

function M:OnClickExraSorceSureBtn()
    local value = self.uiElemsBinder.exraSorceText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GachaScoreBuffAddRate = value
    end
end

function M:OnClickExraFeverSureBtn()
    local value = self.uiElemsBinder.exraFeverText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GachaFeverReward = value
    end
end

function M:OnClickExraWeightSureBtn()
    local value = self.uiElemsBinder.exraWeightText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GrappleGachaExraWeight = value
    end
end

function M:OnClickMaxTimeSureBtn()
    local value = self.uiElemsBinder.maxTimeText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.maxGameTime = value
    end
end



function M:OnClickMoveSpeedSureBtn()
    local value = self.uiElemsBinder.moveSpeedText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GrappleMoveSpeed = value
    end
end


function M:OnClickDownSpeedSureBtn()
    local value = self.uiElemsBinder.downSpeedText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GrappleDownSpeed = value
    end
end


function M:OnClickUpSpeedSureBtnSureBtn()
    local value = self.uiElemsBinder.upSpeedText.text
    if value == "" then
        return
    end
    value = tonumber(value)
    local SgGameMainView = UIHelper.FindView(UIViewDef.SgGameMain)
    if SgGameMainView then
        SgGameMainView.GrappleUpSpeed = value
    end
end


function M:OnClickClearSureBtn()


end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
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
