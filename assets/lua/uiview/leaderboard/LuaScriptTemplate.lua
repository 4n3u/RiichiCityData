local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase);
function M:ctor( ... )
	
end

function M:OnInit(viewGo)
   
end

function M:OnShow()
 
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    --UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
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

return M;