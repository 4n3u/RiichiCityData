--[[
    Copyright(c) HappyWoods
    Creator     : Jack
    Date        : 2024/1/10 10:54:58
    Comment: 
]]
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"

local M = class(UIViewBase)

local plotNum = 8 --8个章节剧情

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.chapterListView = SimpleListView.new(self.uiElemsBinder.contentRTran, self.uiElemsBinder.chapterItemObj, self.OnInitItem, self.OnUpdateItem, self)
end

function M:OnShow(currentStage)
    self.currentStage = currentStage
    local list = {}
    for i = 1, plotNum do
        list[i] = i
    end
    self.chapterListView:UpdateListData(list)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.maskObj, self.OnClickClose)
end

--取消订阅时间
function M:OnUnInitEvent()
end

function M:OnClickClose()
    self:Close()
end

function M:OnClose()
    self.uiElemsBinder.anim:Play("MelodyReviewPlotPanel_close")    
end

--界面销毁
function M:OnDestroy()
end

function M:OnInitItem(item_info)
    UITools.AddSelfClickHandle(self, item_info.itemGo, self.OnClickItem, item_info)
    UITools.AddSelfClickHandle(self, item_info.elemsBinder.watchBtnObj, self.OnClickWatch, item_info)
end

function M:OnUpdateItem(item_info, chapterIdx, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.chapterItemAnim.enabled = true
    elemsBinder.chapterItemAnim:Update(-data_idx*0.1)
    
    elemsBinder.numberImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Melody", "plot_chapter_"..chapterIdx)
    elemsBinder.titleTxt.text = i18NStr["story_80030"..chapterIdx.."_title"]
    elemsBinder.lockObj:SetActive(self:IsLock(chapterIdx))
end

function M:OnClickWatch(go, item_info)
    CommonHelper.PlayStoryByConfig(Configuration["story_80030"..item_info.data], nil, true)
end

local TaskStage = { 'F', 'E', 'D', 'C', 'B', 'A', 'S', 'S+', 'SS', 'SS+', 'SSS', 'SSS+'}
function M:OnClickItem(go, item_info)
    if self:IsLock(item_info.data) then
        CommonHelper.ShowTips(string.format(i18NStr.act_2anniv_tips_rank_lock, TaskStage[item_info.data]))
    end
end

function M:IsLock(chapterIdx)
    return chapterIdx > self.currentStage
end

function M:UpdateLanguage()
    LocalizationUtil.UpdateUILanguage(self.uiElemsBinder)
    local chapterItem = CommonHelper.GetUIElemBinder(self.uiElemsBinder.chapterItemObj)
    LocalizationUtil.UpdateUILanguage(chapterItem)
end

return M
