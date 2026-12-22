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
---@class GMTestViewBinder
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
---@field sureBtn UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
function M:OnBindVariable()
    ---@type GMTestViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.roleIdText.text = self:GetKey("roleId")
    uiElemsBinder.skinIdText.text = self:GetKey("skinId")
    uiElemsBinder.modelText.text =  self:GetKey("model")
    uiElemsBinder.preValueText.text = self:GetKey("preValue")
    uiElemsBinder.nowValueText.text = self:GetKey("nowValue")
    uiElemsBinder.changeValueText.text = self:GetKey("changeValue")
    uiElemsBinder.preOathValueText.text = self:GetKey("preOathValue")
    uiElemsBinder.nowOathValueText.text = self:GetKey("nowOathValue")
    uiElemsBinder.changeOathValueText.text = self:GetKey("changeOathValue")
    uiElemsBinder.preExpValueText.text = self:GetKey("preExpValue")
    uiElemsBinder.nowExpValueText.text =  self:GetKey("nowExpValue")
    uiElemsBinder.maxExpValueText.text = self:GetKey("maxExpValue")
    uiElemsBinder.changeExpValueText.text = self:GetKey("changeExpValue")
    uiElemsBinder.preCultivateStatusText.text = self:GetKey("preCultivateStatus")
    uiElemsBinder.nowCultivateStatusText.text = self:GetKey("nowCultivateStatus")
    uiElemsBinder.nowGiftScoreText.text = self:GetKey("nowGiftScore")
    uiElemsBinder.preGiftScoreText.text = self:GetKey("preGiftScore")
    uiElemsBinder.changeGiftScoreText.text = self:GetKey("changeGiftScore")
    uiElemsBinder.curGiftScoreMaxText.text = self:GetKey("curGiftScoreMax")
    uiElemsBinder.giftNumText.text = self:GetKey("giftNum")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.sureBtn, self.ClickSureBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:ClickSureBtn()
    local uiElemsBinder = self.uiElemsBinder
    self.roleId = tonumber(uiElemsBinder.roleIdText.text)
    self.skinId = tonumber(uiElemsBinder.skinIdText.text)
    self.model = tonumber(uiElemsBinder.modelText.text)
    self.preValue = tonumber(uiElemsBinder.preValueText.text)
    self.nowValue = tonumber(uiElemsBinder.nowValueText.text)
    self.changeValue = tonumber(uiElemsBinder.changeValueText.text)
    self.preOathValue = tonumber(uiElemsBinder.preOathValueText.text)
    self.nowOathValue = tonumber(uiElemsBinder.nowOathValueText.text)
    self.changeOathValue = tonumber(uiElemsBinder.changeOathValueText.text)
    self.preExpValue = tonumber(uiElemsBinder.preExpValueText.text)
    self.nowExpValue = tonumber(uiElemsBinder.nowExpValueText.text)
    self.maxExpValue = tonumber(uiElemsBinder.maxExpValueText.text)
    self.changeExpValue = tonumber(uiElemsBinder.changeExpValueText.text)
    self.preCultivateStatus = tonumber(uiElemsBinder.preCultivateStatusText.text)
    self.nowCultivateStatus = tonumber(uiElemsBinder.nowCultivateStatusText.text)
    self.nowGiftScore = tonumber(uiElemsBinder.nowGiftScoreText.text)
    self.preGiftScore = tonumber(uiElemsBinder.preGiftScoreText.text)
    self.changeGiftScore = tonumber(uiElemsBinder.changeGiftScoreText.text)
    self.curGiftScoreMax = tonumber(uiElemsBinder.curGiftScoreMaxText.text)
    self.giftNum = tonumber(uiElemsBinder.giftNumText.text)

    self:SetKey("roleId",self.roleId)
    self:SetKey("skinId",self.skinId)
    self:SetKey("model",self.model)
    self:SetKey("preValue",self.preValue)
    self:SetKey("nowValue",self.nowValue)
    self:SetKey("changeValue",self.changeValue)
    self:SetKey("preOathValue",self.preOathValue)
    self:SetKey("nowOathValue",self.nowOathValue)
    self:SetKey("changeOathValue",self.changeOathValue)
    self:SetKey("preExpValue",self.preExpValue)
    self:SetKey("nowExpValue",self.nowExpValue)
    self:SetKey("maxExpValue",self.maxExpValue)
    self:SetKey("changeExpValue",self.changeExpValue)
    self:SetKey("preCultivateStatus",self.preCultivateStatus)
    self:SetKey("nowCultivateStatus",self.nowCultivateStatus)
    self:SetKey("nowGiftScore",self.nowGiftScore)
    self:SetKey("preGiftScore",self.preGiftScore)
    self:SetKey("changeGiftScore",self.changeGiftScore)
    self:SetKey("curGiftScoreMax",self.curGiftScoreMax)
    self:SetKey("giftNum",self.giftNum)

    ---@type FavorabilityData
    local param = {}
    param.roleId = self.roleId
    param.skinId = self.skinId
    param.model = self.model
    param.preValue = self.preValue
    param.nowValue = self.nowValue
    param.changeValue = self.changeValue
    param.preOathValue = self.preOathValue
    param.nowOathValue = self.nowOathValue
    param.changeOathValue = self.changeOathValue
    param.preExpValue = self.preExpValue
    param.nowExpValue = self.nowExpValue
    param.maxExpValue = self.maxExpValue
    param.changeExpValue = self.changeExpValue
    param.preCultivateStatus = self.preCultivateStatus
    param.nowCultivateStatus = self.nowCultivateStatus
    param.nowGiftScore = self.nowGiftScore
    param.preGiftScore = self.preGiftScore
    param.changeGiftScore = self.changeGiftScore
    param.curGiftScoreMax = self.curGiftScoreMax
    param.giftNum = self.giftNum

    UIHelper.ShowView(UIViewDef.FavorabilitySettlement,param)
end

function M:SetKey(key,value)
    csharp.CryptoPrefs.SetInt("gmTest"..key, value)
end

function M:GetKey(key)
    return csharp.CryptoPrefs.GetInt("gmTest"..key, 0)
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
