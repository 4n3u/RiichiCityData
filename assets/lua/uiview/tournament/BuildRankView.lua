--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/27 20:39:10
    Comment: 自建賽排行
]]
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)
local Json = require "cjson";

local ranktype_2_name = {
    [1] = "TOURNAMENT_RANK_EDIT_1",
    [2] = "TOURNAMENT_RANK_EDIT_2",
    [3] = "TOURNAMENT_RANK_SCORE",
    [4] = "TOURNAMENT_RANK_EDIT_4",
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    local uiElemsBinder = self.uiElemsBinder
    self.rank_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitRankItem, self.OnUpdateRankItem, self)
    self.live_model_rank = GameModules.ModelMgr:GetModel(EModelType.SettingModel):GetLiveModelSettingTakeEffect(EnumDefine.LiveType.Rank)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.myRankEle = CommonHelper.GetUIElemBinder(uiElemsBinder.myRank)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.rank_type = nil
end

function M:OnShow()
    self.limit_num = 10
    --升序、降序
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    ---@type MatchModel
    self.matchModel = matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    self:SetSortAcc(cur_enter_build_data.matchInfo)


    if self.rank_type == nil then
        matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,false)
    else
        matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,false,false,self.rank_type,self.limit_num)
    end
    self:RefreshMineBaseInfo()
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    if self.rank_type == nil then
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,false)
    else
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,false,false,self.rank_type,self.limit_num)
    end
end

function M:SetSortAcc(match_info)
    local uiElemsBinder = self.uiElemsBinder
    self.rank_type = match_info.RankType or 0
    if self.rank_type == 3 and self.limit_num ~= 0 then
        self.limit_num = match_info.ContinuousX
    end

    local key = ranktype_2_name[self.rank_type]
    if key then
        local rank_name = string.format(i18NStr[key],self.limit_num or 0)
        uiElemsBinder.wayName.text = rank_name
    else
        uiElemsBinder.wayName.text = ""
    end
 

end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exportBtn, self.OnClickExport)
    UITools.AddSelfClickHandle(self, self.myRankEle.detail_btn, self.OnClickDetailMy)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sortBtn, self.OnClickSortWay)
    Event.AddSelfListener(self, NetEvt.getSelfRank, self.OnGetSelfRank)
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

function M:OnClickExport()
    UIHelper.ShowView(UIViewDef.ExportTable,self.limit_num)
end

function M:OnClickDetailMy()
    UIHelper.ShowView(UIViewDef.BuildRankDetail,self.my_user_id,self.rank_data and self.rank_data.selfRankInfo[1].teamID,true)
end

function M:OnClickSortWay()
  
    UIHelper.ShowView(UIViewDef.TournamentSort,self.rank_type,self.limit_num,function(new_sort_idx,new_war_num)
        local key = ranktype_2_name[new_sort_idx]
        local rank_name = string.format(i18NStr[key],new_war_num or 0)
        self.uiElemsBinder.wayName.text = rank_name
        if new_sort_idx == 3 then
            self.limit_num = new_war_num
        end
        self.rank_type = new_sort_idx  
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,false,false,self.rank_type,self.limit_num)
    end)
end

function M:OnClickDetail(go, item_info)
    UIHelper.ShowView(UIViewDef.BuildRankDetail, item_info.data.userID ,item_info.data.teamID,true)
end

function M:OnClickRoleInfo(go,item_info)
    local data = item_info.data
    if data == nil then
        return 
    end
    local userId = data.userID
    UIHelper.ShowView(UIViewDef.PersonalPopup, userId)
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.detail_btn)
    UITools.AddSelfClickHandle(self, elemsBinder.detail_btn, self.OnClickDetail, item_info)
    UITools.RemoveSelfClickHandle(self, elemsBinder.head)
    UITools.AddSelfClickHandle(self, elemsBinder.head, self.OnClickRoleInfo, item_info)

    elemsBinder.detail_txt.text = i18NStr.BUILD_RANK_DETAIL_BTN_TXT
    return item_info
end

