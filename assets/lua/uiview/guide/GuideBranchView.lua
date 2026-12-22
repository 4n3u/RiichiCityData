--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)


local root_cfg = {

    [1] = {
        name = "GUIDE2026_CHOICE_A",
        desc = "GUIDE2026_CHOICE_A1",
    },
    [2] = {
        name = "GUIDE2026_CHOICE_B",
        desc = "GUIDE2026_CHOICE_B1",
    },
    [3] = {
        name = "GUIDE2026_CHOICE_C",
        desc = "GUIDE2026_CHOICE_C1",
    },
}

local sub_cfg = {

    [1] = {
        name = "GUIDE2026_CHOICE_D",
        desc = ""
    },
    [2] = {
        name = "GUIDE2026_CHOICE_E",
        desc = ""
    }
}


function M:ctor()


end

--------------------------------------------------------------------
function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.sdkModel  = GameModules.ModelMgr:GetModel(EModelType.SDK)
    self.eles1 = {}
    self.eles2 = {}
    self.select_idx1 = 1
    self.select_idx2 = 1
    for k,go in pairs(uiElemsBinder.items1 or {}) do
        local cfg = root_cfg[k]
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.title.text = i18NStr[cfg.name]
        ele.desc.text = i18NStr[cfg.desc]
        table.insert(self.eles1,ele)
    end

    for k,go in pairs(uiElemsBinder.items2 or {}) do
        local cfg = sub_cfg[k]
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.title.text = i18NStr[cfg.name]
        ele.desc.text = i18NStr[cfg.desc]
        table.insert(self.eles2,ele)
    end
end

function M:OnShow()

    local login_data = self.sdkModel:GetLoginData()
    local uiElemsBinder = self.uiElemsBinder
    if login_data.registerLang == "zh-hk" then
        uiElemsBinder.container2:SetActive(true)
        uiElemsBinder.container:SetActive(false)
        CommonHelper.GameFlowLog("guide_mj_type_display")
    else
        uiElemsBinder.container2:SetActive(false)
        uiElemsBinder.container:SetActive(true)
    end
    CommonHelper.GameFlowLog("tutorial_choose")
    self:RefreshSelect()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.disableBtn, self.OnClickDisable)
    for k,ele in pairs(self.eles1 or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,1,k)
    end

    for k,ele in pairs(self.eles2 or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,2,k)
    end

    for k, go in pairs(uiElemsBinder.options or {}) do
        UITools.AddSelfClickHandle(self, go, self.OnClickOption,k)
    end
    Event.AddSelfListener(self, InternalEvt.selectGameFavor, self.OnSelectGameFavor)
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

function M:RefreshSelect()

    local uiElemsBinder = self.uiElemsBinder
    for k,ele in pairs(self.eles1 or {}) do
        if k == self.select_idx1 then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
    end

    for k,ele in pairs(self.eles2 or {}) do
        if k == self.select_idx2 then
            ele.select:SetActive(true)
        else
            ele.select:SetActive(false)
        end
    end

    if self.select_idx1 <= 0 or self.select_idx2 <= 0 then
        uiElemsBinder.okBtn:SetActive(false)
        uiElemsBinder.disableBtn:SetActive(true)
    else
        uiElemsBinder.okBtn:SetActive(true)
        uiElemsBinder.disableBtn:SetActive(false)
    end
end


function M:OnClickOk()
    if self.select_idx1 == 1 then
        if self.select_idx2 == 1 then
            --新手，需要剧情
            self.guideModel:SetGuideConfigEx(1,1)
            self.guideModel:SetCacheGuide(2,4)
            self.guideModel:SkipToStage(5)
            self.guideModel:StartGuide()
            CommonHelper.GameFlowLog("tutorial_choose_A_click")
            CommonHelper.GameFlowLog("tutorial_choose_D_click")
        end

        if self.select_idx2 == 2 then
            --新手不需要剧情
            self.guideModel:SetGuideConfigEx(1,2)
            self.guideModel:SetCacheGuide(2,4)
            self.guideModel:SkipToStage(6)
            self.guideModel:StartGuide()
            CommonHelper.GameFlowLog("tutorial_choose_A_click")
            CommonHelper.GameFlowLog("tutorial_choose_E_click")
        end
    end

    if self.select_idx1 == 2 then
        
        if self.select_idx2 == 1 then
            --略有了解，需要剧情
            self.guideModel:SetGuideConfigEx(2,1)
            self.guideModel:SetCacheGuide(2,4)
            self.guideModel:SkipToStage(5)
            self.guideModel:StartGuide()
            CommonHelper.GameFlowLog("tutorial_choose_B_click")
            CommonHelper.GameFlowLog("tutorial_choose_D_click")
        end

        if self.select_idx2 == 2 then
            --略有了解，不需要剧情
            self.guideModel:SetGuideConfigEx(2,2)
            self.guideModel:SetCacheGuide(2,4)
            self.guideModel:SkipToStage(8)
            self.guideModel:StartGuide()
            CommonHelper.GameFlowLog("tutorial_choose_B_click")
            CommonHelper.GameFlowLog("tutorial_choose_E_click")
        end
    end

    if self.select_idx1 == 3 then
        --我是老玩家
        if self.select_idx2 == 1 then
            self.guideModel:SetGuideConfigEx(3,1)
            self.guideModel:SetCacheGuide(2,4)
            self.guideModel:SkipToStage(5)
            self.guideModel:StartGuide()
            CommonHelper.GameFlowLog("tutorial_choose_C_click")
            CommonHelper.GameFlowLog("tutorial_choose_D_click")
        else
            self.guideModel:SetGuideConfigEx(3,2)
            self.guideModel:SetCacheGuide(2,4)
            self.guideModel:SkipToStage(8)
            self.guideModel:StartGuide()
            CommonHelper.GameFlowLog("tutorial_choose_C_click")
            CommonHelper.GameFlowLog("tutorial_choose_E_click")
        end
      
    end
    self:OnClickClose()
end

function M:OnClickClose()
    local uiElemsBinder = self.uiElemsBinder
end

function M:OnClickDisable()

end

function M:OnClickItem(go,type,idx)
    if type == 1 then
        self.select_idx1 = idx
    else
        self.select_idx2 = idx
    end
    self:RefreshSelect()
end

function M:OnClickOption(go,idx)
    self.guideModel:selectGameFavor(idx - 1)
    CommonHelper.GameFlowLog("guide_mj_type_choose",idx - 1)
end

function M:OnSelectGameFavor(data,req_data)
    local uiElemsBinder = self.uiElemsBinder
    if req_data.option == 1 then
        --台麻
        --只走节点8,16
        --跳到节点8
        self.guideModel:SetGuideConfigEx(3,2,true)
        self.guideModel:SetCacheGuide(2,4)
        self.guideModel:SkipToStage(8)
        self.guideModel:StartGuide()
    else
        uiElemsBinder.container2:SetActive(false)
        uiElemsBinder.container:SetActive(true)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text        = i18NStr.ACHIEVE_BAT_011
    uiElemsBinder.disableTxt.text   = i18NStr.ACHIEVE_BAT_011
    uiElemsBinder.title.text        = i18NStr.GUIDE2026_CHOICE_TITLE
    uiElemsBinder.desc.text         = i18NStr.GUIDE2026_CHOICE_SUB
    uiElemsBinder.titleTw.text      = i18NStr.guide_mahjong_type
    uiElemsBinder.descTw.text       = ""
end

return M
