--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/21 11:44:26
    Comment: 个人信息数据界面
]]
--local TimerTable = require "Common/TimerTable"
--local DoTweenTable = require "Common/DOTweenTable"
--local CoroutineTable = require "Common/CoroutineTable"
--local EffectTable = require "Common/EffectTable"
--local UIListView = require "UIView/Common/UIListView"
--local SpriteLoader = require "Modules/Resource/SpriteLoader"
--local UIComponentType = require "UIView/Components/UIComponentType"
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
---@class PersonalDataView:UIViewBase
local M = class(UIViewBase)
local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(210 / 255, 224 / 255, 245 / 255),
    [3] = Color.New(210 / 255, 224 / 255, 245 / 255, 26 / 255),
}

local cache_vec3 = Vector3.New(0, 0, 0)

local default_show_null = "--"

local idx_to_gametype = {
    [1] = EnumDefine.GamePlayType.Rank,
    [2] = EnumDefine.GamePlayType.Match,
    [3] = EnumDefine.GamePlayType.Friend
}
local function GetIdxByGameType(gametype)
    for idx, t in ipairs(idx_to_gametype) do
        if t == gametype then
            return idx
        end
    end
end

---@class StyleTab
local StyleTab =  {}       --玩家风格
StyleTab[0] = "PERSONAL_RENEWAL_STYLE_TAG_13"   -- 成长中
StyleTab[100] = "PERSONAL_RENEWAL_STYLE_TAG_1"   -- 猛攻
StyleTab[101] = "PERSONAL_RENEWAL_STYLE_TAG_2"   -- 铁壁
StyleTab[102] = "PERSONAL_RENEWAL_STYLE_TAG_3"   -- 灵活
StyleTab[103] = "PERSONAL_RENEWAL_STYLE_TAG_4"   -- 天选
StyleTab[200] = "PERSONAL_RENEWAL_STYLE_TAG_5"   -- 染手
StyleTab[201] = "PERSONAL_RENEWAL_STYLE_TAG_6"   -- 断幺
StyleTab[202] = "PERSONAL_RENEWAL_STYLE_TAG_7"   -- 七对
StyleTab[203] = "PERSONAL_RENEWAL_STYLE_TAG_8"   -- 平和
StyleTab[204] = "PERSONAL_RENEWAL_STYLE_TAG_9"   -- 打点
StyleTab[205] = "PERSONAL_RENEWAL_STYLE_TAG_10"   -- 避铳
StyleTab[300] = "PERSONAL_RENEWAL_STYLE_TAG_11"   -- 上风
StyleTab[301] = "PERSONAL_RENEWAL_STYLE_TAG_12"  -- 不调中

---@class LegendTabType
local LegendTabType = {}
LegendTabType[0] = "PERSONAL_RENEWAL_LEGEND_CONTENT8"
LegendTabType[100] = "PERSONAL_RENEWAL_LEGEND_CONTENT1"
LegendTabType[101] = "PERSONAL_RENEWAL_LEGEND_CONTENT2"
LegendTabType[102] = "PERSONAL_RENEWAL_LEGEND_CONTENT3"
LegendTabType[200] = "PERSONAL_RENEWAL_LEGEND_CONTENT4"
LegendTabType[201] = "PERSONAL_RENEWAL_LEGEND_CONTENT5"
LegendTabType[202] = "PERSONAL_RENEWAL_LEGEND_CONTENT6"
LegendTabType[203] = "PERSONAL_RENEWAL_LEGEND_CONTENT7"
LegendTabType[303] = "PERSONAL_RENEWAL_LEGEND_CONTENT9"

function M:ctor()
end

function M:OnInit(viewGo)
    --self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    --self.defaultIconSprite = self.uiResLoaderCmptCache:LoadAtlasSpr("Common", "default_head")
    local uiElemsBinder = self.uiElemsBinder
    self.game_toggle = MultiToggleComp.new(uiElemsBinder.game_toggle, 1, tab_clolors, self.OnGameTypeChange, self)
    -- self.game_toggle:DisableItem(3)
    --self.game_toggle.on_click_disable = self.OnClickDisableTab
    self.radianValue = 121
    self.radianArrowOffset = 0
    self.radianOffsetValue = 0.017 --圆圈偏移值，固定 意思是半个圆圈的长度对应的弧度条的弧度值
end

function M:OnRefresh(userID, is_popup, player_count)
    --還是會刷新一次
    self.playerModel:userBaseData(userID, idx_to_gametype[self.select_gametype_idx], player_count)
    self:OnShow(userID, is_popup, player_count)
end

function M:OnShow(userID, is_popup, player_count)
    --self.timerTable = TimerTable.new()
    self.userID = userID
    self.player_count = player_count
    self.is_popup = is_popup
    self.user_detail_datas = {}
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.playerModel = playerModel
    --playerModel:userDetailStats(userID, EnumDefine.GamePlayType.Rank, 4)
