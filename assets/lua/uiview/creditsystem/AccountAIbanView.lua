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

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class AccountAIbanViewBinder
---@field closeBtn UnityEngine.GameObject
---@field startBtn UnityEngine.GameObject
---@field copyBtn UnityEngine.GameObject
---@field mail_url_txt UnityEngine.UI.Text
---@field contentTxt Hypertext.RegexHypertext
---@field contentTxt2 UnityEngine.UI.Text
---@field animator UnityEngine.Animator
---@field mask UnityEngine.GameObject
function M:OnBindVariable()
    ---@type AccountAIbanViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.playerModel:getUserGameBan(1001)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.startBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.copyBtn, self.OnClickCopyBtn)

    Event.AddSelfListener(self, NetEvt.getUserGameBan, self.OnGetUserGameBan)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:OnClickCopyBtn(go, idx)
    csharp.NativeBridge.CopyTextToClipboard(i18NStr.ACCOUNT_DELETE_OFFICE_EMAIL)
    CommonHelper.ShowTips(i18NStr.NOTICE_COPY_EMAIL_TIPS)
end

function M:OnGetUserGameBan(endTime)
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.uiElemsBinder.mailRoot:SetActive(true)
    self.timerTable:Append(function()
        local remainTime = CommonHelper.GetRemainTime(endTime or 0)
        local d,h,m,s = DateUtil.GetTimeStep(remainTime)
        if d and d > 0 then
            h = h + d * 24
        end
        local timeStr = self:GetRemainTimeStr(h,m,s)
        self.uiElemsBinder.contentTxt.text = string.format(i18NStr.ACCOUNT_RANKED_MATCH_SUSPENSION_TEXT,timeStr)
        if remainTime <= 0 then
            if self.timerTable then
                self.timerTable:Clear()
                self.timerTable = nil
                self:Close()
            end
        end
    end,1,-1,nil,nil,true)
end


function M:GetRemainTimeStr(h,m,s)
    local limitTimeStr = string.format("%s:%s:%s",self:AddZeroNum(h),self:AddZeroNum(m),self:AddZeroNum(s))
    return limitTimeStr
end

function M:AddZeroNum(num)
    num = tonumber(num)
    num = math.floor(num)
    local resultStr
    if num and num >= 0 and num < 10 then
        resultStr = "0"..num
    else
        resultStr = tostring(num)
    end
    return resultStr
end


--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
