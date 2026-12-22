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
---@class CommonConfirmWithTodayNotTipsBinder
---@field closeBtn UnityEngine.GameObject
---@field confirmBtn UnityEngine.GameObject
---@field cancleBtn UnityEngine.GameObject
---@field confirm_txt UnityEngine.UI.Text
---@field cancle_txt UnityEngine.UI.Text
---@field content_txt UnityEngine.UI.Text
---@field titleTxt UnityEngine.UI.Text
---@field mask UnityEngine.GameObject
---@field animator UnityEngine.Animator
---@field toggle UnityEngine.UI.Toggle
---@field toggle_txt UnityEngine.GameObject
function M:OnBindVariable()
    ---@type CommonConfirmWithTodayNotTipsBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

---@param title string 弹窗标题
---@param contentTxt string 提示文本
---@param toggleTxt string toggle文本
---@param toggleKey string 本地储存的key
---@param ok_cb function 确定按钮回调
---@param cancle_cb function 取消按钮回调
---@param close_cb function 关闭按钮回调
---@param okBtn_txt string 确定按钮文本
---@param cancleBtn_txt string 取消按钮文本
function M:OnShow(title,contentTxt,toggleTxt,toggleKey,ok_cb,cancle_cb,close_cb,okBtn_txt,cancleBtn_txt)
    --self.timerTable = TimerTable.new()
    local uiElements=self.uiElemsBinder
    if title ~=nil then
        uiElements.titleTxt.text=title
    end
    if okBtn_txt~=nil then
        uiElements.okBtn_txt.text=okBtn_txt
    end
    if cancleBtn_txt ~= nil then
        uiElements.cancle_txt.text=cancleBtn_txt
    end
    if toggleTxt ~= nil then
        uiElements.toggle_txt.text=toggleTxt 
    end
    uiElements.content_txt.text=contentTxt  
    self.ok_cb = ok_cb
    self.cancle_cb = cancle_cb
    self.close_cb = close_cb
    self.toggleKey=toggleKey
    if self.toggleKey == nil then
        uiElements.toggle.gameObject:SetActive(false)
    else
        uiElements.toggle.gameObject:SetActive(true)
    end


end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnCancleBtn)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    local uiElemsBinder=self.uiElemsBinder
    local toggleKey=self.toggleKey
    if uiElemsBinder.toggle.isOn  and  toggleKey ~= nil then
        CommonHelper.SetLocalNewTagState(toggleKey,1)
    end
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

function M:OnClickConfirmBtn()


    local ok_cb = self.ok_cb

    if ok_cb ~= nil then
        ok_cb()
    end
    self:Close()
end

function M:OnCancleBtn()


    local c_cb = self.cancle_cb

    if c_cb ~= nil then
        c_cb()
    end
    self:Close()
end

function M:OnClickClose()

    local close_cb = self.close_cb
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if close_cb ~= nil then
        close_cb()
    end
end


return M
