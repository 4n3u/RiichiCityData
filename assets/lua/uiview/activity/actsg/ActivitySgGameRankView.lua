--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2023/8/1 10:28:38
    Comment:    
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local UIListView = require "UIView/Common/UIListView"
local MultiToggleComp = require "UIView.Common.MultiToggleComp"
local M = class(UIViewBase)

local tab_clolors = {
    Color.New(254/255, 249/255, 254/255, 1),
    Color.New(177/255, 177/255, 177/255, 1),
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    ---@type SgProwlerModel
    self.sgProwlerModel = GameModules.ModelMgr:GetModel(EModelType.SgProwlerModel)
    self.rank_view = UIListView.new(uiElemsBinder.rankListView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.rank_tabs = MultiToggleComp.new(uiElemsBinder.tabs, 1, tab_clolors, self.OnTabChange, self)
    self.my_user_id = self.playerModel:GetUserID()
    self.select_tab_idx = 1
    self.get_friend_flag = false
    self.get_server_flag = false
    self.activity_id = nil
end

function M:OnShow(activity_id,closeHandler)
    self.activity_id = activity_id or 250001
    self:RefreshbaseInfo()
    self:OnTabChange(1)
    self.closeHandler = closeHandler
    if closeHandler then
        self.isCenterRank = true
    end
    CommonHelper.GameFlowLog("activity_sg_cpm_game_rank_display")
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.sgGameRank, self.OnSgGameRank)
    Event.AddSelfListener(self, NetEvt.sgGameRankAll, self.OnSgGameRankAll)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    if self.closeHandler then
        self.closeHandler()
        self.closeHandler = nil
    end
    self.isCenterRank = nil
end

--界面销毁
function M:OnDestroy()
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
    CommonHelper.GameFlowLog("activity_sg_cpm_game_rank_close")
end

function M:OnTabChange(idx,pre_idx)
    self.select_tab_idx = idx
    if idx == 1 then
        if self.get_friend_flag then
            self.rank_view:UpdateListData(self.friendListData)
        else
            self.sgProwlerModel:sgGameRank(self.activity_id)
            self.get_friend_flag = true
        end
    else
        if self.get_server_flag then
            self.rank_view:UpdateListData(self.allRankListData)
        else
            self.sgProwlerModel:sgGameRankAll(self.activity_id)
            self.get_server_flag = true
        end
    end
end
---------------------------------------------------------------------

function M:RefreshbaseInfo()
    local uiElemsBinder = self.uiElemsBinder
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local skin_id = self.playerModel:GetUseSkinID()
    local role_id = self.playerModel:GetCurRoleID()
    local model = self.playerModel:GetUseModel()
    local nick_name = self.playerModel:GetNickName()
    local frame_id = user_base_data.profileFrameID
    uiElemsBinder.head.sprite = UIHelper.LoadHeadSimple(role_id,skin_id,model, self.uiResLoaderCmptCache)
    --uiElemsBinder.name.text = nick_name or ""
    local playerName = nick_name or ""
    UIHelper.SetCommNameTagShow(uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,user_base_data.userTag,EnumDefine.NameTagLayoutType.Mid)
    CommonHelper.SetAvatarFrame(frame_id,uiElemsBinder.avatar.transform)
end

function M:OnSgGameRank(data,req_data)
    
    local game_rank_data = self.sgProwlerModel:GetGameRankData()
    if game_rank_data == nil then
        return 
    end
    local uiElemsBinder = self.uiElemsBinder
    if self.isCenterRank then
        local score,time,scoreValue = self.sgProwlerModel:GetCurRankNum()
        uiElemsBinder.time.text = time
        uiElemsBinder.score.text = score
        if scoreValue >= game_rank_data.score then
            uiElemsBinder.rank.text = string.format(i18NStr.sg_activity_text_outranked,game_rank_data.beyondRatio.."%")
        else
            uiElemsBinder.rank.text = ""
        end
    else
        uiElemsBinder.score.text = game_rank_data.score
        uiElemsBinder.time.text = self.sgProwlerModel:GetGameTimeCount(game_rank_data.costTime)
        uiElemsBinder.rank.text = string.format(i18NStr.sg_activity_text_outranked,game_rank_data.beyondRatio.."%")
    end

    self.friendListData = game_rank_data.friendList
    self.rank_view:UpdateListData(game_rank_data.friendList)
end

function M:OnSgGameRankAll(data,req_data)

    local server_rank_data = self.sgProwlerModel:GetServerRankData()
    if server_rank_data == nil then
        return
    end
    self.allRankListData = server_rank_data
    self.rank_view:UpdateListData(server_rank_data)
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    return item_info
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local color_format = "%s"
    if data.userId == self.my_user_id then
        color_format = "<color=#B54BA2>%s</color>"
    end
    local show_nick_name = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Friend,data)
    --elemsBinder.name.text = string.format(color_format,show_nick_name)
    local playerName = string.format(color_format,show_nick_name)
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Mid)
    elemsBinder.time.text = string.format(color_format,self.sgProwlerModel:GetGameTimeCount(data.costTime or 0))
    elemsBinder.score.text = data.score
    elemsBinder.icon1:SetActive(data.rank == 1)
    elemsBinder.icon2:SetActive(data.rank == 2)
    elemsBinder.icon3:SetActive(data.rank == 3)
    elemsBinder.bg1:SetActive(data.rank == 1)
    elemsBinder.bg2:SetActive(data.rank == 2 or data.rank == 3)
    elemsBinder.bg3:SetActive(data.rank >= 4)
    local rank = data.rank >= 4 and data.rank or ""
    elemsBinder.rankTxt.text = string.format(color_format,rank)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.title.text = i18NStr.sg_activity_text_rank
    uiElemsBinder.nameScoreTxt.text = i18NStr.sg_activity_text_my_score
    self.rank_tabs:UpdateName({i18NStr.sg_activity_btn_friend_rank,i18NStr.sg_activity_btn_global_rank})
end

return M
