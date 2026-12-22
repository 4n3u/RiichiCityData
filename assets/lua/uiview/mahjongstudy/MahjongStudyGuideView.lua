--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]

local UIViewBase = require "Modules/UIView/UIViewBase"
local TimerTable = require "Common/TimerTable"
local GuideBanner = require "UIView/MahjongStudy/GuideBanner"
local M          = class(UIViewBase)
local MAX_PAGE = 6

local ColorBlue = Color.New(14 / 255,136 / 255,214 /255,1)
local ColorGold = Color.New(238 / 255,164 / 255,0,1)
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.bannerCmp = GuideBanner.new(uiElemsBinder.bannerNode,self.uiResLoaderCmptCache,"MahjongStudyGuide",1156,self)
    self.bannerCmp2 = GuideBanner.new(uiElemsBinder.bannerNode2,self.uiResLoaderCmptCache,"MahjongStudyGuide",1156,self)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.page_idx = 1
    self.select_idx = 0
    self.timerTable = nil
    self.pageBinders = {}
    self.normal_sp = nil
    self.select_sp = nil
    self.has_test = false
    self.done_banner_idxs = {}
    for idx, go in pairs(uiElemsBinder.pages or {}) do
        self.pageBinders[idx] = CommonHelper.GetUIElemBinder(go)    
    end
    self.display_cor = nil
end

function M:OnShow()
    self.timerTable = TimerTable.new()
    self.page_idx = 1 --self.mahjongStudyModel:GetMahjongStudyGuideStep(self.my_user_id)
    if self.page_idx >= MAX_PAGE then
        self.page_idx = 1
    end
    self:RefreshDisplay()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okBtn, self.OnClickOk)

    --Banner注册翻页事件
    self.bannerCmp:BindSwipeCallBack(function (idx,banner_data)    
        self:OnSwipeCallBack(idx,banner_data)
    end)
    self.bannerCmp2:BindSwipeCallBack(function (idx,banner_data)    
     
    end)
    Event.AddSelfListener(self, NetEvt.mjPracticeGuideStart, self.OnMjPracticeGuideStart)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.bannerCmp:Destroy()
    self.bannerCmp2:Destroy()
end

--界面销毁
function M:OnDestroy()

end

function M:OnClickClose()
    self:Close()
end

function M:RefreshDisplay()
    local uiElemsBinder = self.uiElemsBinder
    local binder = self.pageBinders[self.page_idx]
    local prebinder = self.pageBinders[self.page_idx - 1]
    binder.go:SetActive(true)
    if prebinder then
        prebinder.go:SetActive(false)
    end

    if self.page_idx == 1 then
        self.timerTable:Append(function ()
            uiElemsBinder.okBtn:SetActive(true)
        end,1,1)
    end

    if self.page_idx == 2 then
        self.timerTable:Append(function ()
            uiElemsBinder.okBtn:SetActive(true)
        end,1,1)
    end

    if self.page_idx == 3 then
        
        local banner_list = {
            {
                banner = "center_item2_spcs",
            },
            {
                banner = "center_item2_pd",
            },
            {
                banner = "center_item2_fs",
            },
        }
        self.bannerCmp:UpdateBannerList(banner_list)
    end


    if self.page_idx == 4 then
        local banner_list = {
            {
                banner = "new_guide",
            },
        }
        self.bannerCmp2:UpdateBannerList(banner_list)
        uiElemsBinder.okBtn:SetActive(true)
    end

    if self.page_idx == 5 then
        uiElemsBinder.okBtn:SetActive(true)
    end

end

function M:OnSwipeCallBack(banner_idx,banner_data)
    if self.page_idx == 3 then
        self.done_banner_idxs[banner_idx] = true
        self:CheckBannerDone()
    end
end

function M:CheckBannerDone()
    local uiElemsBinder = self.uiElemsBinder
    local count = 0
    for k, v in pairs(self.done_banner_idxs or {}) do
        count = count + 1
    end
    if count >= 3 then
        uiElemsBinder.okBtn:SetActive(true)
    end
end

function M:OnClickOk()
    if self.page_idx == 5 then
        --开始水平测试
        Event.Brocast(InternalEvt.mahjong_check_end)
        self:Close()
        return
    end

    self.uiElemsBinder.okBtn:SetActive(false)
    self.page_idx = self.page_idx + 1
    self.mahjongStudyModel:SetMahjongStudyGuideStep(self.my_user_id,self.page_idx)
    if self.page_idx >= MAX_PAGE then
        Event.Brocast(InternalEvt.mahjong_check_end)
        self:Close()
    else
        self:RefreshDisplay()
    end
end


function M:OnMjPracticeGuideStart(data,req_data)
    --开始水平测试
    if req_data.type == 1 then
        self.page_idx = self.page_idx + 1  
        self:RefreshDisplay()
    else
        --测试
        UIHelper.ShowView(UIViewDef.MahjongStudyQA,true,false,nil,nil,nil)
        self:Close()
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.okTxt.text = i18NStr.t_continue
    local page1 = self.pageBinders[1]
    page1.title.text = i18NStr.ai_study_academy_guide_1

    local page2 = self.pageBinders[2]
    page2.title.text = i18NStr.ai_study_academy_guide_2

    local page3 = self.pageBinders[3]
    page3.bigTitle.text = i18NStr.ai_study_academy_guide_3_1
    page3.smallTitle.text = i18NStr.ai_study_academy_guide_3_2

    local page4 = self.pageBinders[4]
    page4.bigTitle.text = i18NStr.ai_study_academy_guide_4_1
    page4.smallTitle.text = i18NStr.ai_study_academy_guide_4_2

    local page5 = self.pageBinders[5]
    page5.title.text = i18NStr.ai_study_academy_guide_7
    
end


return M
