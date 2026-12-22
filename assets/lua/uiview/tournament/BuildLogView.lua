--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/27 20:38:05
    Comment: 自建賽牌譜
]]
local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local SimpleListView = require "UIView.Common.SimpleListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local log_item_name_select_color = Color.New(1, 1, 1, 1)
local log_item_name_unselect_color = Color.New(179 / 255, 190 / 255, 1, 1)
local log_item_score_select_color = Color.New(66 / 255, 159 / 255, 1, 1)
local log_item_score_unselect_color = Color.New(67 / 255, 97 / 255, 194 / 255, 1)
local log_item_yiman_txt_color = Color.New(1, 249 / 255, 77 / 255, 1)
local cache_vec2 = Vector2.New(0, 0)

local rank_to_icon = {
    "log_mingci_1",
    "log_mingci_2",
    "log_mingci_3",
    "log_mingci_4"
}

function M:ctor()
    self.IsDestoryOnClose = false
end

function M:OnInit(viewGo)
    local uiElemsBinder = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.log_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitLogItem, self.OnUpdateLogItem, self)
    self.log_list_view:SetItemSizeFun(self.OnSetItemSize)
    self.log_list_view:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)
    self.show_aim = true
    self.timerTable = nil
end

function M:OnShow()
    --
    self.timerTable = TimerTable.new()
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    self.matchModel = matchModel
    local cur_enter_build_data = matchModel:GetCurBuildData()
    local matchInfo = cur_enter_build_data.matchInfo
    local replayModel = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.replayModel = replayModel
    local params = {
        startTime  = 0,
        endTime    = 0,
        gamePlay   = EnumDefine.GamePlayType.Match,
        classifyID = cur_enter_build_data.classifyID,
        skip       = 0,
        limit      = 20,
        isSelf     = true,
        classType  = EnumDefine.GamePlayType.Match,
    }
    replayModel:readPaiPuList(params)
    self.my_user_id = GameModules.ModelMgr:GetModel(EModelType.Login):GetUserID()
    self.isAmind = cur_enter_build_data.isAdmin or cur_enter_build_data.ownerID == self.my_user_id
end

function M:OnRefresh()
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    local matchInfo = cur_enter_build_data.matchInfo
    local params = {
        startTime  = 0,
        endTime    = 0,
        gamePlay   = EnumDefine.GamePlayType.Match,
        classifyID = cur_enter_build_data.classifyID,
        skip       = 0,
        limit      = 20,
        isSelf     = true,
        classType  = EnumDefine.GamePlayType.Match,
    }
    self.replayModel:readPaiPuList(params)
    self.isAmind = cur_enter_build_data.isAdmin or cur_enter_build_data.ownerID == self.my_user_id
end

--订阅事件
function M:OnInitEvent()

    Event.AddSelfListener(self, NetEvt.readPaiPuList, self.OnReadPaiPuList)
    Event.AddSelfListener(self, NetEvt.collectPaiPu, self.OnCollectPaiPu)
    Event.AddSelfListener(self, NetEvt.updateCollectInfo, self.OnUpdateCollectInfo)
    Event.AddSelfListener(self, NetEvt.clearSelfPaiPu, self.OnClearSelfPaiPu)
    Event.AddSelfListener(self, InternalEvt.replay_analyze_enter, self.OnReplayAnalyzeEnter)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()

    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

--界面销毁
function M:OnDestroy()
end

function M:OnSetItemSize(item_data, data, data_idx)
    if data.isCollect then
        item_data.cachedItemSize = 290
    else
        item_data.cachedItemSize = 225
    end
end

function M:OnDragLoad()
    --判断是否还有消息未请求完成
    local gamePlay = EnumDefine.GamePlayType.Match
    if not self.replayModel:IsLoadPaiPuOver(gamePlay) then
        local paipu_list_data = self.replayModel:GetPaiPuListData(gamePlay)
        local cur_enter_build_data = self.matchModel:GetCurBuildData()
        local params = {
            startTime  = 0,
            endTime    = 0,
            gamePlay   = gamePlay,
            classifyID = cur_enter_build_data.classifyID,
            skip       = #paipu_list_data,
            limit      = 20,
            classType  = gamePlay,
            isSelf     = true,
        }
        self.replayModel:readPaiPuList(params)
    end
    self.uiElemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    local gamePlay = EnumDefine.GamePlayType.Match
    if not self.replayModel:IsLoadPaiPuOver(gamePlay) then
        self.uiElemsBinder.dropRefresh:SetActive(true)
    end
