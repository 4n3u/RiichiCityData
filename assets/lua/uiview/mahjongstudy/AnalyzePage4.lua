local AnalyzePageBase = require "UIView/MahjongStudy/AnalyzePageBase"
local M = class(AnalyzePageBase)

function M:Init()
    self.be_select_ele = nil
end

function M:SetData(data)
    local elemsBinder = self.elemsBinder

    --一番役
    local container1 = elemsBinder.layout1
    local one_list = self:GetFanList(1)
    for k,v in ipairs(one_list) do
        local go = self:GetFanItem(container1)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..v.id]
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,v)
    end

    --二番役
    local two_list = self:GetFanList(2)
    local container2 = elemsBinder.layout2
    for k,v in ipairs(two_list) do
        local go = self:GetFanItem(container2)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..v.id]
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,v)
    end
  
      --三番役
      local three_list = self:GetFanList(3)
      local container3 = elemsBinder.layout3
      for k,v in ipairs(three_list) do
          local go = self:GetFanItem(container3)
          local ele = CommonHelper.GetUIElemBinder(go)
          ele.name.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..v.id]
          UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,v)
      end
      

    --六番役
    local six_list = self:GetFanList(6)
    local container4 = elemsBinder.layout4
    for k,v in ipairs(six_list)do
        local go = self:GetFanItem(container4)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..v.id]
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,v)
    end         

    --13 
    local xt_list = self:GetFanList(13)
    local container5 = elemsBinder.layout5
    for k,v in ipairs(xt_list)do
        local go = self:GetFanItem(container5)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..v.id]
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,v)
    end     
    
    local db_list = self:GetFanList(26)
    local container6= elemsBinder.layout6
    for k,v in ipairs(db_list)do
        local go = self:GetFanItem(container6)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr["ai_study_mahjong_learning_yaku_name_"..v.id]
        UITools.AddSelfClickHandle(self, go, self.OnClickFanInfo,v)
    end    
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
    if self.be_select_ele then
        self.be_select_ele.select:SetActive(false)
    end
    ele.select:SetActive(true)
    self.be_select_ele = ele
    UIHelper.ShowView(UIViewDef.MahjongStudyTip,cfg)
end

function M:GetFanList(num)
    local res = {}
    local cfgs = Configuration.mahjong_study_fan_config
    for k,v in pairs(cfgs or {}) do
        if v.fan_num == num then
            table.insert(res,v)
        end
    end
    
    table.sort(res,function (a,b)        
        return a.rank < b.rank
    end)

    return res
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.headerName1.text = i18NStr.ai_study_mahjong_learning_explanation_fan_1
    elemsBinder.headerName2.text = i18NStr.ai_study_mahjong_learning_explanation_fan_2
    elemsBinder.headerName3.text = i18NStr.ai_study_mahjong_learning_explanation_fan_3
    elemsBinder.headerName4.text = i18NStr.ai_study_mahjong_learning_explanation_fan_6
    elemsBinder.headerName5.text = i18NStr.ai_study_mahjong_learning_explanation_fan_13
    elemsBinder.headerName6.text = i18NStr.ai_study_mahjong_learning_explanation_fan_26
end

return M