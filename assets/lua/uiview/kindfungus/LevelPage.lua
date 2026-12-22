--层级
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)


function M:Init()
    local elemsBinder = self.elemsBinder 
    self.container    = elemsBinder.infoLayout
    self.container2   = elemsBinder.wayLayout
    self.tempGo       = elemsBinder.infoItem
    self.tempGo2      = elemsBinder.wayItem
    self.tempGo3      = elemsBinder.objectItem
    self.container3   = elemsBinder.objLayout
    self.id           = nil
    self.base_list    = {}
    self.way_list     = {}
    self.object_list  = {}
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
    local cfg = Configuration.story_level_config[id]
    if cfg == nil then
        return
    end
    elemsBinder.subTitle1.text = i18NStr[cfg.name]
    elemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("StarChatBase",cfg.poster)

    for k,go in pairs(self.base_list or {}) do
        go:SetActive(false)
    end

    local items = {

        {name = i18NStr.act_4th_phone_database_level_text_survival,val = cfg.survival_difficulty},
        {name = i18NStr.act_4th_phone_database_level_text_safety,val = cfg.risk_factor},
        {name = i18NStr.act_4th_phone_database_level_text_stability,val = cfg.space_state},
        {name = i18NStr.act_4th_phone_database_level_text_EntityCount,val = cfg.object_count},
    }
    for k, v in pairs(items or {}) do
        local go = self:GetOrCreateBaseGo(k)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = v.name
        ele.val.text = i18NStr[v.val]
    end
    elemsBinder.desc.text = i18NStr[cfg.desc]
    
    --实体
    for k,go in pairs(self.object_list or {}) do
        go:SetActive(false)
    end
    for k,v in pairs(cfg.objects or {}) do
        local obj_cfg = Configuration.story_object_config[v]
        if obj_cfg then
            local go = self:GetOrCreateObjectGo(k)
            go:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(go)
            ele.name.text = i18NStr[obj_cfg.name]
        end       
    end

    --通道
    for k,go in pairs(self.way_list or {}) do
        go:SetActive(false)
    end
    for k, v in pairs(cfg.pass or {}) do
        local go = self:GetOrCreateWayGo(k)
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr[v.way]
        ele.val.text = i18NStr[v.aim]
    end    

    --上一个。下一个

    local bef_id_cfg = Configuration.story_level_config[id -1]
    if bef_id_cfg then
        elemsBinder.frontBtn:SetActive(true)
        elemsBinder.frontText.text = string.format(i18NStr.act_4th_phone_database_level_prev,i18NStr[bef_id_cfg.name] or "")
    else
        elemsBinder.frontBtn:SetActive(false)
    end

    local next_id_cfg = Configuration.story_level_config[id + 1]
    if next_id_cfg then
        elemsBinder.nextBtn:SetActive(true)
        elemsBinder.nextText.text = string.format(i18NStr.act_4th_phone_database_level_next,i18NStr[next_id_cfg.name] or "")
    else
        elemsBinder.nextBtn:SetActive(false)
    end
    elemsBinder.scrollView.verticalNormalizedPosition = 1
end

function M:GetOrCreateObjectGo(idx)
    local go = self.object_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tempGo3,self.container3)
        table.insert(self.object_list,go)
   end
   return go
end

function M:GetOrCreateWayGo(idx)
    local go = self.way_list[idx]
    if go == nil then
        go = FunctionUtil.newObject(self.tempGo2,self.container2)
        table.insert(self.way_list,go)
   end
   return go
end

function M:GetOrCreateBaseGo(idx)
    local go = self.base_list[idx]
    if go == nil then
         go = FunctionUtil.newObject(self.tempGo,self.container)
         table.insert(self.base_list,go)
    end
    return go
end

function M:OnClickFront()
    self:SetData(self.id - 1)
end

function M:OnClickNext()
    self:SetData(self.id + 1)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
    elemsBinder.baseTitle.text   = i18NStr.act_4th_phone_database_level_text_basic
    elemsBinder.objectTitle.text = i18NStr.act_4th_phone_database_level_table_entities
    elemsBinder.wayTitle.text    = i18NStr.act_4th_phone_database_level_table_exits
    elemsBinder.headerName.text  = i18NStr.act_4th_phone_database_level_table_method
    elemsBinder.headerVal.text   = i18NStr.act_4th_phone_database_level_table_destination
    elemsBinder.tip.text = i18NStr.act_4th_phone_database_tipsInfo
    elemsBinder.title.text = i18NStr.act_4th_phone_database_level_title
end


return M