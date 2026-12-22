--[[
    Copyright(c) HappyWoods
    Creator     : zhuoyin
    Date        : 2021/10/21 11:44:26
    Comment: 个人信息数据界面
]]
local UIViewBase = require "Modules/UIView/UIViewBase"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local UIToggleComp = require "UIView/Common/UIToggleComp"
---@class PersonalDetailDataView:UIViewBaseIViewBase
local json = require "cjson"
local M = class(UIViewBase)
local tab_clolors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(210 / 255, 224 / 255, 245 / 255),
    [3] = Color.New(210 / 255, 224 / 255, 245 / 255, 26 / 255),
}

local toggle_colors = {
    [1] = Color.New(1 ,1,1),
    [2] = Color.New(52 / 255,115 / 255,159 / 255),
}

--番型数量显示顺序
local fan_num_show_list = {
    EMjFangType.fangTypeYiPaiMen,
    EMjFangType.fangTypeYiPaiQuan,
    EMjFangType.fangTypeYiPaiBai,
    EMjFangType.fangTypeYiPaiFa,
    EMjFangType.fangTypeYiPaiZhong,
    EMjFangType.fangTypeMenQingZiMO,
    EMjFangType.fangTypeYiFa,
    EMjFangType.fangTypeQiangGang,
    EMjFangType.fangTypeLingShangKaihua,
    EMjFangType.fangTypeHaiDiLaoYue,
    EMjFangType.fangTypeHeDiLaoYu,
    EMjFangType.fangTypeLiZhi,
    EMjFangType.fangTypeBaoPai,
    EMjFangType.fangTypeLiBaoPai,
    EMjFangType.fangTypeQiBaoPai,
    EMjFangType.fangTypePullNorth,
    EMjFangType.fangTypeDuanYaoJiu,
    EMjFangType.fangTypeYiBeiKou,
    EMjFangType.fangTypePingHe,
    EMjFangType.fangTypeShuangLiZhi,
    EMjFangType.fangTypeHuiQuanDaiYaoJiu,
    EMjFangType.fangTypeYiQiTongGuan,
    --EMjFangType.fangTypeSanSeTongShui,
    EMjFangType.fangTypeSanSeTongKe,
    EMjFangType.fangTypeSanGangZi,
    EMjFangType.fangTypeDuiDuiHe,
    EMjFangType.fangTypeSanAnKe,
    EMjFangType.fangTypeXiaoSanYuan,
    EMjFangType.fangTypeHuiYaoJiu, --混老头
    EMjFangType.fangTypeQiDuiZi,
    EMjFangType.fangTypeChunQuanDaiYaoJiu,
    EMjFangType.fangTypeHuiYiSe,
    EMjFangType.fangTypeErBeiKou,
    EMjFangType.fangTypeLiuJuManGuan,
    EMjFangType.fangTypeQingYiSe,
    EMjFangType.fangTypeTianHe,
    EMjFangType.fangTypeDiHe,
    --EMjFangType.fangTypeRenHe,
    EMjFangType.fangTypeDaSanYuan,
    EMjFangType.fangTypeSiAnKe,
    EMjFangType.fangTypeSiAnKeDan,
    EMjFangType.fangTypeZiYiSe,
    EMjFangType.fangTypeLvYiSe,
    --EMjFangType.fangTypeChunLvYiSe,
    EMjFangType.fangTypeQingLaoTou,
    EMjFangType.fangTypeGuoShiWuShuang,
    EMjFangType.fangTypeGuoShiWuShuang13,
    EMjFangType.fangTypeDaSiXi,
    EMjFangType.fangTypeXiaoSiXi,
    EMjFangType.fangTypeSiGangZi,
    EMjFangType.fangTypeJiuLianBaoDeng,
    EMjFangType.fangTypeChunaJiuLianBaoDeng,
}
local fan_num_show_list_4p =
{
    EMjFangType.fangTypeYiPaiMen,
    EMjFangType.fangTypeYiPaiQuan,
    EMjFangType.fangTypeYiPaiBai,
    EMjFangType.fangTypeYiPaiFa,
    EMjFangType.fangTypeYiPaiZhong,
    EMjFangType.fangTypeMenQingZiMO,
    EMjFangType.fangTypeYiFa,
    EMjFangType.fangTypeQiangGang,
    EMjFangType.fangTypeLingShangKaihua,
    EMjFangType.fangTypeHaiDiLaoYue,
    EMjFangType.fangTypeHeDiLaoYu,
    EMjFangType.fangTypeLiZhi,
    EMjFangType.fangTypeBaoPai,
    EMjFangType.fangTypeLiBaoPai,
    EMjFangType.fangTypeQiBaoPai,
    EMjFangType.fangTypeDuanYaoJiu,
    EMjFangType.fangTypeYiBeiKou,
    EMjFangType.fangTypePingHe,
    EMjFangType.fangTypeShuangLiZhi,
    EMjFangType.fangTypeHuiQuanDaiYaoJiu,
    EMjFangType.fangTypeYiQiTongGuan,
    EMjFangType.fangTypeSanSeTongShui,
    EMjFangType.fangTypeSanSeTongKe,
    EMjFangType.fangTypeSanGangZi,
    EMjFangType.fangTypeDuiDuiHe,
    EMjFangType.fangTypeSanAnKe,
    EMjFangType.fangTypeXiaoSanYuan,
    EMjFangType.fangTypeHuiYaoJiu, --混老头
    EMjFangType.fangTypeQiDuiZi,
    EMjFangType.fangTypeChunQuanDaiYaoJiu,
    EMjFangType.fangTypeHuiYiSe,
    EMjFangType.fangTypeErBeiKou,
    EMjFangType.fangTypeLiuJuManGuan,
    EMjFangType.fangTypeQingYiSe,
    EMjFangType.fangTypeTianHe,
    EMjFangType.fangTypeDiHe,
    --EMjFangType.fangTypeRenHe,
    EMjFangType.fangTypeDaSanYuan,
    EMjFangType.fangTypeSiAnKe,
    EMjFangType.fangTypeSiAnKeDan,
    EMjFangType.fangTypeZiYiSe,
    EMjFangType.fangTypeLvYiSe,
    --EMjFangType.fangTypeChunLvYiSe,
    EMjFangType.fangTypeQingLaoTou,
    EMjFangType.fangTypeGuoShiWuShuang,
    EMjFangType.fangTypeGuoShiWuShuang13,
    EMjFangType.fangTypeDaSiXi,
    EMjFangType.fangTypeXiaoSiXi,
    EMjFangType.fangTypeSiGangZi,
    EMjFangType.fangTypeJiuLianBaoDeng,
    EMjFangType.fangTypeChunaJiuLianBaoDeng,
}

