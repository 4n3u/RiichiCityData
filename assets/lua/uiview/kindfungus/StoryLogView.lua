--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/10/16 14:24:23
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.story_log_view = UIListView.new(uiElemsBinder.logList, self.OnInitStoryItem, self.OnUpdateStoryItem, self)
    self.story_config = nil
end

function M:OnShow(story_config)
    self.story_config = story_config
    self.story_log_view:UpdateListData(self.story_config)
    self.story_log_view:ScrollTo(#self.story_config)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

end

function M:OnDestroy()

end

function M:OnInitStoryItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateStoryItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local actor = data.actor_cfg
    local target_go = nil
    elemsBinder.grilNode:SetActive(false)
    elemsBinder.boyNode:SetActive(false)
    if actor.sex == 1 then
        target_go = elemsBinder.grilNode
    else
        target_go = elemsBinder.boyNode
    end
    local aimBinder = CommonHelper.GetUIElemBinder(target_go)
    aimBinder.go:SetActive(true)
    aimBinder.roleName.text = actor.name
    aimBinder.headIcon.sprite = actor.head
    if data.story_cfg then
        local cfg = data.story_cfg
        local contentStr = i18NStr[cfg.say]
        if cfg.nameInject then
            local nick_name = self.playerModel:GetNickName()
            contentStr = string.format(contentStr,nick_name)
        end
        aimBinder.contentSmall.text = contentStr
        aimBinder.contentBig.text = contentStr
        local preferredHeight = aimBinder.contentSmall.preferredHeight
        if preferredHeight >= 90 then
            if preferredHeight >= 410 then
                aimBinder.contentBig.resizeTextMinSize = 19
            elseif preferredHeight >= 235 then
                aimBinder.contentBig.resizeTextMinSize = 23
            else
                aimBinder.contentBig.resizeTextMinSize = 28
            end
            aimBinder.contentBgSmall:SetActive(false)
            aimBinder.contentBgBig:SetActive(true)
        else
            aimBinder.contentBgSmall:SetActive(true)
            aimBinder.contentBgBig:SetActive(false)
        end
    else
        aimBinder.contentSmall.text = ""
        aimBinder.contentBig.text = ""
    end
end

function M:OnClickClose()
    self:Close()
end


function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.story_window_log_title
end

return M