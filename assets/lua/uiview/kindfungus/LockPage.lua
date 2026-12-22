--锁屏信息
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)

function M:Init()
    self.super.Init(self)
    local elemsBinder = self.elemsBinder
    elemsBinder.phoneTime.text = DateUtil.FormatServerTimeHM(os.time())
end



return M