--[[    local uiElemsBinder = self.uiElemsBinder
    csharp.XChartHelper.ClearData(uiElemsBinder.leiji_piechart, 0)
    csharp.XChartHelper.ClearData(uiElemsBinder.leiji_piechart, 1)]]
    self:OnGameTypeChange(self.select_gametype_idx or 1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.randerFlagChangeBtn, self.OnClickRanderFlagBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.styleTipsBtn, self.OnClicStyleTipsBtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.reducebtn, self.OnClickReducebtn)
    UITools.AddSelfClickHandle(self, uiElemsBinder.addBtn, self.OnClickAddBtn)
    --Event.AddSelfListener(self, InternalEvt.CMD_SHOW_ROOMLIST, self.ShowRoomList)
    --Event.AddSelfListener(self, NetEvt.userDetailStats, self.OnUserDetailStats)
    Event.AddSelfListener(self, NetEvt.userCareerStats, self.OnUerCareerStats)
    Event.AddSelfListener(self, NetEvt.updateCareerStyleTab, self.OnUpdateCareerStyleTab)
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnClose()
    self.user_detail_datas = nil
    self.select_gametype_idx = 1
end

--界面销毁
function M:OnDestroy()
end

function M:GetUserDetailData(idx, player_count)
    if self.user_detail_datas == nil then
        return
    end
    local user_detail_data = self.user_detail_datas[idx]
    if user_detail_data == nil then
        return
    end
    return user_detail_data[player_count]
end

--[[
    父UI调用
]]
function M:UpdatePlayerCount(player_count)
    self.player_count = player_count
    if self.IsShow then
        self:OnGameTypeChange(self.select_gametype_idx)
    end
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

--[[
    保留2位小数
]]
local function FormatePercentNum(num)
    if num == 0 then
        return "0%"
    end
    return string.format("%.2f%%", num * 100)
end

local function FormateCircleFloorNum(num)
    local result = math.floor(num*100)
    return result/100
end

local function FormateCircleNum(num)
    local result = tonumber(string.format("%.2f", num))
    if result == nil or result == "" then
        result = 0
    end
    return result
end

local function GetCircleNumZheng(num)
    local i,j,q,temp
    i = tostring(num)
    j= string.find(i,"%.",1)
    if j~=nil and j~=1 then
        temp = string.sub(num,1,j-1)
    else
        temp = i
    end
    return temp --math.floor(num)
end

function M:UpdateNewDetailData(userCareerStatsData)
    if userCareerStatsData == nil then
        userCareerStatsData = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
        if not userCareerStatsData then return end
    end
    --更新队长传说
    self:UpdataLegendChartShow(userCareerStatsData)
    --更新雷达图
    self:UpdataRanderChartShow(userCareerStatsData)
    --更新环形统计图
    self:UpdataCircleLine(userCareerStatsData)
    --更新折现统计图
    self:UpdataLineChartShow(userCareerStatsData)
end

function M:GetShunXuMap(firstTimes,secondTimes,thirdTimes,fourthTimes)
    local map = {}
    if self.player_count == 3 then
        local ss = {{id = 1,num = firstTimes},{id = 2,num = secondTimes},{id = 3,num = thirdTimes}}
        table.sort(ss,function(a, b)
            return a.num > b.num
        end)
        for i,v in pairs(ss) do
            map[i] = v.id
        end
    else
        local ss = {{id = 1,num = firstTimes},{id = 2,num = secondTimes},{id = 3,num = thirdTimes},{id = 4,num = fourthTimes}}
        table.sort(ss,function(a, b)
            return a.num > b.num
        end)
        for i,v in pairs(ss) do
            map[i] = v.id
        end
    end
    return map
end

