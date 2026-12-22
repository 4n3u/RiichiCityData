--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2024/08/06 18:20:11
    Comment: 
]]

local UIViewBase     = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local M              = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.watch_list_view = SimpleListView.new(uiElemsBinder.content, uiElemsBinder.watchItem, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    self.sgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.story_datas = {}
    self.activity_id = nil
end

function M:OnShow(activity_id)
    --过滤出剧情数据
    self.activity_id = activity_id
    self:OnSgStoryList()
    self.sgProwlerModel:sgStoryList(self.activity_id)
    CommonHelper.GameFlowLog("activity_sg_cpm_story_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.sgStoryList, self.OnSgStoryList)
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

function M:OnSgStoryList(data,req_data)
    local story_data = self.sgProwlerModel:GetStoryData()
    if story_data == nil then
        return
    end
    local show_list = {}
    for k,v in pairs(story_data or {}) do
        local story_name = "story_"..v.id
        local story_config = Configuration.GetStoryConfig(story_name)
        if story_config then
            local title = i18NStr[story_config.title]
            local file_name = story_name
            local unlock = v.unlock
            local chapter_unlock = i18NStr[story_config.chapter_unlock]
            local item = {title =title,file_name = file_name,unlock = unlock,chapter_unlock = chapter_unlock,id = v.id }
            table.insert(show_list,item)
        end
    end
    self.watch_list_view:UpdateListData(show_list)
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("activity_sg_cpm_story_close")
end

function M:OnInitWatchItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.watchBtn, self.OnClickWatch, item_info)
end

function M:OnUpdateWatchItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local unlock = data.unlock
    if not unlock then
        elemsBinder.name.text = string.format("<color=#938B79>%s</color>",data.title)
    else
        elemsBinder.name.text = data.title
    end
    elemsBinder.watchBtn:SetActive(unlock)
    elemsBinder.locked:SetActive(not unlock)
    elemsBinder.lockedTxt.text = data.chapter_unlock
end

function M:OnClickWatch(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    local file_name = data.file_name
    if file_name == nil then
        return
    end
    if not data.unlock then
        --未解锁
        return
    end
    --播放剧情
    CommonHelper.GameFlowLog("activity_sg_cpm_story_review",data.id)
    CommonHelper.PlayStoryByFileName(file_name,function(id,skip)
        if skip then
            --跳过
        end
    end,true)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    local watchEle = CommonHelper.GetUIElemBinder(uiElemsBinder.watchItem)
    watchEle.watchTxt.text = i18NStr.sg_activity_btn_view
end

return M