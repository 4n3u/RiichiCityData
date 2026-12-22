--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:29:12
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    self.startDragPos = nil
    self.can_close = false
end

function M:OnShow()

   
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfOnDrag(self, uiElemsBinder.envelope, self.OnDrag,self.OnBeginDrag,self.OnEndDrag)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnDrag( eventData )
	local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
	if self.startDragPos ~= nil then
		if localPos.y - self.startDragPos.y > 20 then--打开信封
			self.startDragPos = nil;
            local uiElemsBinder = self.uiElemsBinder
            uiElemsBinder.secondStepShow:SetActive(false)
            uiElemsBinder.recordTextShow:SetActive(true)
            self.can_close  = true
		end
	end
end
function M:OnBeginDrag(eventData )
	local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
	self.startDragPos = localPos;
end
function M:OnEndDrag( eventData )
	local b, localPos = FunctionUtil.ScreenPointToLocalPointInRectangle(self.uiElemsBinder.envelope.transform, eventData.position)
	self.startDragPos = nil;
end


function M:OnClickClose()
    if not self.can_close then
        return
    end
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    UIHelper.ShowView(UIViewDef.ActivityWhiteLoverGuide)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.closeText.text = i18NStr.activity_Marionette_tip_003
    uiElemsBinder.roleRecordText.text = i18NStr.ACT_FA_Information 
end

return M