function M:UpdataCircleLine(userCareerStatsData)
    local uiElemsBinder = self.uiElemsBinder
    local firstPercValue = FormateCircleNum(userCareerStatsData.firstTimes / userCareerStatsData.totalEndTimes)
    local secondPercValue = FormateCircleNum(userCareerStatsData.secondTimes / userCareerStatsData.totalEndTimes)
    local thirdPercValue = FormateCircleNum(userCareerStatsData.thirdTimes / userCareerStatsData.totalEndTimes)
    local fourthPercValue = 0
    if self.player_count == 4 then
        fourthPercValue = FormateCircleNum(userCareerStatsData.fourthTimes / userCareerStatsData.totalEndTimes)
    end
    local map = self:GetShunXuMap(userCareerStatsData.firstTimes,userCareerStatsData.secondTimes,userCareerStatsData.thirdTimes,userCareerStatsData.fourthTimes)
    --[[firstPercValue = 0.65
    secondPercValue = 0.15
    thirdPercValue = 0.15
    fourthPercValue = 0.05]]
    --舍弃小数点可能导致百分比和不为100，所以选最大的值+1
    firstPercValue,secondPercValue,thirdPercValue,fourthPercValue = self:SetCirclePreValue(firstPercValue,secondPercValue,thirdPercValue,fourthPercValue,map)

    uiElemsBinder.pieShowText.text = i18NStr.PERSONAL_RENEWAL_PIE_TOTAL .. "\n" .. userCareerStatsData.totalEndTimes

    self:SetCircleText(uiElemsBinder.firstText,1,userCareerStatsData.firstTimes,firstPercValue)
    self:SetCircleText(uiElemsBinder.secondText,2,userCareerStatsData.secondTimes,secondPercValue)
    self:SetCircleText(uiElemsBinder.thirdText,3,userCareerStatsData.thirdTimes,thirdPercValue)
    self:SetCircleText(uiElemsBinder.fourthText,4,userCareerStatsData.fourthTimes,fourthPercValue)

    for i,trans in pairs(uiElemsBinder.lineArrowList) do
        trans.gameObject:SetActive(false)
    end
    local out0num = 0
    if firstPercValue > 0 then out0num = out0num + 1 end
    if secondPercValue > 0 then out0num = out0num + 1 end
    if thirdPercValue > 0 then out0num = out0num + 1 end
    if fourthPercValue > 0 then out0num = out0num + 1 end
    self:SetCircleLineFill(uiElemsBinder.firstCircleLine,tonumber(firstPercValue),out0num)
    self:SetCircleLineFill(uiElemsBinder.secondCircleLine,tonumber(secondPercValue),out0num)
    self:SetCircleLineFill(uiElemsBinder.thirdCircleLine,tonumber(thirdPercValue),out0num)
    self:SetCircleLineFill(uiElemsBinder.fourthCircleLine,tonumber(fourthPercValue),out0num)

    self.radianArrowOffset = 0
    self:DrawCircleLineAngle(uiElemsBinder.firstCircleLineRect,firstPercValue,1)
    self:DrawCircleLineAngle(uiElemsBinder.secondCircleLineRect,secondPercValue,2)
    self:DrawCircleLineAngle(uiElemsBinder.thirdCircleLineRect,thirdPercValue,3)
    self:DrawCircleLineAngle(uiElemsBinder.fourthCircleLineRect,fourthPercValue,4)
end

