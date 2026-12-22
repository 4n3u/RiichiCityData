--[[
    %@des
]]
local VamAvatar   = require "UIView/Avatar/VamAvatar"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

function M:ctor()
end

--------------------------------------------------------------------
-- 以下是自动生成的代码，请不要手动更改----------------------------------
---@class VamFrameSetViewBinder
---@field mask UnityEngine.GameObject
---@field title_txt UnityEngine.UI.Text
---@field closeBtn UnityEngine.GameObject
---@field okBtn UnityEngine.GameObject
---@field ok_txt UnityEngine.UI.Text
---@field animator UnityEngine.Animator
function M:OnBindVariable()
    ---@type VamFrameSetViewBinder
    self.uiElemsBinder = self.uiElemsBinder
end
--- END ------------------------------------------------------------
--------------------------------------------------------------------

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    self.curSelectIndex = CommonHelper.GetVamAvatarState()
    for k,go in pairs(self.uiElemsBinder.itemGoList) do
        local ins = VamAvatar.new(go,30428)
        local p = (k-1)*0.5
        ins:RefreshDisplay(p)
        ins:Destroy()
        --table.insert(self.avatar_ins,ins)
    end

    self:RefershSelectView()
end

function M:RefershSelectView()
    for k,go in pairs(self.uiElemsBinder.itemSelectList) do
        go:SetActive(k==self.curSelectIndex)
    end
end

--订阅事件
function M:OnInitEvent()
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOkBtn)
    for k,go in pairs(self.uiElemsBinder.itemClickList) do
        UITools.AddSelfClickHandle(self, go, self.OnClickItem,k)
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickItem(go,index)
    self.curSelectIndex = index
    self:RefershSelectView()
end

function M:OnClickOkBtn()
    csharp.CryptoPrefs.SetInt("vamavatar_frame_outvalue",self.curSelectIndex)
    Event.Brocast(InternalEvt.VamAvatar_Refersh)
    self:Close()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
end

return M
