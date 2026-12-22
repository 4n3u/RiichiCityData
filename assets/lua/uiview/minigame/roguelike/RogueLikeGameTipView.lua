--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.data = nil
end

function M:OnShow(pos,data)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.center.transform.position = pos
    self.data = data
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.eventMaskRv.onPointEvent = function()
        self:Close()
    end
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end

function M:RefreshDisplay()
    local uiElemsBinder = self.uiElemsBinder
    local data = self.data
    if data == nil then
        return
    end

    if data.type == 1 then
        --武器
        local arm_name,arm_desc,arm_atk = RogueLikeHelper.GetArmNameAndDesc(data.id)
        uiElemsBinder.name.text = arm_name
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(data.id)
        uiElemsBinder.desc.text = arm_desc.."\n"..arm_atk
    elseif data.type == 2 then
        --屬性
        local sm = RogueLikeHelper.GetAttrSm(data.id)
        uiElemsBinder.name.text = i18NStr[sm.name]
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(data.id)
        uiElemsBinder.desc.text = i18NStr[sm.desc]
    else
        --道具
        local item_name = i18NStr["activity_3anniv_game_iten_00"..data.id]
        local item_desc = i18NStr["activity_3anniv_game_item_explain_00"..data.id]
        uiElemsBinder.name.text = item_name
        uiElemsBinder.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeGoodsIcon(data.id)
        uiElemsBinder.desc.text = item_desc
    end
end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
  
end

return M
