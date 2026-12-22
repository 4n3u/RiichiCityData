local UIViewBase = require "Modules/UIView/UIViewBase"
local HallViewRT = class(UIViewBase)


function HallViewRT:OnInit(go)
    local tmpUIElemsBinder = self.uiElemsBinder

    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.setBtnGo, self.OnClickSettingBtn)
    UIHelper.InitAnimBtn(self, tmpUIElemsBinder.emailGo, self.OnClickMailBtn)
    UITools.AddSelfClickHandle(self, tmpUIElemsBinder.customGo, self.OnClickCustom)
   
end

function HallViewRT:OnInitChildView()
end

function HallViewRT:OnInitEvent()
end

function HallViewRT:OnShow()
end

function HallViewRT:OnClose()
  
end

function HallViewRT:OnUnInitEvent()
end

function HallViewRT:OnDestroy()
end


-- 邮件
function HallViewRT:OnClickMailBtn()
    UIHelper.ShowView(UIViewDef.MailList)
end

function HallViewRT:OnClickSettingBtn()
    UIHelper.ShowView(UIViewDef.Setting, SceneType.Hall)
end

function HallViewRT:OnClickCustom()
    --csharp.Application.OpenURL("https://qm.qq.com/cgi-bin/qm/qr?k=2h_Mt9zVCgEu5WNIQxaXR2VAvOfqFBPs&jump_from=webapi")
    UIHelper.ShowView(UIViewDef.Customer)
end

return HallViewRT