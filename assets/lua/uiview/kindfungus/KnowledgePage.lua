--知识库
local PageBase   = require "UIView/KindFungus/PageBase"
local M          = class(PageBase)

function M:Init()
    local elemsBinder  = self.elemsBinder 
    self.layout1       = elemsBinder.grid1
    self.layout2       = elemsBinder.grid2
    self.tempGo        = elemsBinder.gridItem
    self.tempGo2       = elemsBinder.gridItem2
    self.level_gos     = {}
    self.object_gos    = {}
    self.objects_datas = {}
    self.levels_datas  = {}

    for k,v in pairs(Configuration.story_level_config or {}) do
        local item = {id = v.id,name = v.name}
        table.insert(self.levels_datas,item)
    end 
    for k,v in pairs(self.levels_datas or {}) do
        local go = self:GetGridGo(self.layout1)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr[v.name]
        table.insert(self.level_gos,go)
    end

    ----------------------------------------------------------------

    for k,v in pairs(Configuration.story_object_config or {}) do
        local item = {id = v.id,name = v.name}
        table.insert(self.objects_datas,item)
    end

    for k,v in pairs(self.objects_datas or {}) do
        local go = self:GetGridGo2(self.layout2)
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = i18NStr[v.name]
        table.insert(self.object_gos,go)
    end

end

function M:InitEvent()
    local elemsBinder = self.elemsBinder 
    UITools.AddSelfClickHandle(self,elemsBinder.backBtn,self.OnClickBack) 
    for k,go in pairs(self.level_gos or {}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickLevelItem,k) 
    end
    for k,go in pairs(self.object_gos or {}) do
        UITools.AddSelfClickHandle(self,go,self.OnClickObjectItem,k) 
    end
end

function M:GetGridGo(container)
    local go = FunctionUtil.newObject(self.tempGo,container)
    return go
end

function M:GetGridGo2(container)
    local go = FunctionUtil.newObject(self.tempGo2,container)
    return go
end

function M:OnClickLevelItem(go,idx)
    Event.Brocast(InternalEvt.on_phone_jump_page,1,self.levels_datas[idx].id)
end

function M:OnClickObjectItem(go,idx)
    Event.Brocast(InternalEvt.on_phone_jump_page,2,self.objects_datas[idx].id)
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder 
    elemsBinder.title.text = i18NStr.act_4th_phone_database_title
    elemsBinder.subTitle1.text = i18NStr.act_4th_phone_database_title_level
    elemsBinder.subTitle2.text = i18NStr.act_4th_phone_database_title_entities
    elemsBinder.desc.text = i18NStr.act_4th_phone_database_tipsInfo
end


return M