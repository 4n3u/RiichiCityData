--[[
    %@des
]]
local TimerTable = require "Common/TimerTable"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class DecoratDesignChangeNameViewBinder
---@field mask UnityEngine.GameObject
---@field closeBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field inputField UnityEngine.UI.InputField
---@field title_txt UnityEngine.UI.Text
---@field desText UnityEngine.UI.Text
---@field ok_txt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type DecoratDesignChangeNameViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    ---@type DecoratDesignModel
    self.decoratDesignModel = GameModules.ModelMgr:GetModel(EModelType.DecoratDesignModel)
    ---@type DecoratDesignData
    self.curDecoratDesignData = nil
end

function M:OnShow(designData)
    self.timerTable = TimerTable.new()
    self.uiElemsBinder.inputField.placeholder.text = i18NStr.DECORATION_PLAN_NAME_ENTER_TIPS_1
    self.timerTable:Append(function()
        if self.uiElemsBinder.inputField.isFocused then
            self.uiElemsBinder.inputField.placeholder.text = ""
        else
            self.uiElemsBinder.inputField.placeholder.text = i18NStr.DECORATION_PLAN_NAME_ENTER_TIPS_1
        end
    end,0.3,-1)
    self.curDecoratDesignData = designData
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local nickname_str = self.uiElemsBinder.inputField.text
    --去掉名字前後空格
    if nickname_str ~= nil then
        nickname_str = FormatUtil.Trim(nickname_str)
    end
    if nickname_str == nil or nickname_str == "" then
        CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_NAME_CHANGE_ERROR)
        return
    end
    if self:GetStrByte(nickname_str) > 30 then
        CommonHelper.ShowTips(i18NStr.DECORATION_PLAN_NAME_ENTER_TIPS_1)
        return
    end
    self.decoratDesignModel:editEquipSuit(self.curDecoratDesignData.id, self.uiElemsBinder.inputField.text,self.curDecoratDesignData.items,true)
    self:Close()
end

--计算实际上Byte是错误的
function M:GetStrByte(str1)

    local count = 0
    local i = 1
    while true do
        local c = string.sub(str1,i,i)
        local b = string.byte(c)
        if b > 128 then
            i = i + 3
            count = count + 2
        else
            i = i + 1
            count = count + 1
        end
        if i > #str1 then
            break
        end
    end
    return count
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

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
