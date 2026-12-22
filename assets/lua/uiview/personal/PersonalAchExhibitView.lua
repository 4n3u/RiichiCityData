--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/2/17 14:31:59
    Comment: 
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local AchievementItem = require "UIView/Achievement/AchievementItem"
local M = class(UIViewBase)

function M:ctor()

end

function M:OnInit(viewGo)
    self.achievementModel = GameModules.ModelMgr:GetModel(EModelType.AchievementModel)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID() 
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.user_id = nil
    self.planId = nil --使用的展示方案idx
    self.canvas_list = {}
end

function M:OnShow(userID, is_popup, player_count)
    local uiElemsBinder = self.uiElemsBinder
    self.user_id = userID
    local is_me = self.my_user_id == self.user_id
    uiElemsBinder.editBtn:SetActive(is_me and (not is_popup))
    self.achievementModel:achieveUserInfo(self.user_id)
end

function M:OnRefresh(userID, is_popup, player_count,anonymous_name)
    self.playerModel:userBaseData(userID, EnumDefine.GamePlayType.Rank, player_count)
    self.user_id = userID
    self.achievementModel:achieveUserInfo(self.user_id)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.editBtn, self.OnClickEdit)
    Event.AddSelfListener(self, InternalEvt.achieveUserInfo, self.OnAchieveUserInfo)
    Event.AddSelfListener(self, InternalEvt.achieveSaveBadgeInfo, self.OnAchieveSaveBadgeInfo)
end

function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end


function M:OnClose()
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickEdit()
    UIHelper.ShowView(UIViewDef.AchievementEditor,self.planId)
end


function M:LoadAchievementIcon(id)
    local spr = self.uiResLoaderCmptCache:LoadAchievementIcon(id)
    return spr
end

function M:OnClickAchInfo(data)
    UIHelper.ShowView(UIViewDef.AchievementInfo,data,self.user_id)
end

function M:OnAchieveUserInfo(data,req_data)
    local user_ach_data = self.achievementModel:GetUserAchData(self.user_id)
    if user_ach_data then
        local uiElemsBinder = self.uiElemsBinder
        uiElemsBinder.collectionNum.text = string.format("<color=#ffb238>%s</color>/%s",user_ach_data.finishCnt,user_ach_data.totalCnt)
        uiElemsBinder.rankNum.text = tostring(user_ach_data.rankRatio).."%"
        self.planId = user_ach_data.badgeId
        --生成

        for k,v in pairs(self.canvas_list or {}) do
            v:DestroySelf()
        end
        self.canvas_list = {}
        for _,v in pairs(user_ach_data.achievePosList or {}) do
            local go = FunctionUtil.newObject(uiElemsBinder.achItem,uiElemsBinder.canvasRtf)
            local ach_ins = AchievementItem.new(go,v.achieveId,v.level,1,false,self)
            ach_ins:SetLocalPos(v.xAxis,v.yAxis)
            ach_ins:SetInCanvas(true)
            ach_ins:RefreshSize()
            table.insert(self.canvas_list,ach_ins)
        end
    end
end

function M:OnAchieveSaveBadgeInfo()
    self.achievementModel:achieveUserInfo(self.user_id)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.collectionTxt.text = i18NStr.ACHIEVE_NUMBER_1
    uiElemsBinder.rankTxt.text = i18NStr.ACHIEVE_RANK
end

return M