end

function M:OnInitLogItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandleSafe(self, elemsBinder.collect_btn, self.OnClickCollectBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.collect_select, self.OnClickUnCollectBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.share_btn, self.OnClickShareBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.check_btn, self.OnClickCheckBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.write_btn, self.OnClickWriteBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.deleteBtn, self.OnClickDeleteBtn, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.revertBtn, self.OnClickRevertBtn, item_info)
    UITools.AddSelfClickHandleSafe(self, elemsBinder.ai_btn, self.OnClickAIBtn, item_info)
    return item_info
end

function M:OnUpdateLogItem(item_info, data, data_idx)
    item_info.data = data
    item_info.data_idx = data_idx
    local elemsBinder = item_info.elemsBinder
    local isExistYiMan = false
    elemsBinder.time_txt.text = DateUtil.FormatServerTime(data.endTime)
    local game_name = CommonHelper.GetGameName(data)   
    if data.playerCount == 2 then
         game_name = string.format("%s-%s",i18NStr.MATCHING_VIEW_PLYAER_2,i18NStr.FRIEND_ROOM_CREATE_CHINITSU)
    end     

    if data_idx <= 5 and self.show_aim then
        elemsBinder.animator.enabled = true
        elemsBinder.animator:Update(-0.01 * data_idx)
    else
        elemsBinder.animator:Update(1)
        elemsBinder.animator.enabled = false
    end
    
    elemsBinder.stage_txt.text = game_name

    for _, player_data in ipairs(data.players) do
        local go = elemsBinder.nodes[_]
        go:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(go)
        if player_data.userId == self.my_user_id then
            ele.myNode:SetActive(true)
            ele.ohterNode:SetActive(false)
        else
            ele.myNode:SetActive(false)
            ele.ohterNode:SetActive(true)
        end
        ele.rank.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LogNew", rank_to_icon[_])
        for i = 1,2 do
            ele.names[i].text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Log,player_data)
            ele.scores[i].text = player_data.points
            UIHelper.SetCommNameTagShow(ele.namesGo[i],self.uiResLoaderCmptCache,CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Log,player_data),player_data.userTag,1)
        end

        isExistYiMan = isExistYiMan or player_data.isExistYiMan
    end
    for i = #data.players + 1, 4 do
        elemsBinder.nodes[i]:SetActive(false)
    end

    if data.isCollect then
        elemsBinder.remark_bg:SetActive(true)
        elemsBinder.remark_txt.text = data.remark
        elemsBinder.collect_btn:SetActive(false)
        elemsBinder.collect_select:SetActive(true)
    else
        elemsBinder.remark_bg:SetActive(false)
        elemsBinder.collect_btn:SetActive(true)
        elemsBinder.collect_select:SetActive(false)
    end
    elemsBinder.check_txt.text = i18NStr.LOG_CHECK_BTN
    elemsBinder.yiMan:SetActive(isExistYiMan)
    elemsBinder.terminal:SetActive(data.isMiddlePause)
    elemsBinder.yiManTxt.text = i18NStr.BUILD_LOG_YIMAN
    elemsBinder.terminalTxt.text = i18NStr.BUILD_LOG_TERMINATE
    elemsBinder.alphaNode.enabled = data.isClear
    elemsBinder.deleteBtn:SetActive(not data.isClear and self.isAmind)
    elemsBinder.revertBtn:SetActive(data.isClear and self.isAmind)
    local isShowAIBtn = self:IsShowAIBtn(data)
    elemsBinder.ai_btn:SetActive(isShowAIBtn)
end


function M:IsShowAIBtn(data)
    local isShowAILogBtn = false
    if data.isCanAiAnalysis then
        isShowAILogBtn = true
    end
    return isShowAILogBtn
end