local fan_num_show_list_guyi = {
    EMjFangType.fangTypeYanFan,
    EMjFangType.fangTypeGangZhen,
    EMjFangType.fangTypeTuiBuDao,
    EMjFangType.fangTypeTaiLuo,
    EMjFangType.fangTypeChiSanSe,
    EMjFangType.fangTypeWuMenQi,
    EMjFangType.fangTypeSanSeTongGuan,
    EMjFangType.fangTypeSanLianKe,
    EMjFangType.fangTypeYiSeSanShun,
    EMjFangType.fangTypeRenHe,
    EMjFangType.fangTypeSiLianKe,
    EMjFangType.fangTypeYiSeSiShun,
    EMjFangType.fangTypeHongKongQue,
    EMjFangType.fangTypeHongYiDian,
    EMjFangType.fangTypeHeiYiSe,
    EMjFangType.fangTypeDaCheLun,
    EMjFangType.fangTypeDaShuLin,
    EMjFangType.fangTypeDaZhuLin,
    EMjFangType.fangTypeShiShangSanNian,
    EMjFangType.fangTypeShiSanBuDa,
    EMjFangType.fangTypeBaLianZhuang,
    EMjFangType.fangTypeBaiWangShi,
    EMjFangType.fangTypeJinMenQiao,
    EMjFangType.fangTypeXinGanXian,
    EMjFangType.fangTypeChunLvYiSe,
    EMjFangType.fangTypeDaQiXin,
}

local default_show_null = "--"

local idx_to_roud = {
    [1] = EnumDefine.RoundType.Total, --用作东风和半庄想加的总局数
    [2] = EnumDefine.RoundType.East,
    [3] = EnumDefine.RoundType.South,
    [4] = EnumDefine.RoundType.One,
}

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

function M:ctor()
end

