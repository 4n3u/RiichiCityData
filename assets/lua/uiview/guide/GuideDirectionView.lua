--[[
    %@des
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local guide_cfg = {

    [1] = {
        recommend = false,
        info = "GUIDE2026_GAMEGUIDE_1"
    },
    [2] = {
        recommend = true,
        info = "GUIDE2026_GAMEGUIDE_2"
    },
    [3] = {
        recommend = false,
        info = "GUIDE2026_GAMEGUIDE_3"
    },
    [4] = {
        recommend = false,
        info = "GUIDE2026_GAMEGUIDE_4"
    }
}

function M:ctor()

end

--------------------------------------------------------------------
function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)

    self.eles = {}
    self.select_idx = 0
    for k,go in pairs(uiElemsBinder.items or {}) do
        local cfg = guide_cfg[k]
        local ele = CommonHelper.GetUIElemBinder(go)
        if cfg.recommend then
            ele.recommend:SetActive(true)
        else
            ele.recommend:SetActive(false)
        end

        if cfg.info then
            ele.descBg:SetActive(true)
            ele.desc.text = i18NStr[cfg.info]
        else
            ele.descBg:SetActive(false)
        end
        table.insert(self.eles,ele)
    end


end

function M:OnShow()
    CommonHelper.GameFlowLog("guide_play_popup")
    self:RefreshSelect()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.disableBtn, self.OnClickDisable)
    for k,ele in pairs(self.eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,k)
    end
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

function M:RefreshSelect(idx)
    local uiElemsBinder = self.uiElemsBinder
    for k, ele in pairs(self.eles or {}) do
        if k == self.select_idx then
            ele.select1:SetActive(true)
            ele.select2:SetActive(true)
            ele.descBg:SetActive(true)
        else
            ele.select1:SetActive(false)
            ele.select2:SetActive(false)
            ele.descBg:SetActive(false)
        end
    end
    if self.select_idx <= 0 then
        uiElemsBinder.okBtn:SetActive(false)
        uiElemsBinder.disableBtn:SetActive(true)
    else
        uiElemsBinder.okBtn:SetActive(true)
        uiElemsBinder.disableBtn:SetActive(false)
    end
end

function M:OnClickOk()

    if self.select_idx == 1 then
        UIHelper.ShowView(UIViewDef.MahjongStudyMain)        
    end

    if self.select_idx == 2 then
        UIHelper.ShowView(UIViewDef.MahjongStudyMain,2)
    end

    if self.select_idx == 3 then
        UIHelper.ShowView(UIViewDef.Matching,false,4)
    end

    if self.select_idx == 4 then
        UIHelper.ShowView(UIViewDef.LeisureGames)
    end
    CommonHelper.GameFlowLog("guide_play_popup_choose",self.select_idx)
    self.guideModel:userGuide(self.select_idx)
    self:OnClickClose()
end

function M:OnClickDisable()
    self.guideModel:userGuide(0)
    CommonHelper.GameFlowLog("guide_play_popup_choose",0)
    self:OnClickClose()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClickItem(go,idx)
    self.select_idx = idx
    self:RefreshSelect()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.okTxt.text      = i18NStr.COMMON_NAME_OK
    uiElemsBinder.disableTxt.text = i18NStr.ASSISTANT_POPUP_3
    uiElemsBinder.title.text      = i18NStr.GUIDE2026_GAMEGUIDE_TITLE
    for k,cmp in pairs(uiElemsBinder.texts or {}) do
        cmp.text = i18NStr.GUIDE2026_GAMEGUIDE_REC
    end
end

return M
