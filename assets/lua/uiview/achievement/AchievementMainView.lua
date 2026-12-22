--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2022/11/1 10:26:33
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local AchType = {
    [1] = {
        type = EnumDefine.AchievementType.RankingRiser,
        key = "ACHIEVE_TITLE_10000"
    } ,
    [2] = {
        type = EnumDefine.AchievementType.MatchConqueror,
        key = "ACHIEVE_TITLE_20000"
    } ,
    [3] = {
        type = EnumDefine.AchievementType.YakuCollector,
        key = "ACHIEVE_TITLE_30000"
    },
    [4] = {
        type = EnumDefine.AchievementType.BusinessMogul,
        key = "ACHIEVE_TITLE_40000"
    },
    [5] = {
        type = EnumDefine.AchievementType.TalesOfTheCity,
        key = "ACHIEVE_TITLE_50000"
    },
    [6] = {
        type = EnumDefine.AchievementType.TeamMemories,
        key = "ACHIEVE_TITLE_60000"
    }
}

function M:ctor()    

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.ele_list = {}
    for k,go in pairs(uiElemsBinder.achievements or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.ele_list,ele)
    end
    ---@type RedTreeModel
    self.redTreeModel = GameModules.ModelMgr:GetModel(EModelType.RedTreeModel)
end

function M:OnShow()
    self.achievementModel:achieveMainPageInfo()
    self:OnAchieveMainPageInfo()
    self:OnUpdateRedPoint()
    local catch_data = self.achievementModel:GetAchSaveData()
    if catch_data then
        self:OnAchieveSaveBadgeInfo()
    else
        self.achievementModel:achieveBadgeInfo()
    end
    CommonHelper.SetTaskViewAction(EnumDefine.TaskAction.ViewAchievement)
    GameModules.ModelMgr:GetModel(EModelType.Task):viewAction(EnumDefine.TaskAction.ViewAchievement)
    self.redTreeModel:TryUpdateTypeRed(RedEnumDefine.RedName.AchievementEnter)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.homeBtn, self.OnClickHome)
    UITools.AddSelfClickHandle(self,uiElemsBinder.editorBtn, self.OnClickEditor)
    UITools.AddSelfClickHandle(self,uiElemsBinder.collectBtn, self.OnClickCollect)
    for idx,go in pairs(uiElemsBinder.achievements or {}) do
        UITools.AddSelfClickHandle(self,go, self.OnClickAchItem,idx)
    end
    Event.AddSelfListener(self, InternalEvt.achieveMainPageInfo, self.OnAchieveMainPageInfo)
    --Event.AddSelfListener(self, InternalEvt.nurturanceRedUpdate, self.OnUpdateRedPoint)
    Event.AddSelfListener(self, InternalEvt.achieveSaveBadgeInfo, self.OnAchieveSaveBadgeInfo)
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
    self:Close()
end

function M:OnClickHome()
    self:Close()
end

function M:OnClickEditor()
    local plan_idx = nil
    local save_data = self.achievementModel:GetAchSaveData()
    if save_data and save_data.infoList then
        for k,v in pairs(save_data.infoList or {}) do
            if v.isUse then
                plan_idx = v.id
                break
            end
        end
    end
    UIHelper.ShowView(UIViewDef.AchievementEditor,plan_idx)
end

function M:OnClickCollect()
    UIHelper.ShowView(UIViewDef.AchievementCollection)
end

function M:OnClickAchItem(_,idx)
    local ach_type = AchType[idx].type
    UIHelper.ShowView(UIViewDef.AchievementContent,ach_type)
end

function M:OnAchieveMainPageInfo(data,req_data)
    local main_data = self.achievementModel:GetMainPageData()
    if main_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    local all_done_count = 0
    local all_count = 0
    for _,item in pairs(main_data.infoList or {}) do
        local ele = self.ele_list[item.type]
        all_done_count = all_done_count + item.finishCnt
        all_count = all_count + item.totalCnt
        local num = math.floor((item.finishCnt / item.totalCnt ) * 100 )
        ele.progressTxt.text = num .."%"
        ele.progress.fillAmount = item.finishCnt / item.totalCnt
    end
    uiElemsBinder.infoTxt.text = string.format("%s <color=#ffb238>%s</color>/%s",i18NStr.ACHIEVE_NUMBER_1,all_done_count,all_count)
end

function M:OnUpdateRedPoint()
--[[    local show_red_list = {}
    local red_point_list = self.playerModel:GetRedMapByType(EnumDefine.NurturanceRedStatus.Achievement)
    for id,show_red in pairs(red_point_list or {}) do
        if show_red then
            --判断是哪一类的
            local cfg = Configuration.achievement_config[id]
            if cfg then
                show_red_list[cfg.type] = true
            end
        end
    end

    for type,ele in pairs(self.ele_list or {}) do
        if show_red_list[type] then
            ele.redPoint:SetActive(true)
        else
            ele.redPoint:SetActive(false)
        end
    end]]
    for type,ele in pairs(self.ele_list or {}) do
        local redPath = CommonHelper.GetRedFullName({RedEnumDefine.RedName.AchievementEnter,type})
        self:RegisterRed(redPath,ele.redPoint)
    end
end

function M:OnAchieveSaveBadgeInfo()

end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.ACHIEVE_TITLE_NAME
    uiElemsBinder.editorTxt.text = i18NStr.ACHIEVE_BAT_001
    uiElemsBinder.collectTxt.text = i18NStr.ACHIEVE_BAT_002
    for idx,ele in pairs(self.ele_list or {}) do
        ele.name.text = i18NStr[AchType[idx].key]
    end
end

return M