function M:SetCirclePreValue(firstPercValue,secondPercValue,thirdPercValue,fourthPercValue,map)
    if firstPercValue+secondPercValue+thirdPercValue+fourthPercValue <= 0.0001 then
        return firstPercValue,secondPercValue,thirdPercValue,fourthPercValue
    end
    local valueTable = {firstPercValue,secondPercValue,thirdPercValue,fourthPercValue}
    local addValue = 0
    if firstPercValue+secondPercValue+thirdPercValue+fourthPercValue < 0.99999 then
        addValue = 0.01
    elseif firstPercValue+secondPercValue+thirdPercValue+fourthPercValue > 1.00001 then
        addValue = -0.01
    end
    local addIndex = 0
    if self.player_count == 3 then
        if addValue < 0 then
            --最小的部分减一
            local index1 = map[#map]
            local index2 = map[#map - 1]
            if valueTable[index1] > 0 then
                valueTable[index1] = valueTable[index1] + addValue
                addIndex = index1
            elseif valueTable[index2] > 0 then
                valueTable[index2] = valueTable[index2] + addValue
                addIndex = index2
            end
        else
            --最大的部分加一
            local index = map[1]
            valueTable[index] = valueTable[index] + addValue
            addIndex = index
        end
    else
        if addValue < 0 then
            --最小的部分减一
            local index1 = map[#map]
            local index2 = map[#map - 1]
            local index3 = map[#map - 2]
            if valueTable[index1] > 0 then
                valueTable[index1] = valueTable[index1] + addValue
                addIndex = index1
            elseif valueTable[index2] > 0 then
                valueTable[index2] = valueTable[index2] + addValue
                addIndex = index2
            elseif valueTable[index3] > 0 then
                valueTable[index3] = valueTable[index3] + addValue
                addIndex = index3
            end
        else
            --最大的部分加一
            local index = map[1]
            valueTable[index] = valueTable[index] + addValue
            addIndex = index
        end
    end
    --多检测一遍
    if addIndex > 0 then
        local heValue = tonumber(valueTable[1]+valueTable[2]+valueTable[3]+valueTable[4])
        if heValue < 0.99999 then
            valueTable[addIndex] = valueTable[addIndex] + 0.01
        elseif heValue > 1.00001 then
            valueTable[addIndex] = valueTable[addIndex] - 0.01
        end
    end
    return valueTable[1],valueTable[2],valueTable[3],valueTable[4]
end

function M:SetCircleText(textLab,index,raceTimes,racePercValue,userCareerStatsData)
    local splitStr = i18NStr.PERSONAL_RENEWAL_MATCH_COUNT
    if racePercValue > 0 then
        self.uiElemsBinder.raceFlagGoList[index]:SetActive(true)
        self.uiElemsBinder.raceFlagNoneGoList[index]:SetActive(false)
        textLab.text = string.format(splitStr,raceTimes) .. "\n" .. GetCircleNumZheng(racePercValue * 100) .. "%"
    else
        self.uiElemsBinder.raceFlagGoList[index]:SetActive(false)
        self.uiElemsBinder.raceFlagNoneGoList[index]:SetActive(true)
    end
end

function M:SetCircleLineFill(circleLine,value,out0num)
    if value == nil or value <= 0 then
        circleLine.fillAmount = 0
        return
    end
    --如果仅有一个数据大于0，那么画满
    if out0num == 1 then
        circleLine.fillAmount = value
        return
    end
    circleLine.fillAmount = value - self.radianOffsetValue * 2
end

function M:DrawCircleLineAngle(circleRect,angleValue,type)
    if angleValue == nil or angleValue <= 0 then
        return
    end
    local offsetValue = angleValue
    self:DrawCircleLineArrow(type,offsetValue)
    circleRect.localRotation = Quaternion.Euler(0, 0, -self.radianArrowOffset * 360 - self.radianOffsetValue * 360) --这里只偏移半个圆圈的弧度就够，为了在两边加圆
    self.radianArrowOffset = self.radianArrowOffset + offsetValue
end

function M:DrawCircleLineArrow(type,offsetValue)
    local trans1, trans2
    if type == 1 then
        trans1 = self.uiElemsBinder.lineArrowList[1]
        trans2 = self.uiElemsBinder.lineArrowList[2]
    elseif type == 2 then
        trans1 = self.uiElemsBinder.lineArrowList[3]
        trans2 = self.uiElemsBinder.lineArrowList[4]
    elseif type == 3 then
        trans1 = self.uiElemsBinder.lineArrowList[5]
        trans2 = self.uiElemsBinder.lineArrowList[6]
    elseif type == 4 then
        trans1 = self.uiElemsBinder.lineArrowList[7]
        trans2 = self.uiElemsBinder.lineArrowList[8]
    end
    trans1.gameObject:SetActive(true)
    trans2.gameObject:SetActive(true)

    local angle2 = (offsetValue - 2 * self.radianOffsetValue) * 360 * math.pi / 180
    local posX2 = 0 * math.cos(angle2) + 120.8 * math.sin(angle2)
    local posY2 = -0 * math.sin(angle2) + 120.8 * math.cos(angle2)
    trans2.localPosition = Vector3.New(posX2,posY2,0)
end

-- 提取数组前n个元素（纯连续索引数组）
-- 参数：arr - 目标数组，n - 要提取的元素个数
-- 返回：包含最后n个元素的新数组（保持原有顺序）
function M:GetFrontNElements(arr, n)
    local len = #arr
    n = math.min(n, len)
    if n <= 0 then
        return {}
    end
    local result = {}
    for i = 1, n do
        table.insert(result, arr[i])
    end
    return result
end

function M:GetPlayerCenterChangciData(lastRankList,lastScoreList)
    if FunctionUtil.IsLuaNil(lastRankList) then
        return
    end
    local curCenterChangci = csharp.CryptoPrefs.GetInt(PrefsKey.player_center_changci_type, 0)
    local length = 10
    if curCenterChangci == 0 then
        length = 10
    elseif curCenterChangci == 1 then
        length = 20
    elseif curCenterChangci == 2 then
        length = 50
    end
    self.uiElemsBinder.reducebtnGrey:SetActive(curCenterChangci == 0)
    self.uiElemsBinder.addGrey:SetActive(curCenterChangci == 2)
    self.uiElemsBinder.centerChangeText.text = string.format(i18NStr.PERSONAL_RENEWAL_TREND_SELECT,length)
    local newLastRankList,newLastScoreList
    newLastRankList = self:GetFrontNElements(lastRankList,length)
    newLastScoreList = self:GetFrontNElements(lastScoreList,length)
    return newLastRankList,newLastScoreList
end

function M:OnClickReducebtn()
    local curCenterChangci = csharp.CryptoPrefs.GetInt(PrefsKey.player_center_changci_type, 0)
    local newValue = 0
    if curCenterChangci == 0 then
        return
    elseif curCenterChangci == 1 then
        newValue = 0
    elseif curCenterChangci == 2 then
        newValue = 1
    end
    csharp.CryptoPrefs.SetInt(PrefsKey.player_center_changci_type, newValue)
    local user_detail_data = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
    if user_detail_data ~= nil then
        self:UpdataLineChartShow(user_detail_data)
    end
end

function M:OnClickAddBtn()
    local curCenterChangci = csharp.CryptoPrefs.GetInt(PrefsKey.player_center_changci_type, 0)
    local newValue = 0
    if curCenterChangci == 0 then
        newValue = 1
    elseif curCenterChangci == 1 then
        newValue = 2
    elseif curCenterChangci == 2 then
        return
    end
    csharp.CryptoPrefs.SetInt(PrefsKey.player_center_changci_type, newValue)
    local user_detail_data = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
    if user_detail_data ~= nil then
        self:UpdataLineChartShow(user_detail_data)
    end
end

function M:GetShowLineChart()
    local uiElemsBinder = self.uiElemsBinder
    local curCenterChangci = csharp.CryptoPrefs.GetInt(PrefsKey.player_center_changci_type, 0)
    if self.player_count == 3 then
        uiElemsBinder.fourth_img.gameObject:SetActive(false)
        uiElemsBinder.lineChart4P10.gameObject:SetActive(false)
        uiElemsBinder.lineChart4P20.gameObject:SetActive(false)
        uiElemsBinder.lineChart4P50.gameObject:SetActive(false)

        uiElemsBinder.lineChart3P10.gameObject:SetActive(curCenterChangci == 0)
        uiElemsBinder.lineChart3P20.gameObject:SetActive(curCenterChangci == 1)
        uiElemsBinder.lineChart3P50.gameObject:SetActive(curCenterChangci == 2)
        if curCenterChangci == 0 then
            return uiElemsBinder.lineChart3P10
        elseif curCenterChangci == 1 then
            return uiElemsBinder.lineChart3P20
        elseif curCenterChangci == 2 then
            return uiElemsBinder.lineChart3P50
        end
    else
        uiElemsBinder.fourth_img.gameObject:SetActive(true)
        uiElemsBinder.lineChart3P10.gameObject:SetActive(false)
        uiElemsBinder.lineChart3P20.gameObject:SetActive(false)
        uiElemsBinder.lineChart3P50.gameObject:SetActive(false)

        uiElemsBinder.lineChart4P10.gameObject:SetActive(curCenterChangci == 0)
        uiElemsBinder.lineChart4P20.gameObject:SetActive(curCenterChangci == 1)
        uiElemsBinder.lineChart4P50.gameObject:SetActive(curCenterChangci == 2)
        if curCenterChangci == 0 then
            return uiElemsBinder.lineChart4P10
        elseif curCenterChangci == 1 then
            return uiElemsBinder.lineChart4P20
        elseif curCenterChangci == 2 then
            return uiElemsBinder.lineChart4P50
        end
    end
end

function M:UpdataLineChartShow(userCareerStatsData)
    local uiElemsBinder = self.uiElemsBinder
    local lineChart = self:GetShowLineChart()
    --最近十场名次
    csharp.XChartHelper.ClearData(lineChart, 0)
    --lastScoreList > 50000点需要特殊标记
    UIHelper.HideLeftObj(uiElemsBinder.score_root, 0)
    local curCenterChangci = csharp.CryptoPrefs.GetInt(PrefsKey.player_center_changci_type, 0)
    local special_flag_num = 0
    local lastRankList,lastScoreList = self:GetPlayerCenterChangciData(userCareerStatsData.lastRankList,userCareerStatsData.lastScoreList)
    if not FunctionUtil.IsLuaNil(lastRankList) and #lastRankList > 0 then
        local json_data = {}
        local len = #lastRankList
        local idx = 1
        for i = len, 1, -1 do
            json_data[idx] = lastRankList[i]
            if lastScoreList[i] >= 50000 and lastRankList[i] == 1 then
                --if true then
                special_flag_num = special_flag_num + 1
                local scoreItem = UIHelper.GetChildObj(uiElemsBinder.score_root, uiElemsBinder.scoreItem, special_flag_num)
                if curCenterChangci == 0 then
                    scoreItem.transform.localPosition = cache_vec3:Set(78.5 * (idx - 1)+31, -40 * (lastRankList[i] - 1)-41,0)
                    scoreItem.transform.localScale = cache_vec3:Set(1, 1, 1)
                elseif curCenterChangci == 1 then
                    scoreItem.transform.localPosition = cache_vec3:Set(39.65 * (idx - 1)+31, -40 * (lastRankList[i] - 1)-41,0)
                    scoreItem.transform.localScale = cache_vec3:Set(0.8, 0.8, 1)
                elseif curCenterChangci == 2 then
                    scoreItem.transform.localPosition = cache_vec3:Set(15.5 * (idx - 1)+30.8, -40 * (lastRankList[i] - 1)-41,0)
                    scoreItem.transform.localScale = cache_vec3:Set(0.5, 0.5, 1)
                end
            end
            idx = idx + 1
        end
        local json_str = Json.encode(json_data)
        log("base user data line chart %s", json_str)
        csharp.XChartHelper.LoadFromJson(lineChart, 0, json_str)
        csharp.XChartHelper.RefreshChart(lineChart)
    end
end

function M:UpdataRanderChartShow(userCareerStatsData)
    local success = self:UpdateRanderFlagBtn(userCareerStatsData)
    local json_data = {}
    if not success then
        table.insert(json_data,{{0,0,0,0},{0,0,0,0}})
        local json_str = Json.encode(json_data)
        csharp.XChartHelper.LoadFromJson(self.uiElemsBinder.radarChart, 0, json_str)
        csharp.XChartHelper.RefreshChart(self.uiElemsBinder.radarChart)
        return
    end
    --FormatePercentNum
    local value1
    if userCareerStatsData.huTotalCount <= 0 then
        value1 = 0
    else
        value1 = (userCareerStatsData.huTotalCount/userCareerStatsData.gameCount) * (userCareerStatsData.huTotalScore/userCareerStatsData.huTotalCount)
    end
    local value2
    if userCareerStatsData.chongTotalCount <= 0 then
        value2 = 0
    else
        value2 = (userCareerStatsData.chongTotalCount/userCareerStatsData.gameCount) * (userCareerStatsData.chongTotalScore/userCareerStatsData.chongTotalCount)
    end
    local value3 = userCareerStatsData.foLouTotal/userCareerStatsData.gameCount
    local value4
    if userCareerStatsData.liZhiFangCount <= 0 then
        value4 = 0
    else
        value4 = userCareerStatsData.yiFaTotalCount/userCareerStatsData.liZhiFangCount
    end

    local atkValue = self:TransRanderChartValue(value1,600,2400,1400,3150)
    local defValue = self:TransRanderChartValue(value2,500,1600,700,1900,true)
    local minValue = self:TransRanderChartValue(value3,0.1,0.5,0.1,0.4)
    local xingyunValue = self:TransRanderChartValue(value4,0.15,0.25,0.15,0.25)
    if atkValue == 0 and defValue == 0 and minValue == 0 and xingyunValue == 0 then
        atkValue = 10
        defValue = 30
        minValue = 10
        xingyunValue = 5
    end
    --table.insert(json_data,{atkValue,defValue,minValue,xingyunValue})
    --table.insert(json_data,{{atkValue,defValue,minValue,xingyunValue},{atkValue,defValue,minValue,xingyunValue}})
    table.insert(json_data,{{atkValue,defValue,minValue,xingyunValue},{atkValue,defValue,minValue,xingyunValue}})
    --table.insert(json_data,{{100,30,40,60},{100,30,40,60}})

    local json_str = Json.encode(json_data)
    log("base user data line chart %s", json_str)
    csharp.XChartHelper.LoadFromJson(self.uiElemsBinder.radarChart, 0, json_str)
    csharp.XChartHelper.RefreshChart(self.uiElemsBinder.radarChart)
end

function M:UpdataLegendChartShow(userCareerStatsData)
    local legendTabs = userCareerStatsData.legendTabs
    self.uiElemsBinder.firstLegendText.text = self:GetLegendChartShowText(legendTabs[1])
    self.uiElemsBinder.secondLegendText.text = self:GetLegendChartShowText(legendTabs[2])
end

function M:GetLegendChartShowText(legendTabData)
    if not legendTabData then
        return ""
    end
    local type = legendTabData.tab
    local resultStr = ""
    local valueStr = i18NStr[LegendTabType[type]]
    if type == 100 then --<color=#ff6b87>%s</color>
        local date = DateUtil.FormatUnixTime2Date(legendTabData.updateAt)
        local timeStr =  string.format("%s/%s/%s",date.year,date.month,date.day);
        local fanName = ""
        for i,fan_type in pairs(legendTabData.fangList or {})do
            if i == #legendTabData.fangList then
                fanName = fanName .. i18NStr["GAME_FANG_NAME_" .. fan_type]
            else
                fanName = fanName .. i18NStr["GAME_FANG_NAME_" .. fan_type] .. ": "
            end
        end
        if LocalizationUtil.GetLanguage() == LanguageType.English then
            resultStr = string.format(valueStr,fanName,timeStr)
        else
            resultStr = string.format(valueStr,timeStr,fanName)
        end

    else
        resultStr = string.format(valueStr,legendTabData.value)
    end
    return resultStr
end


function M:UpdateDetailLine(idx, name1, num1, name2, num2)
    if num1 == nil then
        num1 = "--"
    end
    if name2 ~= nil and num2 == nil then
        num2 = "--"
    end
    if self.cur_total_end_times == 0 then
        num1 = default_show_null
        num2 = default_show_null
    end
    self:UpdateLine(self.uiElemsBinder.detail_root, self.uiElemsBinder.detail_line, idx, name1, num1, name2, num2)
end

function M:UpdateDetailLine2(idx, name1, num1, name2, num2)
    if num1 == nil then
        num1 = "--"
    end
    if name2 ~= nil and num2 == nil then
        num2 = "--"
    end
    if self.cur_total_end_times == 0 then
        num1 = default_show_null
        num2 = default_show_null
    end
    self:UpdateLine(self.uiElemsBinder.detail_root2, self.uiElemsBinder.detail_line2, idx, name1, num1, name2, num2)
end


function M:TransRanderChartValue(value,fourDownValue,fourUpValue,threeDownValue,threeUpValue,isFan)
    local resultValue
    local maxValue,minValue,offsetRangeValue
    if self.player_count == 3 then
        maxValue = threeUpValue
        minValue = threeDownValue
    elseif self.player_count == 4 then
        maxValue = fourUpValue
        minValue = fourDownValue
    end
    if value <= minValue or tostring(value) == "nan"  then
        if isFan then
            return 100
        end
        return 0
    end
    if value >= maxValue then
        if isFan then
            return 0
        end
        return 100
    end
    offsetRangeValue = maxValue - minValue
    resultValue = (value - minValue) / offsetRangeValue * 100
    if isFan then
        resultValue = 100 - resultValue
    end
    return resultValue
end

function M:ShowYiNum(idx, datas, fan_type1, fan_type2)
    local num1 = datas[tostring(fan_type1)]
    local name1 = i18NStr["GAME_FANG_NAME_" .. fan_type1]
    if num1 == nil then
        num1 = 0
    end

    local num2
    local name2
    if fan_type2 ~= nil then
        name2 = i18NStr["GAME_FANG_NAME_" .. fan_type2]
        num2 = datas[tostring(fan_type2)]
        if num2 == nil then
            num2 = 0
        end
    end
    self:UpdateLine(self.uiElemsBinder.yi_num_root, self.uiElemsBinder.yinun_line, idx, name1, num1, name2, num2)
end

function M:UpdateLine(roots, go, idx, name1, num1, name2, num2)
    local lineGo = UIHelper.GetChildObj(roots, go, idx)
    local elemsBinder = CommonHelper.GetUIElemBinder(lineGo)
    elemsBinder.detial_name_1.text = name1 .. ": "
    elemsBinder.detial_num_1.text = num1
    if name2 ~= nil then
        elemsBinder.detial_2:SetActive(true)
        elemsBinder.detial_name_2.text = name2 .. ": "
        elemsBinder.detial_num_2.text = num2
    else
        elemsBinder.detial_2:SetActive(false)
    end
end

function M:UpdateCommonPieChart(piechart, values, names, empty_tips, show_icon,show_tag)
    local json_data = {}
    local json_data2 = {}
    local total_num = 0
    local data_len = #values
    for _, num in ipairs(values) do
        total_num = total_num + num
    end

    if total_num == 0 then
        --local percent = math.floor(100 / data_len)
        for i = 1, data_len do
            json_data[i] = {value = 0, name = ""}
            json_data2[i] = {value = 0, name = ""}
        end
        json_data[data_len + 1] = {value = 100, name = ""}
        json_data2[data_len + 1] = {value = 100, name = ""}
        if empty_tips ~= nil then
            empty_tips.gameObject:SetActive(true)
        end
        csharp.XChartHelper.ClearPieChartLable(piechart, 2)
    else
        if empty_tips ~= nil then
            empty_tips.gameObject:SetActive(false)
        end
        for i = 1, data_len do
            local percent = math.floor(values[i] * 100 / total_num)
            json_data[i] = {value = values[i], name = names[i]}
            json_data2[i] = {value = values[i], name = ""}
        end
        --int serieIndex, float minAngle, bool iconStyle, bool label, bool itemStyle, bool avoidLabelOverlap, bool ignore, float ignoreValue
        csharp.XChartHelper.UpdatePieChartLable(piechart, 0, 0, show_icon, true, false, true, true, 0)
        csharp.XChartHelper.UpdatePieChartLable(piechart, 1, 0, false, true, false, true, true, 0)
    end

    if show_tag then
        csharp.XChartHelper.LoadFromJson(piechart, 0, Json.encode(json_data), false)
    end
    csharp.XChartHelper.LoadFromJson(piechart, 1, Json.encode(json_data2), false)

    csharp.XChartHelper.RefreshChart(piechart)
end

--获取小数点后两位(四舍五入)
function M:GetNumDot2(x)

    local num = 100
    local result = math.floor(x * num + 0.5) / num
    return result
end


--刷新数据显示
function M:UpdateTextDescData(piechart,elemsBinder,values,names,str,color)

    str = str or ""
    local total_num = 0
    local data_len = #values
    for _, num in ipairs(values) do
        total_num = total_num + num
    end

    if total_num == 0 then

        for i = 1, data_len do

            if color then

                elemsBinder.txtList[i].text = string.format("<color=%s>%s%s%s</color>",color,names[i],str,"0%")
            else
                elemsBinder.txtList[i].text = names[i]..str.."0%"
            end

         
        end
    else
        for i = 1, data_len do
            local percent =   self:GetNumDot2(values[i] * 100 / total_num)
            elemsBinder.txtList[i].text = names[i]..str..tostring(percent).."%"
        end
    end
end


function M:OnGameTypeChange(idx)
    --self.select_round_idx = 1
    --self.round_toggle:SetSelect(1)
    self.uiElemsBinder.game_toggle[idx].transform:SetAsLastSibling()
    self.select_gametype_idx = idx
    local user_detail_data = self:GetUserDetailData(idx, self.player_count)
    if user_detail_data ~= nil then
        self:UpdateNewDetailData(user_detail_data)
        --self:UpdateRoundTabNames()
    else
        self.playerModel:userCareerStats(self.userID,self.player_count, idx_to_gametype[idx])
    end
end

--[[function M:OnRoundChange(idx)
    self.select_round_idx = idx
    local user_detail_data = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
    if user_detail_data ~= nil then
        self:UpdateNewDetailData(user_detail_data)
    end
end]]

--[[function M:UpdateRoundTabNames()
    local datas = self:GetUserDetailData(self.game_toggle:GetSelectIdx(), self.player_count)
    local round_data
    local names = {}
    for _, d in ipairs(datas) do
        local idx = GetIdxByRound(d.round)
        names[idx] = string.format(i18NStr[round_i18n_keys[idx]]--[[, d.totalEndTimes or 0)
    end
    if #datas < 4 then
        for idx = 1, 4 do
            if names[idx] == nil then
                names[idx] = string.format(i18NStr[round_i18n_keys[idx]]--[[, 0)
            end
        end
    end
    self.round_toggle:UpdateName(names)
end]]

--[[
    special_lits=['round','maxDealerCount','maxChongPoints','keepWinCount','keepLoseCount']
]]
local max_val_list = {
    maxDealerCount = true,
    maxChongPoints = true,
    keepWinCount = true,
    keepLoseCount = true,
    maxDealerCount = true,
    maxChongPoints = true,
}
--[[
function M:OnUserDetailStats(datas, req_data)
    --增加总对局信息（东风+半庄）
    local total_round_data
    for i = 1, #datas do
        local data = datas[i]
        if data ~= nil then
            if total_round_data == nil then
                total_round_data = TableUtil.DeepCopy(data)
            else
                TableUtil.NumTableAdd(total_round_data, data, max_val_list)
                for key, _ in pairs(max_val_list) do
                    if total_round_data[key] < datas[i][key] then
                        total_round_data[key] = datas[i][key]
                    end
                end
            end
        end
    end
    
    if total_round_data ~= nil then
        total_round_data.round = EnumDefine.RoundType.Total
        table.insert(datas, total_round_data)
    end
    
    local game_type_idx = GetIdxByGameType(req_data.gameplay)
    if self.user_detail_datas[game_type_idx] == nil then
        self.user_detail_datas[game_type_idx] = {}
    end
    self.user_detail_datas[game_type_idx][req_data.playerCount] = datas
    --self:UpdateNewDetailData(self:GetUserDetailData(self.game_toggle:GetSelectIdx(), self.player_count))
    --self:UpdateRoundTabNames()
end
]]

function M:OnUerCareerStats(datas, req_data)
    local game_type_idx = GetIdxByGameType(req_data.gameplay)
    if self.user_detail_datas[game_type_idx] == nil then
        self.user_detail_datas[game_type_idx] = {}
    end
    self.user_detail_datas[game_type_idx][req_data.playerCount] = datas
    self:UpdateNewDetailData(datas)
end

function M:OnClickDisableTab(idx)
    CommonHelper.ShowD(i18NStr.PERSONAL_ACHIEVEMENT_TIPS)
end

function M:OnClicStyleTipsBtn(go)
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.PERSONAL_RENEWAL_STYLE_NOTE, go.transform.position,true)
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.game_toggle:UpdateName({i18NStr.PERSONAL_TAB_DUANWEI, i18NStr.PERSONAL_TAB_MATCH, i18NStr.PERSONAL_TAB_FRIEND})
end

function M:OnClickRanderFlagBtn()
    local userCareerStatsData = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
    if not userCareerStatsData then
        return
    end
    local typeList = userCareerStatsData.styleTabs or {}
    local typeListCount = #typeList
    local curIndex = userCareerStatsData.showStyleTab
    local index
    for i,type in pairs(typeList) do
        if type == curIndex then
            index = i
            break
        end
    end
    if not index then
        logError("cant find indexData!")
        return
    end
    index = index + 1
    if index > typeListCount then
        index = 1
    end
    local changedType = typeList[index]
    ---@type PlayerModel
    local playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    playerModel:updateCareerStyleTab(changedType,self.player_count,idx_to_gametype[self.select_gametype_idx])
end

function M:OnUpdateCareerStyleTab(changedType)
    local userCareerStatsData = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
    if not userCareerStatsData then
        return
    end
    userCareerStatsData.showStyleTab = changedType
    self:UpdateRanderFlagBtn()
end

function M:UpdateRanderFlagBtn(userCareerStatsData)
    if not userCareerStatsData then
        userCareerStatsData = self:GetUserDetailData(self.select_gametype_idx, self.player_count)
    end
    if not userCareerStatsData or (userCareerStatsData.showStyleTab and userCareerStatsData.showStyleTab < 0)
    or (userCareerStatsData.totalEndTimes == nil or (userCareerStatsData.totalEndTimes and userCareerStatsData.totalEndTimes < 10)) then
        self.uiElemsBinder.randerFlagChangeBtn.gameObject:SetActive(false)
        self.uiElemsBinder.shouFlag:SetActive(false)
        self.uiElemsBinder.notShouFlag:SetActive(true)
        return false
    end
    self.uiElemsBinder.shouFlag:SetActive(true)
    self.uiElemsBinder.notShouFlag:SetActive(false)
    local str = self:GetRanderFlagNameByType(userCareerStatsData.showStyleTab)
    local strs = string.gsub(str," ", "\u{00A0}")
    self.uiElemsBinder.flagText.text = strs
    self.uiElemsBinder.randerFlagChangeBtn.gameObject:SetActive(not self.is_popup)
    return true
end

function M:GetRanderFlagNameByType(type)
    return i18NStr[StyleTab[type]]
end


return M
