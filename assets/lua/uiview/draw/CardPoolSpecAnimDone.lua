local CardPoolBase = require "UIView/Draw/CardPoolBase"
local TimerTable = require "Common/TimerTable"
local M = class(CardPoolBase)


function M:AimationDone()
    local rootBinder = self.parent.uiElemsBinder
    if rootBinder and rootBinder.drawAnimRoot then
        rootBinder.drawAnimRoot:Play("")
        rootBinder.drawAnimRoot:Play("DrawPanel_vfx_Anima")
    end
    if rootBinder and rootBinder.skinJumpAnimator then
        rootBinder.skinJumpAnimator:Play("")
        rootBinder.skinJumpAnimator:Play("SkinJumpBtn_Normal")
    end
end

return M