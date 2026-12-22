--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/6/15 12:28:05
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local role_infos = {
    [10013] = {roleId = 10013,skinId = 1001303,index = 1},
    [10014] = {roleId = 10014,skinId = 1001402,index = 2},
    [10015] = {roleId = 10015,skinId = 1001502,index = 3},
    [10009] = {roleId = 10009,skinId = 1000904,index = 4}, 
}

function M:ctor()

end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.activityModel = GameModules.ModelMgr:GetModel(EModelType.Activity)
    self.summerLiveModel = GameModules.ModelMgr:GetModel(EModelType.SummerLiveModel)
    self.rewards = {}
end

function M:OnShow(activity_data,no_1)
    self.activity_data = activity_data
    self.summerLiveModel:receiveEndAward(self.activity_data.activityId)
    self.no_1 = no_1
    self:RefreshWinInfo()
end

function M:RefreshWinInfo()
    local uiElemsBinder = self.uiElemsBinder
    local live_id = self.no_1.id
    uiElemsBinder.sayContent.text = string.format(i18NStr.STAR_LIVE_WIN,i18NStr["role_name_"..live_id],i18NStr["role_name_"..live_id]) 
    local lang = "jp"
    local lang_type = LocalizationUtil.GetLanguage()
    if lang_type == LanguageType.Korean then
        lang = "ko"
    elseif lang_type == LanguageType.ChineseSimplified then
        lang = "chs"
    elseif lang_type ==  LanguageType.English then
        lang = "en"
    elseif lang_type == LanguageType.ChineseTraditional then
        lang = "cn"
    end

    local sp_name = string.format("name_%s_%s",live_id,lang)
    uiElemsBinder.roleName.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("ActivitySummerLiveChampion" , sp_name)
    uiElemsBinder.roleName:SetNativeSize()
    local live = role_infos[live_id]
    uiElemsBinder.role_posts[live.index]:SetActive(true)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self,uiElemsBinder.recBtn,self.OnClickRec)
    Event.AddSelfListener(self, InternalEvt.receiveEndAward, self.receiveEndAward)
    for k,v in pairs(uiElemsBinder.reward_list) do
        UITools.AddSelfClickHandle(self,v,self.OnClickItem,k)
    end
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

function M:OnClickRec()
    if #self.rewards > 0 then
        local awards = {}
        for _, award_data in ipairs(self.rewards) do
            awards[_] = {itemID = award_data.itemId, num = award_data.count, category = award_data.category}
        end
        CommonHelper.ShowReward(awards,function()
           self:Close() 
        end)
    else
        self:Close()
    end
end

function M:receiveEndAward(data,req_data)
    self.rewards = data
    local uiElemsBinder = self.uiElemsBinder
    for k,v in pairs(uiElemsBinder.reward_list) do
        if k  > #self.rewards then
            v:SetActive(false)
        else
            local reward_data = self.rewards[k]
            v:SetActive(true)
            local item_cfg = Configuration.item_config[reward_data.itemId]

            local ele = CommonHelper.GetUIElemBinder(v)
    
            if item_cfg.type == EnumDefine.ItemType.AvatarFrame then
                ele.icon.gameObject:SetActive(false)
                ele.avatarFrame:SetActive(true)
                CommonHelper.SetAvatarFrame(reward_data.itemId,ele.avatarFrame.transform)
            else
                ele.icon.gameObject:SetActive(true)
                ele.avatarFrame:SetActive(false)
                ele.icon.sprite = self.uiResLoaderCmptCache:LoadItem(item_cfg.icon)
            end

            ele.numTxt.text = reward_data.count
            ele.itemName.text = i18NStr["item_name_"..reward_data.itemId]
        end
    end
    self.activityModel:activityList()
end

function M:OnClickItem(go,k)
    if #self.rewards > 0 then
        local data = self.rewards[k]
        local id = data.itemId
        local num = data.count
        UIHelper.ShowView(UIViewDef.ItemTips, {itemID = id, num = num == nil and 1 or num}, go.transform.position)
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.recTxt.text = i18NStr.SUMMER_REC_NOW
end

return M
