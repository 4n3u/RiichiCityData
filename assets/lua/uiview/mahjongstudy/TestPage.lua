
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local TimerTable      = require "Common/TimerTable"
local GuideBanner     = require "UIView/MahjongStudy/GuideBanner"
local M               = class()

local test_cfg = {

    [1] = {
        name = "ai_study_academy_guide_5_2",
        desc = "ai_study_academy_guide_5_2_1"
    },
    [2] = {
        name = "ai_study_academy_guide_5_3",
        desc = "ai_study_academy_guide_5_3_1"
    }
}


function M:ctor(go,uiResLoaderCmptCache,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.mahjongStudyModel    = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.parent               = parent
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.bannerCmp            = GuideBanner.new(self.elemsBinder.bannerNode,self.uiResLoaderCmptCache,"MahjongStudyGuide",810,self)
    self.eles                 = {}
    self.select_idx           = csharp.PlayerPrefs.GetInt(PrefsKey.mahjongstudy_cache_key,0)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    for k,go in pairs(self.elemsBinder.items or {}) do
       local ele = CommonHelper.GetUIElemBinder(go)
       local cfg = test_cfg[k]
       ele.name.text = i18NStr[cfg.name]
       ele.desc.text = i18NStr[cfg.desc]
       table.insert(self.eles,ele)
    end
    self.is_active = false
    self:InitEvent()
    self:Init()
    self:UpdateLanguage()
end


function M:Init()
    local elemsBinder = self.elemsBinder
    self:RefreshSelect()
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

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.startBtn, self.OnClickStart)
    UITools.AddSelfClickHandle(self, elemsBinder.disableBtn, self.OnClickDisable)
    for k,ele in pairs(self.eles or {}) do
        UITools.AddSelfClickHandle(self, ele.go, self.OnClickItem,k)
    end
    self.bannerCmp:BindSwipeCallBack(function (idx,banner_data)    
        self:OnSwipeCallBack(idx,banner_data)
    end)
end

function M:OnClickStart()
   --开始水平测试
   self.mahjongStudyModel:SetMahjongStudyGuideStep(self.my_user_id,1)
   self.mahjongStudyModel:mjPracticeGuideStart(self.select_idx,1) 

   if self.select_idx == 1 then
      CommonHelper.GameFlowLog("study_academy_practise_choice_1")
   else
      CommonHelper.GameFlowLog("study_academy_practise_choice_2")
   end

end

function M:OnClickDisable()


end

function M:OnSwipeCallBack(banner_idx,banner_data)


end

function M:OnClickItem(go,idx)  
    self.select_idx = idx 
    self:RefreshSelect()
    csharp.PlayerPrefs.SetInt(PrefsKey.mahjongstudy_cache_key,idx)
end

function M:RefreshSelect()
    local elemsBinder = self.elemsBinder
    for k,ele in pairs(self.eles or {}) do
        if k == self.select_idx then
            ele.select:SetActive(true)
            ele.select2:SetActive(true)
        else
            ele.select:SetActive(false)
            ele.select2:SetActive(false)
        end
    end

    if self.select_idx >= 1 then
        elemsBinder.disableBtn:SetActive(false)
        elemsBinder.startBtn:SetActive(true)
    else
        elemsBinder.disableBtn:SetActive(true)
        elemsBinder.startBtn:SetActive(false)
    end

end

function M:SetActive(flag)

    if flag == true and  self.is_active == false then
        if self.select_idx == 0 then
            CommonHelper.GameFlowLog("study_academy_practise_unchosen")
        end
    end
    self.go:SetActive(flag)
    self.is_active = flag
end

function M:StopCountDownTimer()
    
    if self.countDownTimer then
        self.countDownTimer:Stop()
        self.countDownTimer = nil
    end
end

function M:Destroy()
    if self.displayTable then
        self.displayTable:Clear()
        self.displayTable = nil
    end
    self.bannerCmp:Destroy()
    self:StopCountDownTimer()
end


function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    elemsBinder.testInfo.text = i18NStr.ai_study_academy_guide_5_3_2
    elemsBinder.innerTitle.text = i18NStr.ai_study_mahjong_learning_title
    
end

return M