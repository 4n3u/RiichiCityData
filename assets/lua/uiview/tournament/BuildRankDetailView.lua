--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/9/28 14:44:57
    Comment: 自建賽管理排行榜詳情界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M = class(UIViewBase)

local ownColor = Color.New(1,1,1,1)
local notOwnColor = Color.New(49/255,113/255,156/255,1)

local function FormateNum(num)
    return string.format("%.2f", num)
end

local function GetPercent(num , total_num)
    if num == nil then
        return 0
    end
    if total_num == nil or total_num == 0 then
        return 0
    end
    return num / total_num
end

local function FormatePercentNum(num)
    if num == 0 then
        return "0%"
    end
    return string.format("%.2f%%", num * 100)
end

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.detail_list_view = UIListView.new(uiElemsBinder.listView, self.OnInitDetailItem, self.OnUpdateDetailItem, self)
    self.detail_list_view:SetItemSizeFun(self.OnSetItemSize)
end

function M:OnShow(userID,teamID,isPersonal)
    --self.timerTable = TimerTable.new()
    ---@type MatchModel
    local matchModel = GameModules.ModelMgr:GetModel(EModelType.Match)
    local cur_enter_build_data = matchModel:GetCurBuildData()
    self.teamID = teamID
    self.personalUserId = userID
    self.isPersonal = isPersonal
    matchModel:selfRankDetailV2(cur_enter_build_data.classifyID, userID,teamID,cur_enter_build_data.matchID)
end

--订阅事件
function M:OnInitEvent()
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, self.uiElemsBinder.mask, self.OnClickClose)
    Event.AddSelfListener(self, NetEvt.selfRankDetailV2, self.OnSelfRankDetail)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end



function M:SetDetailesRoot(detailRootBinder)
    local firstTimes = self.curSelfRankDetailData.firstTimes
    local secondTimes = self.curSelfRankDetailData.secondTimes
    local thirdTimes = self.curSelfRankDetailData.thirdTimes
    local fourthTimes = self.curSelfRankDetailData.fourthTimes
    local totalEndTimes = self.curSelfRankDetailData.totalEndTimes
    local first_percent = GetPercent(firstTimes, totalEndTimes)--连对率 一位率+二位率
    local second_percent = GetPercent(secondTimes, totalEndTimes)
    local third_percent = GetPercent(thirdTimes, totalEndTimes)
    local fourth_percent = GetPercent(fourthTimes, totalEndTimes)
    local average_position = GetPercent((firstTimes + secondTimes * 2 + thirdTimes * 3 + fourthTimes * 4), totalEndTimes) --平均顺位
    local dataList = {}
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_FILTER_3,valueStr = tostring(totalEndTimes)})
    table.insert(dataList,{name = i18NStr.PERSONAL_AVERAGE_POSITION,valueStr = tostring(FormateNum(average_position))})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_1ST_COUNT,valueStr = tostring(firstTimes)})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_1ST_RATE,valueStr = tostring(FormatePercentNum(first_percent))})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_2ND_COUNT,valueStr = tostring(secondTimes)})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_2ND_RATE,valueStr = tostring(FormatePercentNum(second_percent))})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_3RD_COUNT,valueStr = tostring(thirdTimes)})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_3RD_RATE,valueStr = tostring(FormatePercentNum(third_percent))})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_4TH_COUNT,valueStr = tostring(fourthTimes)})
    table.insert(dataList,{name = i18NStr.PROFILE_DATA_4TH_RATE,valueStr = tostring(FormatePercentNum(fourth_percent))})

    for i,v in pairs(detailRootBinder.detaliItemList) do
        local binder = CommonHelper.GetUIElemBinder(v)
        local data = dataList[i]
        binder.detialName.text = data.name
        binder.detialNum.text = data.valueStr
    end
end

function M:OnInitDetailItem(itemGo)
    local item_info = {}
    local elemsBinder = CommonHelper.GetUIElemBinder(itemGo)
    item_info.elemsBinder = elemsBinder

    return item_info
end

function M:OnSetItemSize(item_data, data, data_idx)
    if data.isDetailsRoot then
        item_data.cachedItemSize = 377
    else
        item_data.cachedItemSize = 232
    end
end

function M:OnUpdateDetailItem(item_info, data, data_idx)
    local itemElemsBinder = item_info.elemsBinder
    itemElemsBinder.detailRoot:SetActive(data.isDetailsRoot)
    itemElemsBinder.recordItemRoot:SetActive(not data.isDetailsRoot)
    if data.isDetailsRoot then
        local elemsBinder = CommonHelper.GetUIElemBinder(itemElemsBinder.detailRoot)
        self:SetDetailesRoot(elemsBinder)
    else
        local elemsBinder = CommonHelper.GetUIElemBinder(itemElemsBinder.recordItemRoot)
        local user_count = #data.userList
        --elemsBinder.playerItem4:SetActive(user_count >= 4)
        for i,v in pairs(elemsBinder.playerItemBgGoList) do
            v:SetActive(user_count >= i)
        end

        

        for i = 1, user_count do
            if (self.isPersonal and data.userList[i].userID == self.personalUserId) or (data.userList[i] and data.userList[i].teamID == self.teamID and self.teamID ~= 0) then
                elemsBinder.names[i].color = ownColor
                elemsBinder.scores[i].color = ownColor
                elemsBinder.ownGos[i]:SetActive(true)
            else
                elemsBinder.names[i].color = notOwnColor
                elemsBinder.scores[i].color = notOwnColor
                elemsBinder.ownGos[i]:SetActive(false)
            end

            if data.userList[i].identity == 1 then
                elemsBinder.names[i].text = CommonHelper.GetCPUName(data.userList[i].roleID,true);
            else
                elemsBinder.names[i].text = CommonHelper.GetPlayerNickNameEx(EnumDefine.LiveType.Rank,data.userList[i])
            end

            local score = data.userList[i].score
            if score >= 0 then
                elemsBinder.scores[i].text = string.format("+%s", score / 10)
            else
                elemsBinder.scores[i].text = string.format("%s", score / 10)
            end
        end
        for i = user_count + 1, 4 do
            elemsBinder.names[i].text = ""
            elemsBinder.scores[i].text = ""
        end
        elemsBinder.time_txt.text = DateUtil.FormatServerTime(data.endTime)
    end
end

function M:OnSelfRankDetail(msgData)
    --test
    -- for i = 1, 100 do
    --     local d = {}
    --     d.endTime = os.time()
    --     d.roomID = i
    --     d.userList = {
    --         [1] = {nickname = "test1", userID = 1, score = 50},
    --         [2] = {nickname = "test2", userID = 2, score = 10},
    --         [3] = {nickname = "test3", userID = 3, score = -10},
    --         [4] = {nickname = "test4", userID = 4, score = -50},
    --     }
    --     table.insert(data, d)
    -- end
    self.curSelfRankDetailData = msgData
    local data = msgData.roomList
    local extraData = {}
    extraData.isDetailsRoot = true
    table.insert(data, 1, extraData)
    self.detail_list_view:UpdateListData(data)
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
end

return M