function M:OnInit(viewGo)
    ---@type PlayerModel
    self.playerModel = GameModules.ModelMgr:GetModel(EModelType.Player)
    self.game_toggle = MultiToggleComp.new(self.uiElemsBinder.game_toggle, 1, tab_clolors, self.OnGameTypeChange, self)

    local dongfengToggleValue,banzhuangToggleValue = self.playerModel:GetDongFengToggle()

    self.dongfengToggle = UIToggleComp.new(self.uiElemsBinder.dongfengList[1], dongfengToggleValue, toggle_colors,function(is_select)
        self:OnDongFengToggleChange(1,is_select)
    end,self)
    self.banzhuangToggle = UIToggleComp.new(self.uiElemsBinder.dongfengList[2], banzhuangToggleValue, toggle_colors,function(is_select)
        self:OnDongFengToggleChange(2,is_select)
    end,self)

    local normal_select,directive_select = self.playerModel:GetNoramlAndDirectiveToggle()
    self.normal_toggle = UIToggleComp.new(self.uiElemsBinder.friend_tabs[1], normal_select, toggle_colors, function (is_select)
        self:OnNorDirToggleChange(1,is_select)

    end)

    self.directive_toggle = UIToggleComp.new(self.uiElemsBinder.friend_tabs[2], directive_select, toggle_colors, function (is_select)
        self:OnNorDirToggleChange(2,is_select)
    end)

    self.dongfengToggleList = {self.dongfengToggle,self.banzhuangToggle}
    self.dongfengToggleListKey = {InternalEvt.dongfengToggle,InternalEvt.banzhuangToggle}
end

function M:OnRefresh(userID, is_popup, player_count)
    --還是會刷新一次
    self.playerModel:userBaseData(userID, idx_to_gametype[self.select_gametype_idx], player_count)
    self:OnShow(userID, is_popup, player_count)
end

function M:OnShow(userID, is_popup, player_count)
    self.userID = userID
    self.player_count = player_count
    self.user_detail_datas = {}
    self.uiElemsBinder.scrollViewGo:SetActive(false)
    self:OnGameTypeChange(self.select_gametype_idx or 1)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfButtonClick(self, uiElemsBinder.mainTipsBtn, self.OnClickMainTipsBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.moreTipsBtn, self.OnClickMoreTipsBtn)
    UITools.AddSelfButtonClick(self, uiElemsBinder.memuBtn, self.OnClickMemuBtn)
    Event.AddSelfListener(self, NetEvt.userDetailStatsV2, self.OnUserDetailStats)
    Event.AddSelfListener(self, NetEvt.refershPersonalData, self.OnRefershData)
    Event.AddSelfListener(self, NetEvt.onTipsClose, self.OnTipsClose)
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

function M:OnDongFengToggleChange(index,isSelect)
    if isSelect then
        csharp.CryptoPrefs.SetInt(self.dongfengToggleListKey[index], 1)
        self:RefershData()
        return
    end
    local isHaveOpen = false
    for i,toggle in pairs(self.dongfengToggleList) do
        if toggle:IsSelect() then
            isHaveOpen = true
        end
    end
    if not isHaveOpen then
        self.dongfengToggleList[index]:SetSelect(true)
        return
    end
    csharp.CryptoPrefs.SetInt(self.dongfengToggleListKey[index], 0)
    self:RefershData()
end

function M:OnNorDirToggleChange(idx,select)
    if idx == 1 then
        if not select then
            local directive_select = self.directive_toggle:IsSelect()
            if directive_select == false then
                self.normal_toggle:SetSelect(true)
            end
        end
    elseif idx == 2 then
        if not select then
            local normal_select = self.normal_toggle:IsSelect()
            if normal_select == false then
                self.directive_toggle:SetSelect(true)
            end
        end
    end

    self.game_mode = {}
    local normal = self.normal_toggle:IsSelect() 
    local directive = self.directive_toggle:IsSelect()
    if normal then
        table.insert(self.game_mode,EnumDefine.GameModeType.Normal)
    end
    if directive then
        table.insert(self.game_mode,EnumDefine.GameModeType.DirectiveWar)
    end
    csharp.CryptoPrefs.SetInt(PrefsKey.personal_data_normal, normal and 1 or 0)
    csharp.CryptoPrefs.SetInt(PrefsKey.personal_data_directive, directive and 1 or 0)
    self:RefershData()
end

function M:RefershData()

    self.playerModel:userDetailStatsV2(self.userID, idx_to_gametype[self.select_gametype_idx], self.player_count,self.game_mode)
end

function M:OnRefershData()
    local dongfengToggleValue,banzhuangToggleValue = self.playerModel:GetDongFengToggle()
    self.dongfengToggle:SetSelect(dongfengToggleValue)
    self.banzhuangToggle:SetSelect(banzhuangToggleValue)
    self:RefershData()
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

local function FormateNum(num)
    return string.format("%.2f", num)
end

local function FormateNum4(num)
    return string.format("%.4f", num)
end

