--[[
    Copyright(c) HappyWoods
    Creator     : unknown
    Date        : 2023/6/12 19:51:58
    Comment: 
]]


local TimerTable = require "Common/TimerTable"
local UIListView = require "UIView/Common/UIListView"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type RankWeekYimanModel
    self.rankWeekYimanModel = GameModules.ModelMgr:GetModel(EModelType.RankWeekYimanModel)
    ---@type ReplayModel
    self.replayModel  = GameModules.ModelMgr:GetModel(EModelType.Replay)
    self.listView = UIListView.new(self.uiElemsBinder.listView, self.OnInitVideoItem, self.OnUpdateVideoItem, self)
    self.listView:AddDragLoad(self.OnDragLoad, nil, self.OnDragToEnd)
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
end

function M:OnShow()
    self.isFirstShow = true
    self.isToStart = true
    self.timerTable = TimerTable.new()
    local curData = self.rankWeekYimanModel:GetCurRankData()
    if curData then
        self:OnGetRankYiMan(curData)
    else
        self.rankWeekYimanModel:rankYiMan(0,51)
    end
end

--订阅事件
function M:OnInitEvent()
    --UITools.AddSelfClickHandle(self, uiElemsBinder.confirmBtn, self.OnClickConfirmBtn)
    Event.AddSelfListener(self, NetEvt.rankYiMan, self.OnGetRankYiMan)
    Event.AddSelfListener(self, NetEvt.getRoomData, self.OnGetRoomData)

    Event.AddSelfListener(self, InternalEvt.refershVideoData, self.RefershVideoData)
    Event.AddSelfListener(self, InternalEvt.playLikeEff, function(go,id)
       --[[ if self.curItemData and self.curItemData.uiElemsBinder then
            self.curItemData.uiElemsBinder:Play("Emoji_AnimNode",0,0)
        end]]

       --[[ if not self.dataIndexInfoMap or not self.dataIndexInfoMap[id] then
            return
        end
        local itemGo = self.listView:GetItemGoByDataIdx(self.dataIndexInfoMap[id])
        local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)

        --elemsBinder.animNode:Rebind()
        --elemsBinder.animNode:Update(0)
        --elemsBinder.animNode:Play("EmptyState")
        elemsBinder.animNode:Play("Emoji_AnimNode",0,0)]]
    end)
end

function M:RefershVideoData()
    if self.curItemData and self.curItemData.data then
        self:OnUpdateVideoItem(self.curItemData,self.curItemData.data,self.curItemData.data_idx)
        if self.curItemData.data.likeContentID > 0 then
            self.curItemData.elemsBinder.animNode:Play("Emoji_AnimNode",0,0)
        end
    end
   --[[ local infoList = self.rankWeekYimanModel:GetInfoListData()
    self.listView:UpdateListData(infoList)]]
end