function M:OnClickCollectBtn(go, item_info)
    
    UIHelper.ShowView(UIViewDef.CollectLog, item_info.data.paiPuId)
    --self.replayModel:collectPaiPu(item_info.data.paiPuId, true)
end

function M:OnClickUnCollectBtn(go, item_info)
    --self.replayModel:collectPaiPu(item_info.data.paiPuId, true)
    UIHelper.ShowView(UIViewDef.CancleCollectLog, item_info.data.paiPuId)
end

function M:OnClickShareBtn(go, item_info)
    UIHelper.ShowView(UIViewDef.ShareLog, item_info.data.paiPuId, item_info.data.paiPuNotId)
end

function M:OnClickCheckBtn(go, item_info,analyzeUserId)
    self.replayModel:getRoomData(false, item_info.data.paiPuId,nil,analyzeUserId)
    self.replayModel:SetViewPaiPuData(item_info.data)
end

function M:OnClickWriteBtn(go, item_info)
    --修改牌谱备注
    local id = item_info.data.paiPuId
    if id == nil or id == "" then
        id = item_info.data.paiPuNotId
    end
    UIHelper.ShowView(UIViewDef.CollectLog, id, true)
end

function M:OnClickDeleteBtn(go, item_info)
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:clearSelfPaiPu(item_info.data.roomID, cur_enter_build_data.matchID, true, item_info.data.paiPuId)
end

function M:OnClickRevertBtn(go, item_info)
    local cur_enter_build_data = self.matchModel:GetCurBuildData()
    self.matchModel:clearSelfPaiPu(item_info.data.roomID, cur_enter_build_data.matchID, false, item_info.data.paiPuId)
end

function M:OnClickAIBtn(go, item_info)
    self.aichange_log_info = TableUtil.CloneTable(item_info.data)
    self.cache_log_info = TableUtil.CloneTable(item_info)
    self.replayModel:SetCacheLogInfo(self.cache_log_info)
    UIHelper.ShowView(UIViewDef.AILogCheck, item_info.data.roomID)
end

function M:OnReplayAnalyzeEnter(analyzeUserId)
    --进入牌桌
    if self.cache_log_info and analyzeUserId then
        self:OnClickCheckBtn(nil,self.cache_log_info,analyzeUserId)
    end
end

function M:OnReadPaiPuList(data, req_data)
    local paipu_list_data = self.replayModel:GetPaiPuListData(EnumDefine.GamePlayType.Match)
    self.paipu_list_data = paipu_list_data
    self.log_list_view:UpdateListData(paipu_list_data)

    if self.show_aim then
        self.timerTable:Append(function()
            self.show_aim = false
            self.log_list_view:ReloadDatas()
        end,0.5,1)
    end

    self.uiElemsBinder.empty_node:SetActive(#self.paipu_list_data <= 0)
end

function M:OnGetRoomData(data, req_data)
    -- local replayModel = self.replayModel
    -- if req_data.isObserve then
    --     --观战
    --     --logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    -- else
    --     --牌谱
    --     replayModel:SetIsWatching(false)
    --     local cur_room_data = replayModel:GetCurRoomData()
    --     cur_room_data.options.viewDef = UIViewDef.TournamentBuild
    --     cur_room_data.options.subViewDef = UISubViewDef.BuildLog
    --     GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    -- end
end

function M:OnCollectPaiPu(refresh_data)
    self:OnUpdateCollectInfo(refresh_data)
end

function M:OnUpdateCollectInfo(refresh_data)
    local paipu_list_data = self.paipu_list_data
    self.log_list_view:UpdateListData(self.paipu_list_data)
end

function M:OnClearSelfPaiPu(ret_data, req_data)
    local is_find = false
    if req_data.paiPuId ~= nil then
        for _, data in ipairs(self.paipu_list_data) do
            if data.paiPuId == req_data.paiPuId then
                data.isClear = req_data.isClear
                is_find = true
                break
            end
        end
    end
    if is_find then
        self.log_list_view:ReloadDatas()
    end
end

function M:UpdateLanguage()
    self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    uiElemsBinder.empty_txt.text = i18NStr.LOG_VIEW_CONTENT_EMPTY_TIPS
end

return M
