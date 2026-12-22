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
---@class WendaoResultViewBinder
---@field maskBtn UnityEngine.GameObject
---@field clickArea UnityEngine.GameObject
---@field descText UnityEngine.UI.Text
---@field offsetText UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type WendaoResultViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------


function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)

end

function M:OnShow(data)
    self.isOpening = false
    self.isOpen = false
    self.uiElemsBinder.animator:Play("WendaoResultPanel_Default",0,0)
    self.timerTable = TimerTable.new()
    self.curState = 1
    self.draw_data = data
    local uiElemsBinder = self.uiElemsBinder
    self.can_close = false

    if LocalizationUtil.GetLanguage() == LanguageType.ChineseSimplified or LocalizationUtil.GetLanguage() == LanguageType.ChineseTraditional then
        uiElemsBinder.offsetText.text = string.format(i18NStr.DISCOUNT_TEMP,  math.floor(self.draw_data.discount/10))
    else
        uiElemsBinder.offsetText.text = string.format(i18NStr.DISCOUNT_TEMP,  tostring(100 - self.draw_data.discount).."%" )
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    --UITools.AddSelfClickHandle(self,uiElemsBinder.maskBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.maskBtn,self.OnClickMask)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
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

function M:OnClickMask()
    if self.isOpening then
        return
    end
    if not self.isOpen then
        self.isOpening = true
        self.uiElemsBinder.animator:Play("WendaoResultPanel_Open",0,0)
        self.timerTable:Append(function()
            self.isOpen = true
            self.isOpening = false
        end,2,1)
    else
        self:OnClickClose()
    end
end

function M:OnClickClose()
    Event.Brocast(InternalEvt.activity_refresh_reward)
    self:Close()

    --[[ self.curState = self.curState + 1
     if self.curState == 2 then
         self.uiElemsBinder.animator:Play("ActivityWorkPlace_Result",0,0)
         self.timerTable:Append(function()
             self.can_close = true
         end,1,1)
     end
     if self.can_close then
         Event.Brocast(InternalEvt.activity_refresh_reward)
         self:Close()
     end]]
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
