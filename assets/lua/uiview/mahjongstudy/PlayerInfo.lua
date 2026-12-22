local M          = class()
local ResultType = {
    Lost = 0,
    Win  = 1,
    Same = 2
}

function M:ctor(go,uiResLoaderCmptCache,idx,parent)
    self.go                   = go
    self.uiResLoaderCmptCache = uiResLoaderCmptCache
    self.parent               = parent
    self.data                 = nil
    self.elemsBinder          = CommonHelper.GetUIElemBinder(self.go)
    self.is_me                = false
    self.idx                  = idx
    self.items                = {}
    self:InitEvent()
    self:Init()
    self:UpdateLanguage()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
end

function M:Init()
    local elemsBinder = self.elemsBinder    
    for k,go in pairs(elemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        self.items[k] = ele
    end

    UITools.AddSelfClickHandle(self, elemsBinder.head.gameObject, self.OnClickHead)

end

function M:SetData(data,result_type,is_me)
    self.data = data    
    self.is_me = is_me
    local elemsBinder = self.elemsBinder
    local user_info = data.base
    elemsBinder.name.text = user_info.nickname
    elemsBinder.head.sprite = UIHelper.LoadCustomHead(user_info.headID,user_info.roleID, user_info.skinID, user_info.model,self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(user_info.profileFrameID,elemsBinder.avatar)
    elemsBinder.selfNode:SetActive(self.is_me)
    --正确率
    local spr_name = ""
    local bg_name = ""
    if result_type == ResultType.Lost then
        spr_name = "center_lose_icon_lose"
        bg_name = "center_lose_frame"
    elseif result_type == ResultType.Win then
        spr_name = "center_win_icon_win"
        bg_name = "center_win_frame"
    else
        spr_name = "center_tie_01_icon_tie"
        if self.idx == 1 then
            --左边
            bg_name = "center_tie_01_frame"
        else
            --右边
            bg_name = "center_tie_02_frame"
        end
    end

    local spr = LocalizationUtil.GetLanSprite(spr_name, "MahjongStudyContestResult", self.uiResLoaderCmptCache)
    elemsBinder.tag.sprite = spr

    local bg = self.uiResLoaderCmptCache:LoadAtlasSpr("MahjongStudyContestResult",bg_name)
    elemsBinder.bg.sprite = bg

    --标题
    elemsBinder.pointVal.text = data.points
    --分数
    elemsBinder.score.text = data.score

    --正确率 
    local veEle = self.items[1] 
    veEle.percentage.text = (data.accuracy).."%"
    veEle.exceed.text = string.format(i18NStr.ai_study_academy_pk_pk_over, math.floor(data.accuracyRatio).."%")

    --抢答次数
    local qiEle = self.items[2]
    qiEle.percentage.text = data.firstTimes
    qiEle.exceed.text = string.format(i18NStr.ai_study_academy_pk_pk_over,math.floor(data.firstTimesRatio).."%")
    
    --平均用时
    local avgEle = self.items[3]
    if data.avgTime <= 0 then
        avgEle.percentage.text = "--"
    else
        avgEle.percentage.text = data.avgTime.."s"
    end
    avgEle.exceed.text = string.format(i18NStr.ai_study_academy_pk_pk_over,math.floor(data.avgTimeRatio).."%")
end

function M:PlayTagAnim(name)
    local elemsBinder = self.elemsBinder
    elemsBinder.tagAnim:Play("")
    elemsBinder.tagAnim:Play(name)
end

function M:OnClickHead(go)
    
    if self.data == nil then
        return
    end

    if self.data.base == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, self.data.base.userID)
end

function M:PlayWinEff(flag)
    local elemsBinder = self.elemsBinder
    elemsBinder.fXroot:SetActive(flag)
end

function M:SetActive(flag)
    self.go:SetActive(flag)
end

function M:Destroy()
    
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    LocalizationUtil.UpdateUILanguage(elemsBinder)
    local names = {
        i18NStr.ai_study_academy_pk_data_rightpercent,
        i18NStr.ai_study_academy_pk_pk_firstright,
        i18NStr.ai_study_academy_pk_pk_averagetime
    }
    for k,ele in ipairs(self.items or {}) do
        ele.name.text = names[k]
    end
    elemsBinder.pointName.text = i18NStr.ai_study_academy_pk_pk_reward
    elemsBinder.selfTxt.text = i18NStr.ai_study_academy_pk_pk_private
end

return M