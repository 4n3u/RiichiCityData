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
    self.armEles = {}
    self.attrEles = {}

    for k,go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.armEles,ele)
    end

    for k,go in pairs(uiElemsBinder.attrs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.attrEles,ele)
    end
    self.is_story_level = false
    self.game_end_data = {}
end

function M:OnShow(is_story_level,end_data,is_pass)

    local uiElemsBinder = self.uiElemsBinder
    self.is_story_level = is_story_level
    self.game_end_data = end_data

    ---------------------------------------------

    local attrs = end_data.attr
    for idx,ele in pairs(self.attrEles or {}) do
        local attr = attrs[idx]
        if attr then
            ele.icon.gameObject:SetActive(true)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeAttrIcon(attr.id)
            ele.level.text = attr.level
        else
            ele.icon.gameObject:SetActive(false)
            ele.level.text = ""
        end
    end


    local arms = end_data.arms
    for idx,ele in pairs(self.armEles or {}) do
        local arm = arms[idx]
        if arm then
            ele.icon.gameObject:SetActive(true)
            ele.icon.sprite = self.uiResLoaderCmptCache:LoadRogueLikeArmIcon(arm.id)
            ele.level.text = arm.level
        else
            ele.icon.gameObject:SetActive(false)
            ele.level.text = ""
        end
    end

    if is_pass then
        uiElemsBinder.state.text = i18NStr.act_3anniv_game_tip_047 or ""
        uiElemsBinder.state.color = Color.New(253 / 255,229 / 255,185 / 255,1)
    else
        uiElemsBinder.state.text = i18NStr.act_3anniv_game_tip_048 or ""
        uiElemsBinder.state.color = Color.New(133 / 255,129 / 255,146 / 255,1)
    end

    ----------------------------------------------

    uiElemsBinder.score.text = math.floor(end_data.score)
    if self.is_story_level then
        uiElemsBinder.title.text = i18NStr.activity_3anniv_game_tip_028
        uiElemsBinder.scoreBg:SetActive(false)
        uiElemsBinder.reStartBtn:SetActive(false)
    else
        uiElemsBinder.title.text = i18NStr.activity_3anniv_game_tip_006
        uiElemsBinder.scoreBg:SetActive(true)
        uiElemsBinder.reStartBtn:SetActive(true)
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.backBtn, self.OnClickBack)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reStartBtn, self.OnClickReStart)
end

--取消订阅时间
function M:OnUnInitEvent()

end

function M:OnClose()

end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
    Event.Brocast(InternalEvt.roguelike_game_ctrl,1)
end

function M:OnClickBack()
    self:Close()
    Event.Brocast(InternalEvt.roguelike_game_ctrl,1)
end

function M:OnClickReStart()
    self:Close()
    CommonHelper.GameFlowLog("activity_3rd_game_start_again_click")
    Event.Brocast(InternalEvt.roguelike_game_ctrl,2)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder) 
    uiElemsBinder.backTxt.text = i18NStr.activity_3anniv_game_btn_004
    uiElemsBinder.reStartTxt.text = i18NStr.activity_3anniv_game_btn_005
    local sub_name = {
        [1] = i18NStr.act_3anniv_game_tip_024,
        [2] = i18NStr.act_3anniv_game_tip_025,
        [3] = i18NStr.act_3anniv_game_tip_026,
        [4] = i18NStr.act_3anniv_game_tip_027
    }
    for k,txt in ipairs(uiElemsBinder.txts or {}) do
        txt.text = sub_name[k]
    end
end

return M
