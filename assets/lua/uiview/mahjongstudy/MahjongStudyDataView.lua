--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local UIViewBase   = require "Modules/UIView/UIViewBase"
local TimerTable   = require "Common/TimerTable"
local UIToggleComp = require "UIView/Common/UIToggleComp"

local M = class(UIViewBase)

local single_toggle_colors = {
    [1] = Color.New(255 / 255, 255 / 255, 255 / 255),
    [2] = Color.New(255 / 255, 255 / 255, 255 / 255),
}
function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.mahjongStudyModel = GameModules.ModelMgr:GetModel(EModelType.MahjongStudyModel)
    self.timerTable = nil
    self.dongFengToggle = nil
    self.banZhuangToggle = nil
    self.player_count = 4
    self.detailStatsInfo = nil
    self.dot_lists = {}
    self.line_lists = {}
end

function M:OnShow()
    local cfg = self.mahjongStudyModel:GetCacheDataFilterCfg()
    self.player_count = cfg.player_count or 4
    self.uiElemsBinder.threeBtn:SetActive(self.player_count == 3)
    self.uiElemsBinder.fourBtn:SetActive(self.player_count == 4)
    self.uiElemsBinder.rank4:SetActive(self.player_count == 4)
    self:OnUserMjPracticeAIStats()
    self:SendNet(cfg)
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.threeBtn, self.OnClickPlayerCount,4)
    UITools.AddSelfClickHandle(self, uiElemsBinder.fourBtn, self.OnClickPlayerCount,3)
    UITools.AddSelfClickHandle(self, uiElemsBinder.memuBtn, self.OnClickMenu)
    local cfg = self.mahjongStudyModel:GetCacheDataFilterCfg()



    self.dongFengToggle = UIToggleComp.new(uiElemsBinder.toggles[1], cfg.dong_feng, single_toggle_colors,function(is_select)
        cfg.dong_feng = is_select
        if is_select then
            self.banZhuangToggle:DisableEditor(false)
        else
            self.banZhuangToggle:DisableEditor(true)
        end
        self.mahjongStudyModel:SetCacheDataFilterCfg(cfg)
        self:SendNet(cfg)
    end)
    self.banZhuangToggle = UIToggleComp.new(uiElemsBinder.toggles[2], cfg.ban_zhuang, single_toggle_colors,function(is_select)
        cfg.ban_zhuang = is_select
        if is_select then
            self.dongFengToggle:DisableEditor(false)
        else
            self.dongFengToggle:DisableEditor(true)
        end
        
        self.mahjongStudyModel:SetCacheDataFilterCfg(cfg)
        self:SendNet(cfg)
    end)

    
    if cfg.dong_feng == true and cfg.ban_zhuang == false then
        self.dongFengToggle:DisableEditor(true)
    end

    if cfg.dong_feng == false and cfg.ban_zhuang == true then
        self.banZhuangToggle:DisableEditor(true)
    end

    Event.AddSelfListener(self,NetEvt.userMjPracticeAIStats,self.OnUserMjPracticeAIStats)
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

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickMenu()
    local cfg = self.mahjongStudyModel:GetCacheDataFilterCfg()
    local send_cfg = TableUtil.CloneTable(cfg)
    UIHelper.ShowView(UIViewDef.MahjongStudyFilterData,send_cfg,function (filter_cfg)
        --做处理
        local new_cfg = {
            player_count = self.player_count,
            dong_feng    = filter_cfg.dong_feng,
            ban_zhuang   = filter_cfg.ban_zhuang,
            jian_dan     = filter_cfg.jian_dan,
            shi_zhong    = filter_cfg.shi_zhong,
            kun_nan      = filter_cfg.kun_nan,
            the_last     = filter_cfg.the_last,
            the_all      = filter_cfg.the_all,
        }
        self.mahjongStudyModel:SetCacheDataFilterCfg(new_cfg)
        self.dongFengToggle:SetSelect(new_cfg.dong_feng)
        self.banZhuangToggle:SetSelect(new_cfg.ban_zhuang)
        --刷新数据
        self:SendNet(new_cfg)
    end)
end

function M:SendNet(cfg)

    local args1 = {}
    if cfg.dong_feng then
        table.insert(args1,1)
    end
    if cfg.ban_zhuang then
        table.insert(args1,2)
    end

    local args2 = self.player_count

    local args3 = {}
    if cfg.jian_dan then
        table.insert(args3,1)
    end

    if cfg.shi_zhong then
        table.insert(args3,2)
    end

    if cfg.kun_nan then
        table.insert(args3,3)
    end
    local args4 = nil

    if cfg.the_all then
        args4 = 0
    end

    if cfg.the_last then
        args4 = 100
    end
    self.mahjongStudyModel:userMjPracticeAIStats(args1,args2,args3,args4)
