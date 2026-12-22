--ins SkillItem base class
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class()

function M:ctor(go,id,idx,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.parent               = parent
    self.transform            = go.transform
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.skillMahjongModel    = GameModules.ModelMgr:GetModel(EModelType.SkillMahjongModel)
    self.task_list_view       = SimpleListView.new(self.elemsBinder.content, self.elemsBinder.taskItem, self.OnInitTaskItem, self.OnUpdateTaskItem, self)
    self:Init()
    self:InitEvent()
    self:UpdateLanguage()
end

function M:Init()
    local elemsBinder = self.elemsBinder
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder

end

function M:SetData(task_list)
    self.task_list_view:UpdateListData(task_list)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:OnInitTaskItem(item_info)
    local ele = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, ele.go, self.OnClickTaskItem, item_info)
end

function M:OnUpdateTaskItem(item_info, data, data_idx)
    local ele = item_info.elemsBinder
    ele.taskTitle.text = data.title
    ele.taskDesc.text = data.desc
end

function M:OnClickTaskItem(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    Event.Brocast(InternalEvt.skill_mahjong_task_trigger,data)
end

function M:Destroy() 

end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title.text = i18NStr.act_4anniv_game_quest
    
end

return M
