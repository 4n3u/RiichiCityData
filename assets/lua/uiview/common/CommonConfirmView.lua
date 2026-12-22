--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 16:25:47
    Comment: 通用的二次確認框
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView.Common.UIToggleComp"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.toggle_cmp    = nil
    self.toggle_params = {
        name        = i18NStr.account_security_reminder_checkbox,
        default_val = false,
        call_back   = nil
    }

    
end

--title :标题
function M:OnShow(content, ok_cb, cancle_cb, close_cb, ok_txt, cancle_txt, hide_close_btn,hide_cancel,title,toggle_params,hide_ok_btn,hide_mask_click)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.content.text = content
    self.ok_cb = ok_cb
    self.cancle_cb = cancle_cb
    self.close_cb = close_cb
    self.hide_mask_click = hide_mask_click
    if hide_close_btn then
        uiElemsBinder.closeBtn:SetActive(false)
    end
    if hide_cancel then
        uiElemsBinder.cancleBtn:SetActive(false)
    end
    if ok_txt ~= nil then
        uiElemsBinder.confirm_txt.text = ok_txt
    end
    if cancle_txt ~= nil then
        uiElemsBinder.cancle_txt.text = cancle_txt
    end
    if title then
        uiElemsBinder.title.text = title
    end

    if hide_ok_btn then
        uiElemsBinder.confirmBtn:SetActive(false)        
    end

    --toggle
    if toggle_params then
        if toggle_params.name then
           self.toggle_params.name = toggle_params.name
           uiElemsBinder.toggleTxt.text = toggle_params.name
        end
        if toggle_params.default_val ~= nil then
            self.toggle_params.default_val = toggle_params.default_val
        end
        if toggle_params.call_back ~= nil then
            self.toggle_params.call_back = toggle_params.call_back
        end
        uiElemsBinder.toggleNode:SetActive(true)
    else
        uiElemsBinder.toggleNode:SetActive(false)
    end

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancleBtn, self.OnClickCancleBtn)

    self.toggle_cmp = UIToggleComp.new(uiElemsBinder.toggle, self.toggle_params.default_val, nil, function(is_select,idx)
        self:OnClickToggle(is_select,idx)
    end,self)
end

--取消订阅时间
function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickConfirmBtn()
    local ok_cb = self.ok_cb
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if ok_cb ~= nil then
        ok_cb()
    end
end

function M:OnClickCancleBtn()
    local cancle_cb = self.cancle_cb
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if cancle_cb ~= nil then
        cancle_cb()
    end
end

function M:OnClickClose()
    if self.hide_mask_click then
        return
    end
    local close_cb = self.close_cb
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    if close_cb ~= nil then
        close_cb()
    end
end

function M:OnClickToggle(is_select)
    if self.toggle_params.call_back then
        self.toggle_params.call_back(is_select)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.confirm_txt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.cancle_txt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE
end

return M