end

function M:OnClickPlayerCount(go,count)
    local uiElemsBinder = self.uiElemsBinder
    if count == 4 then
        uiElemsBinder.threeBtn:SetActive(false)
        uiElemsBinder.fourBtn:SetActive(true)
        self.player_count = 4
        uiElemsBinder.rank4:SetActive(true)
    end
    if count == 3 then
        uiElemsBinder.threeBtn:SetActive(true)
        uiElemsBinder.fourBtn:SetActive(false)
        self.player_count = 3
        uiElemsBinder.rank4:SetActive(false)
    end
   
    local cfg = self.mahjongStudyModel:GetCacheDataFilterCfg()
    cfg.player_count = count
    self.mahjongStudyModel:SetCacheDataFilterCfg(cfg)
    self:SendNet(cfg)
end

function M:GetOrCreateDotGo()
    
end


function M:OnUserMjPracticeAIStats(data,req_data)

    local data = self.mahjongStudyModel:GetAnalyzeData()
    if data == nil then
        return
    end
    self.detailStatsInfo = data
    local round_data = data.detailStats
    if round_data == nil then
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

    local average_position =  self:GetPercent((round_data.firstTimes + round_data.secondTimes * 2 + round_data.thirdTimes * 3 + round_data.fourthTimes * 4), round_data.totalEndTimes) --平均顺位
    local first_percent = self:GetPercent(round_data.firstTimes, round_data.totalEndTimes)--连对率 一位率+二位率
    local second_percent = self:GetPercent(round_data.secondTimes, round_data.totalEndTimes)
    local third_percent = self:GetPercent(round_data.thirdTimes, round_data.totalEndTimes)
    local fourth_percent = self:GetPercent(round_data.fourthTimes, round_data.totalEndTimes)
    local fangcong_percent = self:GetPercent(round_data.chongTotalCount, round_data.gameCount) --放铳率
    local lizhi_percent = self:GetPercent(round_data.existLiZhiCount, round_data.gameCount)--立直率
    local fulou_percent = self:GetPercent(round_data.existFuLouCount, round_data.gameCount)--附露率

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

    local l_data =
    {
        {i18NStr.PERSONAL_GAMECOUNT, round_data.totalEndTimes}, --总对局数
        {i18NStr.PROFILE_DATA_1ST_RATE, self:FormatePercentNum(first_percent)}, --1位率
        {i18NStr.PROFILE_DATA_2ND_RATE, self:FormatePercentNum(second_percent)}, --2位率
        {i18NStr.PROFILE_DATA_3RD_RATE, self:FormatePercentNum(third_percent)}, --3位率
        {i18NStr.PROFILE_DATA_4TH_RATE, self:FormatePercentNum(fourth_percent)}, --4位率
        {i18NStr.PERSONAL_AVERAGE_POSITION, self:FormateNum(average_position)}, --平均顺位
        {i18NStr.PERSONAL_LIANDUILV, self:FormatePercentNum(first_percent + second_percent)}, --连对率
    }

    local r_data=
    {
        {i18NStr.PERSONAL_HE_PERCENT, self:FormatePercentNum(he_percent)},--和牌率
        {i18NStr.PERSONAL_FANGCHONG_PERCENT, self:FormatePercentNum(fangcong_percent)}, --放铳率
        {i18NStr.PERSONAL_LIZHI_PERCENT, self:FormatePercentNum(lizhi_percent)},--立直率
        {i18NStr.PERSONAL_FULOU_PERCENT, self:FormatePercentNum(fulou_percent)}, --副露率
        {i18NStr.PERSONAL_AVERAGE_POINTS, math.floor(average_points)}, --平均打点
        {i18NStr.PERSONAL_AVERAGE_CHONG, math.floor(average_chong_points)}, --平均放铳点
        {i18NStr.PERSONAL_RENEWAL_EDIT_HIGHLIGHT_HIGHSCORE, math.floor(round_data.maxHuPoints)}, --最近大和
    }

    self:SetUserDetailInfo(self.uiElemsBinder.lefts,l_data,1)
    self:SetUserDetailInfo(self.uiElemsBinder.rights,r_data,2)
    self:RefreshLineData(data.lastRankList,data.lastScoreList)
