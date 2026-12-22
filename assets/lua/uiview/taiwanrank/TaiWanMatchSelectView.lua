--[[
    %@des
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()

end

--------------------------------------------------------------------
function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.item_eles = {}
    for k,go in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.item_eles,ele)
    end
    self.guideModel = GameModules.ModelMgr:GetModel(EModelType.Guide)
    self.select_idx = 0
end

function M:OnShow()
    CommonHelper.GameFlowLog("tai_mahjong_rank_select_display") 
    self:RefreshSelect()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.nextBtn, self.OnClickNext)
    for k,ele in pairs(self.item_eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,k)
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

function M:OnClickNext()
    if self.select_idx == 0 then
        return
    end

    if self.select_idx == 1 then
        CommonHelper.GameFlowLog("tai_mahjong_rank_select_no")
    else
        CommonHelper.GameFlowLog("tai_mahjong_rank_select_yes")
    end

    self.guideModel:selectGameFavor(self.select_idx - 1,1)
end

function M:OnSelectGameFavor()

    self.uiElemsBinder.aniamtor:Play("TaiWanMatch_Close")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickItem(go,idx)
  
    self.select_idx = idx
    self:RefreshSelect()

end

function M:RefreshSelect()
    local uiElemsBinder = self.uiElemsBinder
    for k, ele in pairs(self.item_eles or {}) do
        if k == self.select_idx then
            ele.select:SetActive(true)
            ele.select2:SetActive(true)
        else
            ele.select:SetActive(false)
            ele.select2:SetActive(false)
        end
    end
    uiElemsBinder.nextBtn:SetActive(self.select_idx > 0)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.TAI_MAHJONG_RANK_NEWTIPS_1
    uiElemsBinder.nextTxt.text = i18NStr.ACHIEVE_BAT_011
    uiElemsBinder.desc.text = ""
    uiElemsBinder.bubbleMsg.text = i18NStr.TAI_MAHJONG_RANK_NEWTIPS_2
    local tips = {
        i18NStr.TAI_MAHJONG_RANK_NEWTIPS_3,
        i18NStr.TAI_MAHJONG_RANK_NEWTIPS_4
    }
    for k,ele in ipairs(self.item_eles or {}) do
        ele.tipTxt.text = tips[k]
    end
end

return M
