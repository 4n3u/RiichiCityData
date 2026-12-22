--[[
    %@des
]]

local SpecialPackBase = require "UIView/GiftPack/SpecialPackBase"

---@type SpecialPackMengMuXiuJingHuaBinder
local M = class(SpecialPackBase)

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class SpecialPackMengMuXiuJingHuaBinder
---@field logoImg UnityEngine.UI.Image
---@field rolename_nameImg UnityEngine.UI.Image
---@field text_describeTxt UnityEngine.UI.Text
---@field time UnityEngine.UI.Text
---@field ownTag UnityEngine.UI.Image
---@field roleName UnityEngine.UI.Text
---@field buyBtn UnityEngine.GameObject
---@field buyCost UnityEngine.UI.Text
---@field buyCutCost UnityEngine.UI.Text
---@field buyNor UnityEngine.GameObject
---@field buyAld UnityEngine.GameObject
---@field buyAldTxt UnityEngine.UI.Text
function M:OnBindVariable()
    ---@type SpecialPackMengMuXiuJingHuaBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:ctor()

end

function M:OnInit(viewGo)
    self.super.OnInit(self)

    self.sample_skin = tonumber("1002903")  --1003002
    self.sample_role  = tonumber("10029") -- 10030
    self.prefs_key  = "specialpack_mengmu_xiujinghua" -- PrefsKey.special_fengjian_alice;
    self.specialPackType  = tonumber("78") -- EnumDefine.SpecialPackType.FengJian
end


--订阅事件
function M:OnInitEvent()
    self.super.OnInitEvent(self)
end

--取消订阅时间
function M:OnUnInitEvent()
    self.super.OnUnInitEvent(self)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