end

function M:GetOrCreateLineGo(idx)
    local uiElemsBinder = self.uiElemsBinder
    local container1 = uiElemsBinder.lineContainer
    local lineGo = uiElemsBinder.lineGo
    if #self.line_lists >= idx then
        return self.line_lists[idx]
    end
    local line = FunctionUtil.newObject(lineGo,container1)
    table.insert(self.line_lists,line)
    return line
end


function M:GetOrCreatePointGo(idx)
    local uiElemsBinder = self.uiElemsBinder
    local container2 = uiElemsBinder.dotContainer
    local pointGo = uiElemsBinder.pointGo
    if #self.dot_lists >= idx then
        return self.dot_lists[idx]
    end
    local pGo = FunctionUtil.newObject(pointGo,container2)
    table.insert(self.dot_lists,pGo)
    return pGo
end

function M:RefreshLineData(datas,scores)
    for k, go in pairs(self.dot_lists or {}) do
        go:SetActive(false)
    end
    for k, go in pairs(self.line_lists or {}) do
        go:SetActive(false)
    end
    local uiElemsBinder = self.uiElemsBinder
    local container2 = uiElemsBinder.dotContainer
    local container1 = uiElemsBinder.lineContainer
    local step_y = container1.rect.height / 3 
    local step_x = container1.rect.width / 10
    local points = {}
    for idx ,v in pairs(datas) do
        local pointGo = self:GetOrCreatePointGo(idx)
        pointGo:SetActive(true)
        local ele = CommonHelper.GetUIElemBinder(pointGo)
        local pos = Vector2.New(step_x * (idx - 1),- step_y * (v - 1))
        ele.go:SetActive(true)
        ele.rtf.anchoredPosition = pos
        if v == 1 and (scores[idx] and scores[idx] >= 50000) then
            ele.star:SetActive(true)
            ele.point:SetActive(false)
        else
            ele.star:SetActive(false)
            ele.point:SetActive(true)
        end
        table.insert(points,pos)
    end

    for i = 1,#points do
        local start_pos = points[i]
        local end_pos = points[i + 1]
        if end_pos then
            local line = self:GetOrCreateLineGo(i)
            line:SetActive(true)
            local ele = CommonHelper.GetUIElemBinder(line)
            ele.rtf.anchoredPosition = start_pos
            ele.go:SetActive(true)
            local lenght = Vector2.Distance(start_pos,end_pos)
            ele.rtf.sizeDelta = Vector2.New(lenght,ele.rtf.sizeDelta.y)
            local dir = Vector2.Normalize(end_pos - start_pos)
            local pos = Vector2.New(1,0,0)
            local angle = Vector2.Angle(pos, dir)
            local yinzi = dir.y <= 0 and -1 or 1
            line.transform.rotation = Quaternion.Euler(0,0,angle * yinzi)
        end
    end    
end


function M:SetUserDetailInfo(list,datas,idx)

    for idx,go in pairs(list or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        local data = datas[idx]
        if data == nil then
            ele.item:SetActive(false)
        else
            ele.item:SetActive(true)
            ele.name.text = data[1]
            ele.val.text = data[2]
        end
    end

    if idx == 1 then
        if self.player_count == 3 then
            list[5]:SetActive(false)
        else
            list[5]:SetActive(true)
        end
    end
end

function M:UpdateLanguage()
    local uiElemsBinder = self.uiElemsBinder
    LocalizationUtil.UpdateUILanguage(uiElemsBinder)
    uiElemsBinder.fourTxt.text = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4
    uiElemsBinder.threeTxt.text = i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3
    uiElemsBinder.dataName3.text = i18NStr.PERSONAL_RENEWAL_TREND_TITLE
 
    local names = {i18NStr.TOURNAMENT_CREATE_ROUND_2,i18NStr.TOURNAMENT_CREATE_ROUND_1}
    for idx,nameCmp in pairs(uiElemsBinder.names or {}) do
        local name = names[idx]
        nameCmp.text = name
    end
    
end

function M:GetPercent(num , total_num)
    if num == nil then
        return 0
    end
    if total_num == nil or total_num == 0 then
        return 0
    end
    return num / total_num
end

function M:FormatePercentNum(num)
    if num == 0 then
        return "0%"
    end
    return string.format("%.2f%%", num * 100)
end

function M:FormateNum(num)
return string.format("%.2f", num)
end


return M
