--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/10/19 12:20:11
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local SimpleListView = require "UIView.Common.SimpleListView"
local cache_vec3 = Vector3.New(0, 0)
local M = class(UIViewBase)

local role_configs = {
    {
        role = 10021,
        src = "halloween2023_tab_review_xcz",
        skin_id = 1002103,
        res_name = "10021_3",
        pos = {x = 2 ,y = -116.1},
        size = {x = 1415.5,y = 1415.5}
    },
    {
        role = 10009,
        src = "halloween2023_tab_review_xhzl",
        skin_id = 1000902,
        res_name = "10009_2",
        pos = {x = -26 ,y = -146},
        size = {x = 1219.2,y = 1638.4}
    },
    {
        role = 10007,
        src = "halloween2023_tab_review_bhx",
        skin_id = 1000703,
        res_name = "10007_3",
        pos = {x = 90.3 ,y = -81.9},
        size = {x = 1449.6,y = 1638.4}
    },
    {
        role = 10022,
        src = "halloween2023_tab_review_bpzz",
        skin_id = 1002202,
        res_name = "10022_2",
        pos = {x = -33.8 ,y = 60},
        size = {x = 2048,y = 1832}
    },
    {
        role = 10002,
        src = "halloween2023_tab_review_szhn",
        skin_id = 1000206,
        res_name = "10002_6",
        pos = {x = -22.9 ,y = -11.7},
        size = {x = 943,y = 943}
    },
    {
        role = 0,
        src = "halloween2023_tab_review_op",
        skin_id = nil,
        pos = {x = -34 ,y = 0},
        size = {x = 0,y = 0}
    }
}

function M:ctor()
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.halloweenModel = GameModules.ModelMgr:GetModel(EModelType.HalloweenModel)
    local uiElemsBinder = self.uiElemsBinder
    self.watch_list_view = SimpleListView.new(uiElemsBinder.watchContent, uiElemsBinder.watchItem, self.OnInitWatchItem, self.OnUpdateWatchItem, self)
    self.role_list_view = SimpleListView.new(uiElemsBinder.roleContent, uiElemsBinder.roleItem, self.OnInitRoleItem, self.OnUpdateRoleItem, self)
    self.select_role_id = role_configs[1].role
    self.activity_id = nil
    self.first_enter = true
    self.play_aim = false
end

function M:OnShow(activity_id)
    self.activity_id = activity_id
    self.role_list_view:UpdateListData(role_configs)
    
    local send_gift_data = self.halloweenModel:GetSendGiftData()
    if send_gift_data == nil then
        self.halloweenModel:halloweenSendInfo(self.activity_id)
    else
        self:OnHalloweenSendInfo()
    end
    self:OnClickRole(nil,{data = role_configs[1]})
    self.first_enter = false
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.mask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    Event.AddSelfListener(self, InternalEvt.halloweenSendInfo, self.OnHalloweenSendInfo)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnInitWatchItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.watchBtn, self.OnClickWatch, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.locked, self.OnClickLocked)
    
end

function M:OnUpdateWatchItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local times = self.halloweenModel:GetSendTimes(data.role)
    local is_lock = times < data_idx and data.role ~= 0
    if self.play_aim then
        elemsBinder.watchItem:SetActive(false)
        elemsBinder.watchItem:SetActive(true)
        elemsBinder.animator:Update(-0.08 * data_idx)
    end

    elemsBinder.chapterNum.text = data_idx
    elemsBinder.chapterName.text =  i18NStr[data.title]
    elemsBinder.locked:SetActive(is_lock)
end

function M:OnInitRoleItem(item_info)
    local elemsBinder = item_info.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.roleItem, self.OnClickRole, item_info)
end

function M:OnUpdateRoleItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    elemsBinder.roleHead.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityNewHalloweenStory",data.src)
    elemsBinder.select:SetActive(data.role == self.select_role_id)
end

function M:OnClickWatch(go,item_info)
    local data = item_info.data
    if data == nil then
        return 
    end
    local chapter_idx = item_info.data_idx
    local role_id = self.select_role_id
    local times = self.halloweenModel:GetSendTimes(role_id)
    if times >= chapter_idx then
        if role_id == 10002 then
            --三宅
            CommonHelper.GameFlowLog("activity_sweet_story_Kanna_review",chapter_idx)
        elseif role_id == 10021 then
            --小仓奏
            CommonHelper.GameFlowLog("activity_sweet_story_Kanade_review",chapter_idx)
        elseif role_id == 10009 then
            --夏海真凛
            CommonHelper.GameFlowLog("activity_sweet_story_Marin_review",chapter_idx)
        elseif role_id == 10007 then
            --百合香
            CommonHelper.GameFlowLog("activity_sweet_story_Yurika_review",chapter_idx)
        elseif role_id == 10022 then
            --不破真昼
            CommonHelper.GameFlowLog("activity_sweet_story_Mahiru_review",chapter_idx)
        else
            --其他
            CommonHelper.GameFlowLog("activity_sweet_story_Other_review")
        end
        UIHelper.ShowView(UIViewDef.ActivityHalloweenStory,role_id,chapter_idx) 
    end
end

function M:OnClickLocked()
    CommonHelper.ShowTips(i18NStr.ACT_SWEET_REVIEW_TIPS_LOCK)
end

function M:OnClickRole(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    if data.role == self.select_role_id and not self.first_enter then
        return
    end
    self.select_role_id = data.role
    self.role_list_view:ReloadDatas()
   
    local chapters = self.halloweenModel:GetStoryChapterData(self.select_role_id) or {}
    self.play_aim = true
    self.watch_list_view:UpdateListData(chapters)
    self.play_aim = false
    self.watch_list_view:ScrollTo(1)
    local uiElemsBinder = self.uiElemsBinder

    if data.res_name == nil then
        uiElemsBinder.poster.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivityNewHalloweenStory","halloween2023_img_review")
        uiElemsBinder.posterRtf.anchoredPosition = cache_vec3:Set(data.pos.x,data.pos.y,0)
        uiElemsBinder.poster:SetNativeSize()  
        uiElemsBinder.icon:SetActive(true)
    else
        local res_name =  data.res_name
        local role_sprite = self.uiResLoaderCmptCache:LoadSingleSprite(EResType.RoleImg, res_name)
        uiElemsBinder.poster.sprite = role_sprite
        uiElemsBinder.posterRtf.anchoredPosition = cache_vec3:Set(data.pos.x,data.pos.y,0)
        uiElemsBinder.posterRtf.sizeDelta = cache_vec3:Set(data.size.x,data.size.y,0) 
        uiElemsBinder.icon:SetActive(false)
    end
end

function M:OnHalloweenSendInfo()
    local chapters = self.halloweenModel:GetStoryChapterData(self.select_role_id) or {}
    self.watch_list_view:UpdateListData(chapters)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACT_SWEET_REVIEW_TITLE
    local watch_ele = CommonHelper.GetUIElemBinder(uiElemsBinder.watchItem)
    watch_ele.lockedTxt.text = i18NStr.ACT_SWEET_REVIEW_LOCK
    watch_ele.watchTxt.text = i18NStr.ACT_SWEET_REVIEW_BTN
end
return M
