--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2026/08/07 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local function get_time_str(timestamp)
    return os.date("%m.%d %H:%M", timestamp)
end
function M:ctor()
    
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.clubModel = GameModules.ModelMgr:GetModel(EModelType.ClubModel)
    self.activity_data = nil
    self.awardEle = CommonHelper.GetUIElemBinder(uiElemsBinder.awardTip)
    self.award_eles = {}
    for k,go in pairs(uiElemsBinder.awards or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        table.insert(self.award_eles,ele)
    end
    self.rec_time = 0
end


function M:OnShow(activity_data)
    self.activity_data = activity_data
    self:OnActivityList()
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    local awardEle = self.awardEle
    uiElemsBinder.rayCastMask.onPointEvent = function()
        if awardEle.go.activeSelf  then
            awardEle.go:SetActive(false)
        end
    end
    --物体goods
    for idx,ele in pairs(self.award_eles or {}) do
        UITools.AddSelfClickHandle(self,ele.go,self.OnClickGoods,idx)
    end
    Event.AddSelfListener(self, NetEvt.clubChallengeReceiveAward, self.OnClubChallengeReceiveAward)
    Event.AddSelfListener(self, NetEvt.activityList, self.OnActivityList)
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


function M:OnClickGoods(go,idx)
    if os.time() - self.rec_time <= 1   then
        return
    end
    self.rec_time = os.time()
    local clubChallenge = self.activity_data.clubChallenge[1] or {}
    local progressList =  clubChallenge.progressList or {}
    local award_data = progressList[idx]
    if award_data == nil then
        return 
    end

    --是否可以领取
    local status = award_data.status
    if status == EnumDefine.TaskStatus.Finish then
        local awards = {}
        for _, item in ipairs(award_data.awardList) do
            awards[_] = {itemID = item.itemId, num = item.count, category = item.category}
        end

        local join_info = self.clubModel:GetClubJoinInfo()
        if join_info.clubId ~= 0 then
            self.clubModel:clubChallengeReceiveAward(self.activity_data.activityId,award_data.id,0,awards)
        else
            CommonHelper.ShowTips(i18NStr.error_code_793)
        end
        return
    end

    local award = award_data.awardList[1]
    if award == nil then
        return 
    end

    self.show_award = award.itemId
    local cfg = Configuration.item_config[award.itemId]
    if cfg then
        local awardEle = self.awardEle
        local pos =  go.transform.position
        pos.x = pos.x - 0.1
        awardEle.go.transform.position = pos
        awardEle.go:SetActive(true)
        local elemsBinder = CommonHelper.GetUIElemBinder(awardEle.goodsItem)
        if cfg.type == EnumDefine.ItemType.AvatarFrame then
            if elemsBinder.avatarFrame ~= nil then
                local scale = Vector3.New(0.7,0.7, 0.7)
                CommonHelper.SetAvatarFrame(award.itemId,elemsBinder.avatarFrame.transform,nil,scale)
            end
            elemsBinder.icon.gameObject:SetActive(false)
        else
            elemsBinder.icon.sprite = UIHelper.LoadItemIcon(cfg, 0, self.uiResLoaderCmptCache)
            elemsBinder.icon:SetNativeSize()
        end
        elemsBinder.numTxt.text = award.count
        if cfg.frame == nil or cfg.frame == "" then
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, "common_frame_items")
        else
            elemsBinder.frame.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr(EnumDefine.AtlasName.CommonWidget, cfg.frame)
        end
        elemsBinder.maskFlag:SetActive(status >= EnumDefine.TaskStatus.Received)
    end
end

function M:OnClubChallengeReceiveAward(data,req_data)
    if req_data.awards then
        CommonHelper.ShowReward(req_data.awards)
        self.activityModel:activityList()
    end
end

function M:OnActivityList()
    local uiElemsBinder = self.uiElemsBinder
    local activity_data = self.activityModel:GetAimActivityByType(EnumDefine.ActivityType.ClubAct)
    if activity_data == nil then
        return
    end
    self.activity_data  = activity_data
    local clubChallenge = activity_data.clubChallenge[1] or {}
    local list_data = clubChallenge.progressList  or {}
    uiElemsBinder.progress.text = clubChallenge.totalActivity
    local start_str = get_time_str(activity_data.startTime)
    local end_str = get_time_str(activity_data.endTime)

    local max_time = list_data[#list_data].awardTimes
    local cur_time = clubChallenge.totalActivity
    local prcent = cur_time / max_time
    uiElemsBinder.fill.fillAmount = prcent
    uiElemsBinder.progress.text = math.floor(prcent * 100).."%"

    uiElemsBinder.actTime.text = string.format("%s:%s-%s",i18NStr.sg_activity_rule_002,start_str,end_str)
    for k,ele in ipairs(self.award_eles or {}) do
        local data = list_data[k]
        if data then
            ele.go:SetActive(true)
            -- ele.pointVal.text = data.rate.."%"

            if data.status == EnumDefine.TaskStatus.Received then
                ele.normal:SetActive(false)
                ele.finish:SetActive(false)
                ele.rewarded:SetActive(true)
                ele.redPoint:SetActive(false)
                ele.spark_FX:SetActive(false)
            elseif data.status == EnumDefine.TaskStatus.Finish then
                ele.normal:SetActive(false)
                ele.finish:SetActive(true)
                ele.rewarded:SetActive(false)
                ele.redPoint:SetActive(true)
                ele.spark_FX:SetActive(true)
            else
                ele.normal:SetActive(true)
                ele.finish:SetActive(false)
                ele.rewarded:SetActive(false)
                ele.redPoint:SetActive(false)
                ele.spark_FX:SetActive(false)
            end
        else
            ele.go:SetActive(false)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)    
    uiElemsBinder.pgName.text = i18NStr.act_dal_event_mg_gift
    uiElemsBinder.actDesc.text = i18NStr.Club_Activity1_Tips
    uiElemsBinder.actTime.text = ""
end

return M