---@param ret_data RankYiManResult
function M:OnGetRankYiMan(ret_data,req_data)
    local curRankList = self.rankWeekYimanModel:GetInfoListData()
    ---@type RankYiManResult
    local rankYiManResult = ret_data
    self:CachRankDataMap(curRankList)
    self.listView:UpdateListData(curRankList,self.isToStart)
    self.isToStart = false
    self.uiElemsBinder.empty:SetActive(#curRankList <= 0)
    self.uiElemsBinder.scrollbarGo:SetActive(#curRankList > 0)
    --刷新倒计时
    self.endTime = rankYiManResult.weekEndAt - rankYiManResult.now
    self:RefershActivityEndTime(self.endTime)
    --刷新排名
    local myRankText
    if rankYiManResult.rank and rankYiManResult.rank > 0 then
        myRankText = rankYiManResult.rank
    else
        myRankText = i18NStr.RANK_UNRANKING
    end
    self.uiElemsBinder.myRankText.text = i18NStr.BUILD_MAINPAGE_PREFAB_NAME_5..myRankText
    if self.isFirstShow then
        self.isFirstShow = false
    else
        self.uiElemsBinder.animator:Play("CommonRankView",0,0)
    end
end

function M:OnDragLoad()
    --判断是否还有消息未请求完成
    if not self.rankWeekYimanModel:IsLoadYimanDataOver() then
        local infoList = self.rankWeekYimanModel:GetInfoListData()
        self.isFirstShow = true
        self.rankWeekYimanModel:rankYiMan(#infoList, 51)
    end
    self.uiElemsBinder.dropRefresh:SetActive(false)
end

function M:OnDragToEnd()
    if not self.rankWeekYimanModel:IsLoadYimanDataOver() then
        self.uiElemsBinder.dropRefresh:SetActive(true)
    end
end

---@param infoList RankYiManInfo[]
function M:CachRankDataMap(infoList)
    self.dataIndexInfoMap = {}
    for dataIndex,info in pairs(infoList) do
        self.dataIndexInfoMap[info.id] = dataIndex
    end
end

function M:OnInitVideoItem(itemGo,data)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.videoItemGo, self.OnClickVideoInfo, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.headClickGo, self.OnClickVideoHead, item_info)
    UITools.AddSelfClickHandle(self, elemsBinder.videoDianZanGo, self.OnClickDianZan, item_info)
    return item_info
end

---@param data RankYiManInfo
function M:OnUpdateVideoItem(item_info, data, data_idx)
    local uiElemsBinder = item_info.elemsBinder
    local showFanType = self.rankWeekYimanModel:GetFanTypeByFanList(data.fangList)
    local fanData = self.rankWeekYimanModel:GetFanTypeToImgStr(showFanType)

    uiElemsBinder.videoFengmianImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", fanData.coverImgStr)
    uiElemsBinder.yimanImg.sprite = LocalizationUtil.GetLanSprite(fanData.nameImagStr, "LeaderBoardWeekRank", self.uiResLoaderCmptCache)
    uiElemsBinder.yimanNameImg.sprite = LocalizationUtil.GetLanSprite(self.rankWeekYimanModel:GetYimanNumToImgStr(data.yiManTimes), "LeaderBoardWeekRank", self.uiResLoaderCmptCache)
    uiElemsBinder.flagBg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", self.rankWeekYimanModel:GetFanTypeBgImg(data_idx))
    uiElemsBinder.headImg.sprite = UIHelper.LoadCustomHead(data.headID,data.roleID, data.skinID,data.model, self.uiResLoaderCmptCache)
    uiElemsBinder.yimanImg:SetNativeSize()
    uiElemsBinder.yimanNameImg:SetNativeSize()

    uiElemsBinder.videoRankText.text = data_idx
    local playerName = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    UIHelper.SetCommNameTagShow(uiElemsBinder.commNameShow,self.uiResLoaderCmptCache,playerName,data.userTag,EnumDefine.NameTagLayoutType.Left)
    --uiElemsBinder.playerName.text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data)
    uiElemsBinder.videoPlayNum.text = self.rankWeekYimanModel:GetVideoRealNum(data.playCnt)
    uiElemsBinder.videoDianZanNum.text = self.rankWeekYimanModel:GetVideoRealNum(data.likeCnt)
    uiElemsBinder.videoHotNum.text = self.rankWeekYimanModel:GetViedoHotConent(data)

    local isSelfLiked = data.likeContentID ~= 0
    local likeImgStr = isSelfLiked and "rankings_yiman_icon_dianzan3" or "rankings_yiman_icon_dianzan4"
    uiElemsBinder.videoDianZanImg.sprite = self.uiResLoaderCmptCache:LoadAtlasSpr("LeaderBoardWeekRank", likeImgStr)

end

function M:OnClickVideoInfo(go,item_info)
    ---@type RankYiManInfo
    local data = item_info.data
    self.curRankYiManInfo = data
    self.curSelectPlayVideoIndex = item_info.data_idx
    self.replayModel:getRoomData(false, data.paiPuNotID,data.handID)

    self.curItemData = item_info
end

function M:OnClickVideoHead(go,item_info)
    ---@type RankYiManInfo
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.PersonalPopup, data.userID,nil,nil);
end

function M:OnClickDianZan(go,item_info)
    self.curSelectPlayVideoIndex = item_info.data_idx
    self.rankWeekYimanModel:SetCurVideoData(self.curRankYiManInfo,self.curSelectPlayVideoIndex)
    ---@type RankYiManInfo
    local data = item_info.data
    UIHelper.ShowView(UIViewDef.RankWeekVideoLike, data.likeInfoList,data.id,item_info.data_idx)
    self.curItemData = item_info
end

function M:OnGetRoomData(data, req_data)
    if req_data.isObserve then
        --观战
        logError("OnGetRoomData req_data = %s", TableUtil.ToString(req_data))
    else
        self.curRankYiManInfo.isCollect = data.isCollect
        self.rankWeekYimanModel:SetCurVideoData(self.curRankYiManInfo,self.curSelectPlayVideoIndex)
        --牌谱
        self.replayModel:SetIsWatching(false)
        local cur_room_data = self.replayModel:GetCurRoomData()
        cur_room_data.options.viewDef = UIViewDef.LeaderBoard
        cur_room_data.options.isTinyWatch = true
        GameModules.ProceMgr:ChangeProce(EProceStateType.ReplayRoom, false, cur_room_data.options)
    end
end

function M:RefreshData()
    self.isToStart = true
    self.rankWeekYimanModel:rankYiMan(0,51)
end

function M:RefershActivityEndTime()
    if self.timerTable then
        self.timerTable:Clear()
    end
    self.timerTable:Append(function()
        self.endTime = self.endTime - 1
        if self.endTime <= 0 then
            if self.timerTable then
                self.timerTable:Stop()
            end
            --延迟一秒重新申请
            self.timerTable:Append(function()
                self.rankWeekYimanModel:rankYiMan(0,51)
            end,1,1)
        else
            self.uiElemsBinder.leftTimeText.text = self.rankWeekYimanModel:GetRemainTime(self.endTime)
        end
    end,1,-1,nil,nil,true)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:DestroyTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:OnUpdate()

end

function M:LeaveView( ... )
    self.firstShow = true
    self:DestroyTimer()
end

function M:OnClose()
    self:DestroyTimer()
end

--界面销毁
function M:OnDestroy()
    self:DestroyTimer()
end

return M
