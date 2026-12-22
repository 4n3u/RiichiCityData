--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/5/30 11:50:13
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"

local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    local uiElemsBinder = self.uiElemsBinder

end

function M:OnShow(activity_id)


end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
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

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.tit2.text = i18NStr.SUMMER_RE_ALL
    uiElemsBinder.tit1.text = i18NStr.SUMMER_RE_PER
    uiElemsBinder.tit3.text = i18NStr.SUMMER_ALL_PRO
    uiElemsBinder.personalScore.text = i18NStr.SUMMER_SUPPORT_MINE
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