function M:OnUpdateRankItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    if data_idx % 2 == 0 then
        elemsBinder.bg:SetActive(true)
    else
        elemsBinder.bg:SetActive(false)
    end

    if data_idx <= 3 then
        elemsBinder.rank_txt.text = ""
        elemsBinder.rankSpr.gameObject:SetActive(true)
        elemsBinder.rankSpr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRankNew","rank_"..data_idx)
    else
        elemsBinder.rankSpr.gameObject:SetActive(false)
        elemsBinder.rank_txt.text = data_idx
    end
    local playerName
    if self.live_model_rank and data.userID ~= self.my_user_id then
        playerName = string.format("%s%s",i18NStr.REPLAY_VIEW_HIDE_NAME,data_idx)
    else
        playerName = data.nickname
    end
    elemsBinder.name_txt.text = playerName
    UIHelper.SetCommNameTagShow(elemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
   
    if data.roleID and data.roleID ~= 0 then
        --设置头像
      
        elemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache);
    end
    if data.profileFrameId then
        --设置头像框
        CommonHelper.SetAvatarFrame(data.profileFrameId,elemsBinder.frame.transform)
    end
    elemsBinder.bg2:SetActive(data.userID == self.my_user_id)
    elemsBinder.play_count.text = data.roomSize
    --排名依据
    -- (获得一位，祝仪，不需要/10)
    if self.rank_type == 4 or self.rank_type == 2 then
        elemsBinder.total_points.text = data.rankScore
    else
        elemsBinder.total_points.text = data.rankScore / 10
    end
end

function M:OnGetSelfRank(rank_data, req_data)
    if req_data.isTeamMatch then
        return
    end
    local uiElemsBinder = self.uiElemsBinder
    self.rank_data = rank_data
    if #rank_data.rankList > 0 then
        uiElemsBinder.empty_node:SetActive(false)
        uiElemsBinder.notEmptyBg:SetActive(true)
    else
        uiElemsBinder.empty_node:SetActive(true)
        uiElemsBinder.notEmptyBg:SetActive(false)
    end
    self.rank_list_view:UpdateListData(rank_data.rankList)
    self:RefreshMineRank(rank_data.selfRankInfo[1])
end

function M:RefreshMineRank(selfRankInfo)
    local myRankEle = self.myRankEle
    if selfRankInfo == nil then
        myRankEle.detail_btn:SetActive(false)
        myRankEle.rank.text = i18NStr.RANK_UNRANKING
        myRankEle.rankSpr.gameObject:SetActive(false)
        return
    end
    myRankEle.detail_btn:SetActive(true)
    local my_rank = selfRankInfo.rank
    local my_score = selfRankInfo.rankScore
    local my_count = selfRankInfo.roomSize
    if my_rank <= 3 then
        myRankEle.rankSpr.gameObject:SetActive(true)
        myRankEle.rank.text = ""
        myRankEle.rankSpr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRankNew","rank_"..my_rank)
    else
        myRankEle.rank.text = my_rank
        myRankEle.rankSpr.gameObject:SetActive(false)
    end
    if self.rank_type == 4 or self.rank_type == 2 then
        myRankEle.score.text = my_score 
    else
        myRankEle.score.text = my_score / 10
    end
  
    myRankEle.playCount.text = my_count
end

function M:RefreshMineBaseInfo()
    local myRankEle = self.myRankEle
    local nick_name = self.playerModel:GetNickName()
    local user_base_data = self.playerModel:GetHomeUserBaseData(4)
    local role_id = self.playerModel:GetHallRoleID()
    local skin_id = self.playerModel:GetHallSkinID()
    local model = self.playerModel:GetHallModel()
    local headid = self.playerModel:GetUserHeadID()
    myRankEle.name.text = nick_name
    UIHelper.SetCommNameTagShow(myRankEle.commNameShow,self.uiResLoaderCmptCache,nick_name,user_base_data.userTag,EnumDefine.NameTagLayoutType.Left)
    myRankEle.headImg.sprite = UIHelper.LoadCustomHead(headid,role_id,skin_id,model, self.uiResLoaderCmptCache)
    CommonHelper.SetAvatarFrame(user_base_data.profileFrameID,myRankEle.frame.transform)
end

function M:UpdateLanguage()

    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.rankName.text = i18NStr.TOURNAMENT_BUILD_TAB_5
    uiElemsBinder.playerName.text = i18NStr.BUILD_RANK_TAB_2
    uiElemsBinder.playCount.text = i18NStr.BUILD_RANK_TAB_3
    uiElemsBinder.detailName.text = i18NStr.BUILD_RANK_TAB_5

    uiElemsBinder.empty_txt.text = i18NStr.RANK_EMPTY_NEW
    uiElemsBinder.exportTxt.text = i18NStr.THE_EXPORT
    self.myRankEle.detail_txt.text =  i18NStr.BUILD_RANK_DETAIL_BTN_TXT
end

return M
