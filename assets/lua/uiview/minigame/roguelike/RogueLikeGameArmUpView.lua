--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2024/12/11 10:48:42
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.itemEles = {}
    for k, go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.itemEles,ele)
    end
end

function M:OnShow()
    local uiElemsBinder = self.uiElemsBinder
    local cfgs = RogueLikeHelper.GetArmUpCfg()
    local idx = 0
    for id,list in pairs(cfgs or {}) do
        idx = idx + 1
        local ele = self.itemEles[idx]
        ele.attrIcon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(id)
        for x = 1,3 do
            local id = list[x]
            if id then
                ele.arms[x].sprite = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(id)
            else
                ele.frames[x]:SetActive(false)
            end
        end
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.act_3anniv_game_tip_023
end

return M
