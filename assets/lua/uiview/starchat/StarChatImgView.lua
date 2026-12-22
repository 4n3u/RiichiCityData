--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/10/30 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local M               = class(UIViewBase)

function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.sprites  = {}
    self.play_idx = 1
    self.names = {}
    self.maskSize = {x = uiElemsBinder.maskRtf.rect.width,y =  uiElemsBinder.maskRtf.rect.height}
end

function M:OnShow(names,head)
    local uiElemsBinder = self.uiElemsBinder
    self.names = names
    local name = names[self.play_idx]
    if head then
        uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadStarLinkHead(name)
        uiElemsBinder.poster:SetNativeSize()
    else
        local targetSprite = self.uiResLoaderCmptCache:LoadStarLinkPoster(name)
        local get_w = targetSprite.rect.width
        local get_h = targetSprite.rect.height

        local set_h = get_h
        local set_w = get_w
        if get_w > self.maskSize.x then
            set_h = (get_h * self.maskSize.x) / get_w
            set_w = self.maskSize.x
        end

        if get_h > self.maskSize.y then
            set_w = (self.maskSize.y * get_w) / get_h
            set_h = self.maskSize.y
        end
        uiElemsBinder.poster.sprite = targetSprite
        uiElemsBinder.posterRtf.sizeDelta = Vector2.New(set_w,set_h)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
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
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
