local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:Init()
    self.bef_select_ele = nil
end

function M:SetData(data)
    
    local elemsBinder = self.elemsBinder
    local container = elemsBinder.layout
    elemsBinder.playerFanNum.text = string.format(i18NStr.ai_study_mahjong_learning_explanation_yaku_sum_1,data.fangNum) 
    elemsBinder.headerName.text = i18NStr.ai_study_mahjong_learning_explanation_yaku_list

    if type(data.fangList) == "userdata" then
        data.fangList = {}
    end
    
    for k,v in pairs(data.fangList or {}) do
        local fan_id = tonumber(k)
        local cfg = Configuration.mahjong_study_fan_config[fan_id]
        local go = self:GetFanItem(container)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.fanName.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..cfg.id]
        ele.fanNum.text  = string.format(i18NStr.ai_study_mahjong_learning_mahjong_fan,v)
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,cfg)
    end
    elemsBinder.allFanNum.text = string.format(i18NStr.ai_study_mahjong_learning_explanation_yaku_sum_2,data.fangNum)
end

function M:GetFanItem(container)
    local elemsBinder = self.elemsBinder
    local temp = elemsBinder.fanItem
    local go = FunctionUtil.newObject(temp,container)
    go:SetActive(true)
    return go
end

function M:OnClickFanInfo(go,cfg)
    local ele = CommonHelper.GetUIElemBinder(go)
    if self.bef_select_ele then
        self.bef_select_ele.select:SetActive(false)
    end
    self.bef_select_ele = ele
    ele.select:SetActive(true)
    UIHelper.ShowView(UIViewDef.MahjongStudyTip,cfg)
end

function M:UpdateLanguage()


end

return M