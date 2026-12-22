--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2022/7/26 17:27:18
    Comment: 通用的规则描述框(多用于活动说明)
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)

end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.content_list[1].text = i18NStr.shop_tab_vault_rule_text
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)

end

--取消订阅时间
function M:OnUnInitEvent()
    
end

function M:OnClose()

end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end



--界面销毁
function M:OnDestroy()
   
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.titleTxt.text = i18NStr.shop_tab_vault_rule_title
end

return M
