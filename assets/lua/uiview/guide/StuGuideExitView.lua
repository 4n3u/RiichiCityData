--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/8/17 18:48:37
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local guide_cfg_a = {
    [6] = {
        stage = 6,
        title = "GUIDE2026_TUTORIAL_TITLE_1",
        des = "GUIDE2026_TUTORIAL_DES_1"
    },
    [10] = {
        stage = 10,
        title = "GUIDE2026_TUTORIAL_TITLE_2",
        des = "GUIDE2026_TUTORIAL_DES_2"
    },
    [11] = {
        stage = 11,
        title = "GUIDE2026_TUTORIAL_TITLE_2",
        des = "GUIDE2026_TUTORIAL_DES_3"
    },
    [12] = {
        stage = 12,
        title = "GUIDE2026_TUTORIAL_TITLE_4",
        des = "GUIDE2026_TUTORIAL_DES_4"
    },
    [14] = {
        stage = 14,
        title = "GUIDE2026_TUTORIAL_TITLE_5",
        des = "GUIDE2026_TUTORIAL_DES_5"
    },
}


local guide_cfg_rv = {
    [8] = {
        stage = 6,
        title = "GUIDE2026_TUTORIAL_TITLE_1",
        des = "GUIDE2026_TUTORIAL_DES_1"
    },
    [11] = {
        stage = 10,
        title = "GUIDE2026_TUTORIAL_TITLE_2",
        des = "GUIDE2026_TUTORIAL_DES_2"
    },
    [12] = {
        stage = 11,
        title = "GUIDE2026_TUTORIAL_TITLE_2",
        des = "GUIDE2026_TUTORIAL_DES_3"
    },
    [13] = {
        stage = 12,
        title = "GUIDE2026_TUTORIAL_TITLE_4",
        des = "GUIDE2026_TUTORIAL_DES_4"
    },
    [15] = {
        stage = 14,
        title = "GUIDE2026_TUTORIAL_TITLE_5",
        des = "GUIDE2026_TUTORIAL_DES_5"
    },
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.call_back = nil
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
end

function M:OnShow(is_review,stage,call_back)
    local uiElemsBinder = self.uiElemsBinder
    local root_select = self.guideModel:GetGuideSelect()
    local sub_select = self.guideModel:GetGuideSubSelect()
    local is_re_view = self.guideModel:GetIsReview()
    local nodeId = self.guideModel:GetNodeId()
    local cfg = nil
    if is_review then
        cfg = guide_cfg_rv[stage]
    else
        cfg =  guide_cfg_a[nodeId]
    end

    if cfg == nil then
        uiElemsBinder.skipTip2.text = i18NStr.guide_new_tip_skip_confirm
        uiElemsBinder.normal:SetActive(false)
        uiElemsBinder.special:SetActive(true)
    else
        uiElemsBinder.normal:SetActive(true)
        uiElemsBinder.special:SetActive(false)
        uiElemsBinder.subTitle.text = i18NStr[cfg.title]
        uiElemsBinder.content.text = i18NStr[cfg.des]
    end
    self.call_back = call_back
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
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
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickOk()
    local guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    local stage = guideModel:GetGuideStage()
    CommonHelper.GameFlowLog("tutorial_skip_yes_click",nil,nil,stage)
    if self.call_back then
        self.call_back()
    end
    self:Close()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder    
    uiElemsBinder.skipTip.text = i18NStr.guide_new_tip_skip_confirm
    uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_YES
    uiElemsBinder.cancelTxt.text = i18NStr.COMMON_NAME_NO
    uiElemsBinder.title.text = i18NStr.PROMPT_TITLE

end

return M
