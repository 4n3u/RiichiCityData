--实体
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)

function M:Init()

    self.id = nil
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    UITools.AddSelfClickHandle(self,elemsBinder.frontBtn,self.OnClickFront)
    UITools.AddSelfClickHandle(self,elemsBinder.nextBtn,self.OnClickNext)
end

function M:SetData(id)
    self.id = id
    local elemsBinder = self.elemsBinder 
    local cfg = Configuration.story_object_config[id]
    if cfg == nil then
        return
    end
    local spr_name = "center_piyolist_item3_img_"..cfg.hazard_level
    elemsBinder.dangerNode.sprite = LocalizationUtil.GetLanSprite(spr_name, "StarChatBase", self.uiResLoaderCmptCache)
    elemsBinder.subTitle1.text = i18NStr[cfg.name]
    elemsBinder.desc1.text = i18NStr[cfg.habitat]
    elemsBinder.desc2.text = i18NStr[cfg.feature1]
    elemsBinder.desc3.text = i18NStr[cfg.feature2]


    local bef_id_cfg = Configuration.story_object_config[id - 1]
    if bef_id_cfg then
        elemsBinder.frontBtn:SetActive(true)
        elemsBinder.frontText.text = string.format(i18NStr.act_4th_phone_database_level_prev,i18NStr[bef_id_cfg.name] or "")
    else
        elemsBinder.frontBtn:SetActive(false)
    end

    local next_id_cfg = Configuration.story_object_config[id + 1]
    if next_id_cfg then
        elemsBinder.nextBtn:SetActive(true)
        elemsBinder.nextText.text = string.format(i18NStr.act_4th_phone_database_level_next,i18NStr[next_id_cfg.name] or "")
    else
        elemsBinder.nextBtn:SetActive(false) 
    end
    elemsBinder.scrollView.verticalNormalizedPosition = 1
end

function M:OnClickFront()
    self:SetData(self.id - 1)
end

function M:OnClickNext()
    self:SetData(self.id + 1)
end



function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
    elemsBinder.title.text         = i18NStr.act_4th_phone_database_entities_title
    elemsBinder.dangerTitle.text   = i18NStr.act_4th_phone_database_entities_danger_lever_title
    elemsBinder.habitatTitle.text  = i18NStr.act_4th_phone_database_entities_habitat
    elemsBinder.featureTitle.text  = i18NStr.act_4th_phone_database_entities_description
    elemsBinder.featureTitle2.text = i18NStr.act_4th_phone_database_entities_guide
    elemsBinder.tip.text = i18NStr.act_4th_phone_database_tipsInfo
end


return M