--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:29:12
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M = class(UIViewBase)
local LevelType = {
    Story = 0,
    Boss = 1,
    EX  = 2
}

function M:ctor()
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.whiteLoverModel = GameModules.ModelMgr:GetModel(EModelType.WhiteLoverModel)
    self.watch_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.watchItem, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    self.story_datas = {}
    self.level_data = nil
end

function M:OnShow(level_data)
    self.level_data = level_data
    --过滤出剧情数据
    local list_data = {}
    local idx = 0 
    for k,v in pairs(self.level_data or {})do
        if v.type == LevelType.Story then
            idx = idx + 1
            local story = self.whiteLoverModel:GetStoryByIdx(idx)
            local story_name = i18NStr[story.title]
            local item = {idx = idx,status = v.status,story_name = story_name,config = story,level = v.level}
            table.insert(list_data,item)
        end
    end
    self.watch_list_view:UpdateListData(list_data)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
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

function M:OnInitWatchItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickWatch, item_info)
end

function M:OnUpdateWatchItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local is_locked = data.status == EnumDefine.TaskStatus.Todo or data.status  == EnumDefine.TaskStatus.Lock
    if is_locked then
        elemsBinder.name.text = string.format("<color=#938B79>%s</color>",data.story_name)
    else
        elemsBinder.name.text = data.story_name
    end
    elemsBinder.default:SetActive(not is_locked)
    elemsBinder.notOpen:SetActive(is_locked)
    elemsBinder.watchBtn:SetActive(not is_locked)
    elemsBinder.locked:SetActive(is_locked)
    elemsBinder.mask:SetActive(is_locked)
end

function M:OnClickWatch(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local file_name = data.story_name
    if file_name == nil then
        return
    end
    if data.status == EnumDefine.TaskStatus.Lock or data.status == EnumDefine.TaskStatus.Todo then

        CommonHelper.ShowTips(i18NStr.act_Marionette_story_tips)
        return
    end
    --播放剧情
    CommonHelper.PlayStoryByConfig(data.config,function(id,skip)
        if skip then
            CommonHelper.GameFlowLog("activity_FA_story_skip_click",data.level)
        end
    end,true)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    local ele = CommonHelper.GetUIElemBinder(uiElemsBinder.watchItem)
    uiElemsBinder.title.text = i18NStr.act_Marionette_story_title_003
    ele.watchTxt.text = i18NStr.act_Marionette_story_btn_view
    ele.lockedTxt.text = i18NStr.activity_Marionette_btn_006
end

return M