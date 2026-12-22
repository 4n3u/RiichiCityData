--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/08/5 14:31:59
    Comment: 
]]
local UIViewBase      = require "Modules/UIView/UIViewBase"
local UIListView      = require "UIView/Common/UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M               = class(UIViewBase)

local tab_clolors = {
    [1] = Color.New(125 /255,52 / 255,26/ 255,1),
    [2] = Color.New(230 / 255,215 / 255,195 / 255,1)
}


local myColor = Color.New(255 / 255,234 / 255,128 / 255,1)
local otherColor = Color.New(206 / 255,217 / 255,211 / 255,1)

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.rank_list_view       = UIListView.new(uiElemsBinder.rankList, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.playerModel          = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.sushiGameModel       = GameModules.ModelMgr:GetModel(EModelType.SuShiGameModel)
    self.tabs                 = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.my_user_id           = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.is_all_req           = false
    self.activityId           = nil
end

function M:OnShow(activityId)
    self.activityId = activityId
    self:RefreshbaseInfo()
    self.sushiGameModel:gameCanteenRank(self.activityId)
    CommonHelper.GameFlowLog("activity_gh_cpm_game_rank_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.gameCanteenRank, self.OnGameCanteenRank)
    Event.AddSelfListener(self,NetEvt.gameCanteenRankAll,self.OnGameCanteenRankAll)    
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClickClose()
    CommonHelper.GameFlowLog("activity_gh_cpm_game_rank_close")
    self:Close()
end

function M:OnClose()

end

function M:RefreshbaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local skin_id = self.playerModel:GetUseSkinID()
    local role_id = self.playerModel:GetCurRoleID()
    local model = self.playerModel:GetUseModel()
    local nick_name = self.playerModel:GetNickName()
    local frame_id = user_base_data.profileFrameID
    uiElemsBinder.myHead.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    uiElemsBinder.myName.text = nick_name or ""
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.myAvatar)
end

function M:OnTabChange(idx,pre_idx)
    if idx == 2 and self.is_all_req == false then
        self.sushiGameModel:gameCanteenRankAll(self.activityId)
    end

    if idx == 1 then
        self:OnGameCanteenRank()
    else
        self:OnGameCanteenRankAll()
    end
end

function M:OnInitRankItem(itemGo)
    local itemInfo = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    itemInfo.elemsBinder = elemsBinder
    itemInfo.itemGo = itemGo
    UITools.AddSelfClickHandleSafe(self, elemsBinder.go, self.OnClickItemGo, itemInfo)
    return itemInfo
end

function M:OnUpdateRankItem(item_info, data, index)
    local elemsBinder = item_info.elemsBinder
    local rank =  data.rank >= 4 and data.rank or ""
    local nickname = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank, data)
    elemsBinder.name.text  = nickname
    elemsBinder.score.text =  data.score
    elemsBinder.no1:SetActive(data.rank == 1)
    elemsBinder.no2:SetActive(data.rank == 2)
    elemsBinder.no3:SetActive(data.rank == 3)

    if self.my_user_id == data.userId then
        elemsBinder.num.color = myColor
        elemsBinder.score.color = myColor
        elemsBinder.name.color = myColor
    else
        elemsBinder.num.color = otherColor
        elemsBinder.score.color = otherColor
        elemsBinder.name.color = otherColor
    end
    elemsBinder.num.text = rank
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnGameCanteenRank(data,req_data)

    local rank_data = self.sushiGameModel:GetRankData()
    if rank_data == nil then
        return
    end
    self.rank_list_view:UpdateListData(rank_data.friendList)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.myScore.text = rank_data.score
    local rate_t = string.format("<color=#d96c00>%s</color>",rank_data.beyondRatio.."%")
    uiElemsBinder.myDesc.text = string.format(i18NStr.act_gh_cook_over_02,rate_t)
end

function M:OnGameCanteenRankAll(data,req_data)
    local rank_data = self.sushiGameModel:GetRankAllData()
    if rank_data == nil then
        return
    end
    self.rank_list_view:UpdateListData(rank_data)
end

function M:OnClickItemGo(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userId)
end

--界面销毁
function M:OnDestroy()
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.myTitle.text = i18NStr.act_gh_cook_rank_02
    self.tabs:UpdateName({i18NStr.act_gh_cook_rank_03,i18NStr.act_gh_cook_rank_04})
end

return M