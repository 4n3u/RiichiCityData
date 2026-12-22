local UIViewBase = require "Modules/UIView/UIViewBase"

---@class ActivityCyberpunkMainBtnsView:UIViewBase
local M = class(UIViewBase)

function M:OnInit()
    self.closeFunc = nil
end

function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
    UITools.AddSelfClickHandle(self, uiElemsBinder.helpBtn, self.OnClickHelp)
    UITools.AddSelfClickHandle(self, uiElemsBinder.watchBtn, self.OnClickWatch)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnCloseSelf)
end

function M:OnUnInitEvent()
    --Event.RemoveSelfListener(self)
end

--region 注册事件

function M:OnClickTip()
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkRule)
end

function M:OnClickHelp()
    UIHelper.ShowView(UIViewDef.ActivityCyberpunkGuide)
end

function M:OnClickWatch()
    CommonHelper.GameFlowLog("activity_pixel_plot_click")
    CommonHelper.PlayStoryByFileName("story_800901",function()
        self:PlayMusic()
    end,true)
end

function M:OnCloseSelf()
    if self.closeFunc then
        self.closeFunc()
    end
end

--endregion

--region 网络事件

--endregion

function M:SetCloseFunc(closeFunc)
    self.closeFunc = closeFunc
end

function M:PlayMusic()
    local bg_name = EnumDefine.SoundName.CyberpunkBgm
    if not SoundManager.IsPlayActBgMusic(bg_name) then
        SoundManager.PlayActBgMusic(bg_name)
    end
end

return M