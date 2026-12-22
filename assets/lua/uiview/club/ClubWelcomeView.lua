--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/8/24 16:25:47
    Comment     : 
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(clubName,clubBadgeId)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.clubName.text = clubName
    uiElemsBinder.clubIcon.sprite = self.uiResLoaderCmptCache:LoadClubIcon(clubBadgeId)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder,self.uiResLoaderCmptCache)
end

return M

