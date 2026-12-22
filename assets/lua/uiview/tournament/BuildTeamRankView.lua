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
local save_rank_score_key = "save_rank_score_key"
local save_rank_score_num_key = "save_rank_score_num_key"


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
    self.my_team_id = nil
    self.my_leader_id = nil
    self.rank_type = nil
    self.limit_num = 0
end

function M:OnShow()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    self:SetSortAcc(cur_enter_build_data.matchInfo)
    self:RefreshMineBaseInfo()
    local matchInfo = cur_enter_build_data.matchInfo
    self.limit_num = matchInfo.ContinuousX
    self.rank_type = matchInfo.RankType

    if self.rank_type == nil then
        matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,true)
    else
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,true,false,self.rank_type,self.limit_num)
    end

end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()

    if self.rank_type == nil then
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,true)
    else
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,true,false,self.rank_type,self.limit_num)
    end

end

function M:SetSortAcc(match_info)
    --设置排序的依据
    local uiElemsBinder = self.uiElemsBinder
    self.rank_type = match_info.RankType or 0
    if self.rank_type == 3 and self.limit_num ~= 0 then
        self.limit_num = match_info.ContinuousX
    end
    local key = ranktype_2_name[self.rank_type]
    if key then
        local rank_name = string.format(i18NStr[key], self.limit_num or 0)
        uiElemsBinder.scoreName.text = rank_name
    else
        uiElemsBinder.scoreName.text = ""
    end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.exportBtn, self.OnClickExport)
    UITools.AddSelfClickHandle(self, uiElemsBinder.sortBtn, self.OnClickSort)
    UITools.AddSelfClickHandle(self, self.myRankEle.detail_btn, self.OnClickDetailMy)
    UITools.AddSelfClickHandle(self, self.myRankEle.go, self.OnClickMyTeamInfo)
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

function M:OnClickSort()
    
    UIHelper.ShowView(UIViewDef.TournamentSort,self.rank_type,1,function(new_sort_idx,new_war_num)
        local key = ranktype_2_name[new_sort_idx]
        local rank_name = string.format(i18NStr[key],new_war_num or 0)
        self.uiElemsBinder.scoreName.text = rank_name
        self.rank_type = new_sort_idx
        if new_sort_idx == 3 then
            self.limit_num = new_war_num
        end
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        self.matchModel:getSelfRank(cur_enter_build_data.classifyID, cur_enter_build_data.matchID,true,false,self.rank_type,self.limit_num)
    end)
end


local score_type_2_name = {
    [1] = "totalScore",  --总计分数
    [2] = "firstSize",   --获得一位分数
    [3] = "latestScore", --连续10场分数
}

function M:UpdateRankSortType()
    local rank_data = self.rank_data
    local name = score_type_2_name[self.score_type]
    local btn_name = i18NStr["TOURNAMENT_RANK_EDIT_"..self.score_type]
    if self.score_type == 3 then
        name = name .. self.limit_num
        if rank_data ~= nil then
            for _, data in ipairs(rank_data) do
                if data[name] == nil then
                    --计算结果
                    local score = 0
                    if data.latestScore ~= nil and data.latestScore[self.limit_num] ~= nil then
                        score = data.latestScore[self.limit_num]
                    end
                    data[name] = score
                end
            end
        end
        btn_name = string.format(i18NStr.TOURNAMENT_RANK_SCORE, self.limit_num)
    end
    self.score_sort_name = name
    self:UpdateRankSort()
    self.uiElemsBinder.change_btn_name.text = btn_name
end

function M:OnClickDetailMy()
    UIHelper.ShowView(UIViewDef.BuildRankDetail,self.my_leader_id,self.my_team_id)
end

function M:OnClickMyTeamInfo()
    local my_info = self.rank_data.selfRankInfo[1]
    if my_info then
        --打开队伍详情
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        UIHelper.ShowView(UIViewDef.BuildTeamers,cur_enter_build_data.classifyID, my_info.userID ,cur_enter_build_data.matchID, my_info.teamID,self.rank_type)
    end
end

function M:OnClickDetail(go, item_info)
    UIHelper.ShowView(UIViewDef.BuildRankDetail, item_info.data.userID,item_info.data.teamID)
end

function M:OnClickTeamInfo(go,item_info)
    local data = item_info.data
    if data == nil then
        return
    end
    --打开队伍详情
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    UIHelper.ShowView(UIViewDef.BuildTeamers,cur_enter_build_data.classifyID, data.userID ,cur_enter_build_data.matchID, data.teamID,self.rank_type)
end

function M:OnInitRankItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.RemoveSelfClickHandle(self, elemsBinder.detail_btn)
    UITools.AddSelfClickHandle(self, elemsBinder.detail_btn, self.OnClickDetail, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.go, self.OnClickTeamInfo, item_info)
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

    log("the data is %s",TableUtil.ToString(data))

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
    elemsBinder.team_name.text = data.teamName 
    elemsBinder.play_count.text = data.roomSize
    --排名依据
    if self.rank_type == 4 or self.rank_type == 2 then
        elemsBinder.total_points.text = data.rankScore
    else
        elemsBinder.total_points.text = data.rankScore / 10
    end
 
end

function M:OnGetSelfRank(rank_data, req_data)
    log("ggg---- %s",TableUtil.ToString(rank_data))
    if not req_data.isTeamMatch then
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
        myRankEle.teamName.text = i18NStr.RANK_NOT_ARRANGE
        myRankEle.rank.text = i18NStr.RANK_UNRANKING
        myRankEle.rankSpr.gameObject:SetActive(false)
       return
    end
    self.my_team_id = selfRankInfo.teamID
    self.my_leader_id = selfRankInfo.userID
    myRankEle.detail_btn:SetActive(true)
    local my_rank = selfRankInfo.rank
    local my_score = 0 
    if self.rank_type == 4 or self.rank_type == 2 then
        my_score = selfRankInfo.rankScore
    else
        my_score = selfRankInfo.rankScore / 10
    end
   
    local my_count = selfRankInfo.roomSize
    if my_rank > 0 then
        if my_rank <= 3 then
            myRankEle.rankSpr.gameObject:SetActive(true)
            myRankEle.rank.text = ""
            myRankEle.rankSpr.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("TournamentRankNew","rank_"..my_rank)
        else
            myRankEle.rank.text = my_rank
            myRankEle.rankSpr.gameObject:SetActive(false)
        end
    else
        myRankEle.rank.text = i18NStr.RANK_UNRANKING
        myRankEle.rankSpr.gameObject:SetActive(false)
    end
    myRankEle.teamName.text = selfRankInfo.teamName
    myRankEle.score.text = my_score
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
    uiElemsBinder.empty_txt.text = i18NStr.RANK_EMPTY_NEW
    uiElemsBinder.exportTxt.text = i18NStr.THE_EXPORT
    self.myRankEle.detail_txt.text =  i18NStr.BUILD_RANK_DETAIL_BTN_TXT
    uiElemsBinder.detailName.text = i18NStr.BUILD_RANK_TAB_5
    uiElemsBinder.playCount.text = i18NStr.BUILD_RANK_TAB_3
    uiElemsBinder.scoreName.text = "连续10战最高分"
    uiElemsBinder.leaderName.text = i18NStr.BUILD_RANK_TAB_6
    uiElemsBinder.teamName.text = i18NStr.BUILD_RANK_TAB_7
    uiElemsBinder.rankName.text = i18NStr.TOURNAMENT_BUILD_TAB_5
end

return M