function M:UpdateDetailData(detial_datas)
    if detial_datas == nil then
        return
    end
    self.uiElemsBinder.scrollViewGo:SetActive(true)
    local round_data
    local select_round_t = idx_to_roud[self.select_round_idx]
    for _, d in ipairs(detial_datas) do
        if d.round == select_round_t then
            round_data = d
            break
        end
    end
    local uiElemsBinder = self.uiElemsBinder
    if round_data == nil then
        logWarn("UpdateDetailData round_data is nil %s", TableUtil.ToString(detial_datas))
        --没有打过数据不存在
        round_data = {}
        round_data.firstTimes = 0
        round_data.secondTimes = 0
        round_data.thirdTimes = 0
        round_data.fourthTimes = 0
        round_data.totalEndTimes = 0

        round_data.heLiZhiCount = 0
        round_data.heFuLouCount = 0
        round_data.heMoTingCount = 0
        round_data.chongLiZhiCount = 0
        round_data.chongFuLouCount = 0
        round_data.chongMoTingCount = 0
        round_data.huangLiZhiCount = 0
        round_data.huangFuLouCount = 0
        round_data.huangMoTingCount = 0

        round_data.oneFangCount = 0
        round_data.twoFangCount = 0
        round_data.threeFangCount = 0
        round_data.fourFangCount = 0
        round_data.manGuanCount = 0
        round_data.tiaoManCount = 0
        round_data.beiManCount = 0
        round_data.threeBeiManCount = 0
        round_data.addUpYiManCount = 0
        round_data.yiManCount = 0

        round_data.maxDealerCount = 0
        round_data.maxChongPoints = 0

        round_data.chiHuTotalCount = 0
        round_data.ziMoCount = 0
        round_data.huRoundTotal = 0
        round_data.liZhiChiCount = 0
        round_data.gameCount = 0
        round_data.liZhiZiMoCount = 0

        round_data.qingChiCount = 0
    end

    --胡牌番数次数
    local fun_nums = {}
    fun_nums[1] = round_data.oneFangCount
    fun_nums[2] = round_data.twoFangCount
    fun_nums[3] = round_data.threeFangCount
    fun_nums[4] = round_data.fourFangCount
    fun_nums[5] = round_data.manGuanCount
    fun_nums[6] = round_data.tiaoManCount
    fun_nums[7] = round_data.beiManCount
    fun_nums[8] = round_data.threeBeiManCount
    fun_nums[9] = round_data.addUpYiManCount
    fun_nums[10] = round_data.yiManCount
    --保证能显示1-6
    --fun_nums[11] = 6
    csharp.XChartHelper.LoadFromJson(uiElemsBinder.fan_barchart, 0, Json.encode(fun_nums), false)
    csharp.XChartHelper.RefreshChart(uiElemsBinder.fan_barchart)

    local first_percent = GetPercent(round_data.firstTimes, round_data.totalEndTimes)--连对率 一位率+二位率
    local second_percent = GetPercent(round_data.secondTimes, round_data.totalEndTimes)
    local third_percent = GetPercent(round_data.thirdTimes, round_data.totalEndTimes)
    local fourth_percent = GetPercent(round_data.fourthTimes, round_data.totalEndTimes)
    first_percent,second_percent,third_percent = self:GetZhengNumResult(first_percent,second_percent,third_percent,fourth_percent)
    local be_kickout_percent = GetPercent(round_data.minusCount, round_data.totalEndTimes) --被击飞率
    local average_position = 0
    if self.player_count == 3 then
        average_position = GetPercent((round_data.firstTimes + round_data.secondTimes * 2 + round_data.thirdTimes * 3), round_data.totalEndTimes) --平均顺位
    else
        average_position = GetPercent((round_data.firstTimes + round_data.secondTimes * 2 + round_data.thirdTimes * 3 + round_data.fourthTimes * 4), round_data.totalEndTimes) --平均顺位
    end
    local lizhi_hu_percent = GetPercent(round_data.liZhiChiCount, round_data.gameCount) --立直胡牌率
    local menqing_hu_percent = GetPercent(round_data.qingChiCount, round_data.gameCount) --门清胡牌率

    local ming_hu_percent = GetPercent(round_data.mingChiCount, round_data.gameCount) --鸣牌胡牌率
    local zimo_percent = GetPercent(round_data.ziMoCount, round_data.gameCount) --自摸率
    local lizhi_zimo_percent = GetPercent(round_data.liZhiZiMoCount, round_data.gameCount) --立直自摸
    local menqing_zimo_percent = GetPercent(round_data.qingZiMoCount, round_data.gameCount) --门清自摸率
    local ming_zimo_percent = GetPercent(round_data.mingZiMoCount, round_data.gameCount)--鸣牌自摸
    local fangcong_percent = GetPercent(round_data.chongTotalCount, round_data.gameCount) --放铳率
    local fulou_percent = GetPercent(round_data.existFuLouCount, round_data.gameCount)--附露率
    local lizhi_percent = GetPercent(round_data.existLiZhiCount, round_data.gameCount)--立直率
    local liuju_percent = GetPercent(round_data.flowCount, round_data.gameCount) --流局率
    local moting_percent = GetPercent(round_data.moTingHuCount, round_data.huTotalCount) --默听率
    self.cur_total_end_times = round_data.totalEndTimes
    local hu_total_num = round_data.chiHuTotalCount + round_data.ziMoCount
    local average_changci
    local he_percent

    if hu_total_num == 0 then
        average_changci = 0
        he_percent = 0
    else
        average_changci = round_data.huRoundTotal / hu_total_num
        he_percent = (round_data.chiHuTotalCount + round_data.ziMoCount) / round_data.gameCount
    end
    local average_points
    if round_data.huTotalCount == nil or round_data.huTotalCount == 0 then
        average_points = 0
    else
        average_points = round_data.huTotalScore / round_data.huTotalCount
    end
    local average_chong_points
    if round_data.chongTotalCount == nil or round_data.chongTotalCount == 0 then
        average_chong_points = 0
    else
        average_chong_points = round_data.chongTotalScore / round_data.chongTotalCount
    end
    local lizhi_success_percent = GetPercent(round_data.liZhiSuccessCount,round_data.existLiZhiCount )

    local yifa_percent = GetPercent(round_data.yiFaTotalCount, (round_data.liZhiChiCount + round_data.liZhiZiMoCount))

    local main_data =
    {
        {i18NStr.PERSONAL_GAMECOUNT, round_data.totalEndTimes}, --总对局数
        {i18NStr.PERSONAL_AVERAGE_POSITION, FormateNum(average_position)}, --平均顺位
        {i18NStr.PROFILE_DATA_1ST_COUNT, round_data.firstTimes}, --1位个数
        {i18NStr.PROFILE_DATA_1ST_RATE, FormatePercentNum(first_percent)}, --1位率
        {i18NStr.PROFILE_DATA_2ND_COUNT, round_data.secondTimes}, --2位个数
        {i18NStr.PROFILE_DATA_2ND_RATE, FormatePercentNum(second_percent)}, --2位率
        {i18NStr.PROFILE_DATA_3RD_COUNT, round_data.thirdTimes}, --3位个数
        {i18NStr.PROFILE_DATA_3RD_RATE, FormatePercentNum(third_percent)}, --3位率
        self.player_count == 3 and {notShow = true} or {i18NStr.PROFILE_DATA_4TH_COUNT, round_data.fourthTimes}, --4位个数
        self.player_count == 3 and {notShow = true} or {i18NStr.PROFILE_DATA_4TH_RATE, FormatePercentNum(fourth_percent)}, --4位率
        {i18NStr.PERSONAL_LIZHI_PERCENT, FormatePercentNum(lizhi_percent)},--立直率
        {i18NStr.PERSONAL_FULOU_PERCENT, FormatePercentNum(fulou_percent)}, --副露率
        {i18NStr.PERSONAL_HE_PERCENT, FormatePercentNum(he_percent)},--和了率
        {i18NStr.PERSONAL_AVERAGE_POINTS, math.floor(average_points)}, --平均打点
        {i18NStr.PERSONAL_FANGCHONG_PERCENT, FormatePercentNum(fangcong_percent)}, --放铳率
        {i18NStr.PERSONAL_AVERAGE_CHONG, math.floor(average_chong_points)}, --平均放铳点
        {i18NStr.PERSONAL_LIANDUILV, FormatePercentNum(first_percent + second_percent)}, --连对率
        {i18NStr.PERSONAL_BEIJIFEILV, FormatePercentNum(be_kickout_percent)}, --被飞率
        --
        --{i18NStr.PERSONAL_LIZHI_HU_PERCENT, FormatePercentNum(lizhi_hu_percent)}, --立直胡牌率
        --{i18NStr.PERSONAL_MENQING_HU_PERCENT, FormatePercentNum(menqing_hu_percent)}, --门清自摸率
        --{i18NStr.PERSONAL_MING_HU_PERCENT, FormatePercentNum(ming_hu_percent)}, --,鸣牌和牌率
    }
    for i=#main_data,1,-1 do
        local info = main_data[i]
        if info.notShow then
            table.remove(main_data,i)
        end
    end

    local chi_hu_percent = GetPercent(round_data.chiHuTotalCount, round_data.gameCount)
    local lizhi_chi_hu_percent = GetPercent(round_data.liZhiChiCount, round_data.gameCount)
    local mengqing_chi_hu_percent = GetPercent(round_data.qingChiCount, round_data.gameCount)
    local ming_chi_hu_percent = GetPercent(round_data.mingChiCount, round_data.gameCount)
    local more_data =
    {
        {i18NStr.PERSONAL_MAX_DEALER, round_data.maxDealerCount}, --最大连庄
        {i18NStr.PERSONAL_AVERAGE_ROUND, FormateNum(average_changci)}, --和了巡数
        {i18NStr.PERSONAL_LIZHI_HU_PERCENT, FormatePercentNum(lizhi_chi_hu_percent + lizhi_zimo_percent)},--立直和牌率
        {i18NStr.PERSONAL_MENQING_HU_PERCENT, FormatePercentNum(mengqing_chi_hu_percent + menqing_zimo_percent)},--门清和牌率
        {i18NStr.PERSONAL_MING_HU_PERCENT, FormatePercentNum(ming_chi_hu_percent + ming_zimo_percent)},--鸣牌和牌率
        {i18NStr.PERSONAL_CHIHU_PERCENT, FormatePercentNum(chi_hu_percent)},--食胡率
        {i18NStr.PERSONAL_LIZHI_CHIHU_PERCENT, FormatePercentNum(lizhi_chi_hu_percent)},--立直食胡率
        {i18NStr.PERSONAL_MENGQING_CHIHU_PERCENT, FormatePercentNum(mengqing_chi_hu_percent)},--门清食胡率
        {i18NStr.PERSONAL_MING_CHIHU_PERCENT, FormatePercentNum(ming_chi_hu_percent)},--鸣牌食胡率
        {i18NStr.PERSONAL_ZIMO_PERCENT, FormatePercentNum(zimo_percent)}, --自摸率
        {i18NStr.PERSONAL_LIZHI_ZIMO_PERCENT, FormatePercentNum(lizhi_zimo_percent)}, --立直自摸率
        {i18NStr.PERSONAL_MENGQING_ZIMO_PERCENT, FormatePercentNum(menqing_zimo_percent)}, --门清自摸率
        {i18NStr.PERSONAL_MING_ZIMO_PERCENT, FormatePercentNum(ming_zimo_percent)}, --，鸣牌自摸率
        --他家和了率
        --他家放铳率
        --他家自摸率
        {i18NStr.PERSONAL_LIZHI_SUCCESS_PERCENT, FormatePercentNum(lizhi_success_percent)}, --立直成功率
        --追立率
        {i18NStr.PERSONAL_YIFA_PERCENT, FormatePercentNum(yifa_percent)}, --一发率
        {i18NStr.PERSONAL_LIUJU_PERCENT, FormatePercentNum(liuju_percent)}, --流局率--慌牌流局率
        --流局听牌率
        --总听牌率
        --平均听牌料收支
        --{i18NStr.PERSONAL_LIANSHENG, round_data.keepWinCount}, --连胜次数
        --{i18NStr.PERSONAL_LIANGBAI, round_data.keepLoseCount}, --连败率
        {i18NStr.PERSONAL_MOTING_PERCENT, FormatePercentNum(moting_percent)}, --默听率
        {i18NStr.PERSONAL_MAX_CHONG, round_data.maxChongPoints}, --最近大铳
    }

    --require map<short,int> huCardList;                // 以每种麻将子胡牌（含荣和、自摸的总次数
    --require map<short,int> chongCardList;             // 以每种麻将子点炮的总次数
    --require long moTingHuCount;                       // 听牌后没有立直没有副露和牌的数量

    self:UpdateDetail(uiElemsBinder.detail_root, uiElemsBinder.detail_line, main_data)
    self:UpdateDetail(uiElemsBinder.detail_root2, uiElemsBinder.detail_line2, more_data)
    --[[
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_LIANDUILV, FormatePercentNum(first_percent + second_percent), i18NStr.PERSONAL_BEIJIFEILV, FormatePercentNum(be_kickout_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_GAMECOUNT, round_data.totalEndTimes, i18NStr.PERSONAL_AVERAGE_POINTS, math.floor(average_points))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_AVERAGE_CHONG, math.floor(average_chong_points), i18NStr.PERSONAL_AVERAGE_POSITION, FormateNum(average_position))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_MAX_DEALER, round_data.maxDealerCount, i18NStr.PERSONAL_MAX_CHONG, round_data.maxChongPoints)
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_AVERAGE_ROUND, FormateNum(average_changci), i18NStr.PERSONAL_HE_PERCENT, FormatePercentNum(he_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_LIZHI_HU_PERCENT, FormatePercentNum(lizhi_hu_percent), i18NStr.PERSONAL_MENQING_HU_PERCENT, FormatePercentNum(menqing_hu_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_MING_HU_PERCENT, FormatePercentNum(ming_hu_percent), i18NStr.PERSONAL_ZIMO_PERCENT, FormatePercentNum(zimo_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_LIZHI_ZIMO_PERCENT, FormatePercentNum(lizhi_zimo_percent), i18NStr.PERSONAL_MENGQING_ZIMO_PERCENT, FormatePercentNum(menqing_zimo_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_MING_ZIMO_PERCENT, FormatePercentNum(ming_zimo_percent), i18NStr.PERSONAL_FANGCHONG_PERCENT, FormatePercentNum(fangcong_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_FULOU_PERCENT, FormatePercentNum(fulou_percent), i18NStr.PERSONAL_LIZHI_PERCENT, FormatePercentNum(lizhi_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_LIZHI_SUCCESS_PERCENT, FormatePercentNum(lizhi_success_percent), i18NStr.PERSONAL_YIFA_PERCENT, FormatePercentNum(yifa_percent))
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_LIUJU_PERCENT, FormatePercentNum(liuju_percent), i18NStr.PERSONAL_LIANSHENG, round_data.keepWinCount)
    detail_idx = detail_idx + 1
    self:UpdateDetailLine(detail_idx, i18NStr.PERSONAL_LIANGBAI, round_data.keepLoseCount, i18NStr.PERSONAL_MOTING_PERCENT, FormatePercentNum(moting_percent))
    ]]

    --fangList
    local fangList = round_data.fangList or {}

    local fan_num_list = self.player_count == 4 and fan_num_show_list_4p or fan_num_show_list
    self:UpdateYiNum(uiElemsBinder.yi_num_root, uiElemsBinder.yinun_line, fangList, fan_num_list)

    local isShowGuYi = self:IsShowGuYi()
    uiElemsBinder.title5:SetActive(isShowGuYi)
    uiElemsBinder.yi_num_root2.gameObject:SetActive(isShowGuYi)
    if isShowGuYi then
        self:UpdateYiNum(uiElemsBinder.yi_num_root2, uiElemsBinder.yinun_line2, fangList, fan_num_show_list_guyi)
    end
end

function M:IsShowGuYi()
    local type = idx_to_gametype[self.select_gametype_idx]
    if type == EnumDefine.GamePlayType.Rank then
        return false
    elseif type == EnumDefine.GamePlayType.Match then
        return true
    elseif type == EnumDefine.GamePlayType.Friend then
        return not self.uiElemsBinder.tabShowFriend.activeSelf or self.normal_toggle:IsSelect()
    end
end

function M:UpdateDetail(root, go, data)
    local len = #data
    local index = 0
    for idx = 1, len, 2 do
        index = index + 1
        local info1 = data[idx]
        local info2 = data[idx + 1]
        if info2 ~= nil then
            self:UpdateDetailLine(root, go, index, info1[1], info1[2], info2[1], info2[2])
        else
            self:UpdateDetailLine(root, go, index, info1[1], info1[2], nil, nil)
        end
    end
    UIHelper.HideLeftObj(root, index)
end

function M:UpdateDetailLine(root, go, idx, name1, num1, name2, num2)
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
    self:UpdateLine(root, go, idx, name1, num1, name2, num2)
end

function M:UpdateYiNum(root, go, fangList, showList)
    local fan_count = #showList
    local line_count = math.floor(fan_count / 2)
    for i = 1, line_count do
        local idx = (i - 1) * 2 + 1
        self:ShowYiNum(root, go, i, fangList, showList[idx], showList[idx + 1])
    end
    if fan_count % 2 ~= 0 then
        line_count = line_count + 1
        self:ShowYiNum(root, go, line_count, fangList, showList[fan_count])
    end
    UIHelper.HideLeftObj(root, line_count)
end

function M:ShowYiNum(root, go, idx, datas, fan_type1, fan_type2)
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
    self:UpdateLine(root, go, idx, name1, num1, name2, num2)
end

function M:GetZhengNumResult(firstPercent,secondPercent,thirdPercent,fourthPercent)
    firstPercent = tonumber(FormateNum4(firstPercent))
    secondPercent = tonumber(FormateNum4(secondPercent))
    thirdPercent = tonumber(FormateNum4(thirdPercent))
    fourthPercent = tonumber(FormateNum4(fourthPercent))

    local value = firstPercent+secondPercent+thirdPercent+fourthPercent - 1
    if firstPercent > 0 then
        firstPercent = firstPercent - value
    elseif secondPercent > 0 then
        secondPercent = secondPercent - value
    elseif thirdPercent > 0 then
        thirdPercent = thirdPercent - value
    elseif fourthPercent > 0 then
        fourthPercent = fourthPercent - value
    end
    return firstPercent,secondPercent,thirdPercent,fourthPercent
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
    elemsBinder.greyBg:SetActive(idx % 2 == 0)
end
--获取小数点后两位(四舍五入)
function M:GetNumDot2(x)

    local num = 100
    local result = math.floor(x * num + 0.5) / num
    return result
end

function M:OnGameTypeChange(idx)
    self.select_round_idx = 1
    self.select_gametype_idx = idx
    self.uiElemsBinder.game_toggle[idx].transform:SetAsLastSibling()

    if self.select_gametype_idx == 1 then
        self.game_mode =  json.EMPTY_ARRAY
        self.uiElemsBinder.tabShow:SetActive(true)
        self.uiElemsBinder.tabShowFriend:SetActive(false)
        self.uiElemsBinder.scrollViewRect.sizeDelta = Vector2.New(937,738.8107)
        self.uiElemsBinder.scrollViewRect.anchoredPosition = Vector2.New(-2.5,265.5106)

    elseif self.select_gametype_idx == 3 then
        --友人房
        self.uiElemsBinder.tabShow:SetActive(false)
        self.game_mode = json.EMPTY_ARRAY
        if self.player_count == EnumDefine.PlayerCount.Four then
            self.uiElemsBinder.tabShowFriend:SetActive(true)
            self.game_mode = {}
            local normal = self.normal_toggle:IsSelect() 
            local directive = self.directive_toggle:IsSelect()
            if normal then
                table.insert(self.game_mode,EnumDefine.GameModeType.Normal)
            end
            if directive then
                table.insert(self.game_mode,EnumDefine.GameModeType.DirectiveWar)
            end
            self.uiElemsBinder.scrollViewRect.sizeDelta = Vector2.New(937,738.8107)
            self.uiElemsBinder.scrollViewRect.anchoredPosition = Vector2.New(-2.5,265.5106)
        else
            self.uiElemsBinder.tabShowFriend:SetActive(false)
            self.uiElemsBinder.scrollViewRect.sizeDelta = Vector2.New(937,853.8553)
            self.uiElemsBinder.scrollViewRect.anchoredPosition = Vector2.New(-2.5,380.5552)
        end
    else
        self.game_mode = json.EMPTY_ARRAY
        self.uiElemsBinder.tabShow:SetActive(false)
        self.uiElemsBinder.tabShowFriend:SetActive(false)
        self.uiElemsBinder.scrollViewRect.sizeDelta = Vector2.New(937,853.8553)
        self.uiElemsBinder.scrollViewRect.anchoredPosition = Vector2.New(-2.5,380.5552)
    end

    --[[local user_detail_data = self:GetUserDetailData(idx, self.player_count)
    if user_detail_data ~= nil then
        self:UpdateDetailData(user_detail_data)
    else
        self.playerModel:userDetailStatsV2(self.userID, idx_to_gametype[idx], self.player_count,self.game_mode)
    end]]

    self.playerModel:userDetailStatsV2(self.userID, idx_to_gametype[idx], self.player_count,self.game_mode)
end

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
    self:UpdateDetailData(self:GetUserDetailData(self.game_toggle:GetSelectIdx(), self.player_count))
end

function M:OnClickMemuBtn()
    local data = {}
    data.userID = self.userID
    data.gameplay = idx_to_gametype[self.select_gametype_idx]
    data.playerCount = self.player_count
    UIHelper.ShowView(UIViewDef.PersonalFilterData,data)
end

function M:OnClickMainTipsBtn(go)
    self.uiElemsBinder.scrollView.vertical = false
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.PERSONAL_DATA_MAIN_TIPS, go.transform.position,true)
end

function M:OnClickMoreTipsBtn(go)
    self.uiElemsBinder.scrollView.vertical = false
    UIHelper.ShowView(UIViewDef.LeftDirectTips, i18NStr.PERSONAL_DATA_MORE_TIPS, go.transform.position,true)
end

function M:OnTipsClose(go)
    self.uiElemsBinder.scrollView.vertical = true
end

function M:UpdateLanguage()
    --self.super.UpdateLanguage(self)
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    self.game_toggle:UpdateName({i18NStr.PERSONAL_TAB_DUANWEI, i18NStr.PERSONAL_TAB_MATCH, i18NStr.PERSONAL_TAB_FRIEND})
    self.normal_toggle:UpdateName({i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR})
    self.directive_toggle:UpdateName({i18NStr.activity_afterschool_title_002,i18NStr.activity_afterschool_title_002})
end

return M
