local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local M = class(BaseCmp)
local AttrType = nil

local JobCfg = {
    [20001] = {
        name = "act_xmas2023_game_work_btn_20001",
        id = 20001,
        icon = "work_001"
    },
    [20002] = {
        name = "act_xmas2023_game_work_btn_20002",
        id = 20002,
        icon = "work_002"
    },
    [20003] = {
        name = "act_xmas2023_game_work_btn_20003",
        id = 20003,
        icon = "work_003"
    },
    [20004] = {
        name = "act_xmas2023_game_work_btn_20004",
        id = 20004,
        icon = "work_004"
    },
    [20005] = {
        name = "act_xmas2023_game_work_btn_20005",
        id = 20005,
        icon = "work_005"
    }
}

--求职
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    AttrType = parent:GetAttrType()
    self.cur_job = nil 
    self.job_eles = {}
    self.datas = nil
    self:InitEvent()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    for idx,go in pairs(elemsBinder.jobs or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.applyTxt.text = i18NStr.act_xmas2023_game_work_btn_006
        ele.ownTxt.text = i18NStr.act_xmas2023_game_work_tips_002
        table.insert(self.job_eles,ele)
        UITools.AddSelfClickHandle(self,ele.applyBtn,self.OnClickApply,idx) 
    end
end

function M:Init(datas)
    self.super.Init(self)
    self.datas = datas 
    self:Refresh()
end

function M:Refresh()
    if self.datas == nil then
        return
    end
    --当前的职位
    local cur_job_id = self.parent:GetCurJobId()
    for idx,ele in pairs(self.job_eles or {}) do
        local data = self.datas[idx]
        if data then
            ele.go:SetActive(true)
            if cur_job_id == data.jobId then 
                ele.applyBtn:SetActive(false)
                ele.ownNode:SetActive(true)
                ele.bg:GetComponent("Image").sprite = self.parent:LoadSprite("MiniGameSimulatedBusiness","common_frame_bg_green")
            else
                ele.applyBtn:SetActive(true)
                ele.ownNode:SetActive(false)
                ele.bg:GetComponent("Image").sprite = self.parent:LoadSprite("MiniGameSimulatedBusiness","common_frame_bg")
            end
            local cfg = JobCfg[data.jobId]
            if cfg then
                ele.name.text = i18NStr[cfg.name]
                ele.icon.sprite = self.parent:LoadSimulatedIcon(cfg.icon)
                ele.icon:SetNativeSize()
            end
            ele.costTxt.text = string.format(i18NStr.act_xmas2023_game_work_tips_001,data.salary)
        else
            ele.go:SetActive(false)
        end
    end
    self:RefreshTimes()
end

function M:RefreshTimes()
    local max_count = self.parent:GetMaxApplyJobTimes()
    local left_count = self.parent:GetLessApplyJobTimes()
    self.elemsBinder.usageCount.text = string.format("%s/%s",left_count,max_count)
end

--应聘
function M:OnClickApply(go,idx)
    local can_apply = self.parent:GetLessApplyJobTimes() > 0 
    if not can_apply then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_work_tips_005)
        return 
    end
    local data = self.datas[idx]
    if data == nil then
        return
    end
    self.parent:DoJobCtrl(data.jobId)
end

function M:UpdateLanguage()


end

return M