local Json = require "cjson"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);

function M:ctor( ... )
	
end

function M:OnInit(viewGo)
   self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader);
   self.activity_data = nil;
   self.activityModel = nil;
   self.activtyDetail = nil;
end

function M:OnShow(activity_data)
 	self.activity_data = activity_data;
 	if self.activityModel == nil then
 		self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity);
 	end
end

function M:FillViewInfo( data )

end

function M:OnGo(  )
	UIHelper.ShowView(UIViewDef.NewerTenDaysTask,nil);
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.go, self.OnGo)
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
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M;