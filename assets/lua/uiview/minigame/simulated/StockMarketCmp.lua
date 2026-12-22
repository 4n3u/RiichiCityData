local BaseCmp = require "UIView/MiniGame/Simulated/BaseCmp"
local StockMarketTable = require "UIView/MiniGame/Simulated/StockMarketTable"
local DOTween = csharp.DOTween
local M = class(BaseCmp)

local CtrlType = {
    Buy = 1,
    Sell = 2,
}
local MarkType = {
    SanTu = 1,
    XinChen = 2
}

local AttrType = {}

local cache_vec2 = Vector2.New(0,0)
--股市
function M:Create(go,parent,ins_type)
    --各种属性
    self.super.Create(self,go,parent,ins_type)
    AttrType               = self.parent:GetAttrType()
    self.datas             = nil
    self.one_round_time    = 5 --每个周期五秒
    self.cal_times         = 0
    self.cur_time          = 0
    self.max_round         = 5 --次数（并非时间）
    self.cur_select_market = MarkType.SanTu
    self.cur_select_ctrl   = CtrlType.Buy
    self.select_precent    = 0
    self.cur_trade_times   = 0
    self.cur_rumor_id      = nil  --当前的传闻id
    self.is_start          = false
    self.is_open_market    = false
    self.stock_markets     = {}
    self.market_tables     = {}
    --创建两个股市图
    self.market_tables[MarkType.SanTu]   = StockMarketTable.new(self.elemsBinder.market1,MarkType.SanTu,self)
    self.market_tables[MarkType.XinChen] = StockMarketTable.new(self.elemsBinder.market2,MarkType.XinChen,self)
    self.market_tables[MarkType.SanTu]:SetSelect(true)
    self.market_tables[MarkType.XinChen]:SetSelect(false)
    UpdateBeat:Add(self.OnUpdate, self)
    self:InitEvent()
    self:UpdateLanguage()
    self:RefreshSwitch()
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    UITools.AddSelfClickHandle(self, elemsBinder.addBtn, self.OnClickAdd)
    UITools.AddSelfClickHandle(self, elemsBinder.reduceBtn, self.OnClickReduce)
    UITools.AddSelfClickHandle(self, elemsBinder.downBtn, self.OnClickDown)
    UITools.AddSelfClickHandle(self,elemsBinder.upBtn,self.OnClickUp)
    UITools.AddSelfClickHandle(self, elemsBinder.openBtn, self.OnClickOpen)
    UITools.AddSelfClickHandle(self, elemsBinder.okBtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, elemsBinder.market1, self.OnClickMarket,MarkType.SanTu)
    UITools.AddSelfClickHandle(self, elemsBinder.market2, self.OnClickMarket,MarkType.XinChen)
    UITools.AddSelfClickHandle(self, elemsBinder.switchBtn, self.OnClickSwitch)
end

function M:Reset()
    for _, tb in pairs(self.market_tables or {}) do
        tb:Reset()
    end
end

function M:Init(datas)
    self.super.Init(self)
    self:Refresh(datas)
end

--is_open --开市
function M:Refresh(datas)
    --刷新
    if datas == nil or #datas <= 0 then
        return
    end
    self.datas = datas
    --这里需要判断当前是否还有点没绘制完
    local cur_time = CommonHelper.GetCurrSrvTime()
    local point_data = {
        [1] = {nodes = {}},
        [2] = {nodes = {}}
    }
    for _,data in pairs(self.datas or {}) do
        for idx,v in pairs(data.nodes or {}) do
            if cur_time >= v.startAt then
                table.insert(point_data[_].nodes,v)
                point_data[_].assetAmount = v.assetAmount
            end
        end
    end
    --处于开市没跑完阶段
    if #point_data[1].nodes < 5 and #self.datas[1].nodes > 0 then
        self.is_start = true
        self.cal_times = #point_data[1].nodes --现在已经跑到什么程度了
        self.elemsBinder.openTxt.text = self.cal_times
    end

    --处于开市完成阶段
    if #point_data[1].nodes >= 5 and #self.datas[1].nodes > 0 then
        self.elemsBinder.openTxt.text =  5
        self.elemsBinder.fill.fillAmount = 0
    end

    --未开市阶段
    local is_opened = self.parent:GetOpenTime() > 0
    if not is_opened then 
        self.elemsBinder.openTxt.text = i18NStr.act_xmas2023_game_stock_btn_0001
        for idx,tb in pairs(self.market_tables or {}) do
            local data = datas[idx] 
            tb:Init(data)
        end
        self.is_open_market = false
        self.elemsBinder.fill.fillAmount = 1
    else
        for idx,tb in pairs(self.market_tables or {}) do
            local data = point_data[idx] 
            tb:Init(data)
        end
        self.is_open_market = true
    end
    self:RefreshRumor()
    self:RefreshTimes()
end

function M:RefreshTimes()
    local max_count = self.parent:GetMaxStockTimes()
    local left_count = self.parent:GetLessStockTimes()
    self.elemsBinder.usageCount.text = string.format("%s/%s",left_count,max_count)
end

function M:RefreshDataInfo(datas)
  
    if datas == nil then
        return
    end
    self.datas = datas
    if self.is_start == false then
        --刷新两个数据
        local is_open = self.parent:GetOpenTime() > 0 
        if is_open then
            for _,tb in pairs(self.market_tables or {}) do
                local data = self.datas[_] 
                local node = data.nodes[5]
                if node then
                    tb:UpdateAmount(node.assetAmount)
                end
            end
        else
            for idx,tb in pairs(self.market_tables or {}) do
                local data = datas[idx] 
                tb:UpdateAmount(data.assetAmount)
            end
        end      
    else
        --开始中
        if self.cal_times > 0 then
            for _,tb in pairs(self.market_tables or {}) do
                local data = self.datas[_] 
                local node = data.nodes[self.cal_times]
                if node then
                    tb:UpdateAmount(node.assetAmount)
                end
            end
        else
            for _,tb in pairs(self.market_tables or {}) do
                local data = self.datas[_] 
                tb:UpdateAmount(data.assetAmount)
            end
        end
    end
end

function M:OnUpdate()
    if self.is_start then
        self.cur_time = self.cur_time + Time.deltaTime
        self.elemsBinder.fill.fillAmount = 1 - (self.cur_time / 5)
        if self.cur_time >= 5 then
            self.cal_times = self.cal_times + 1
            self.elemsBinder.openTxt.text = self.cal_times
            self.cur_time = 0
            self:DrawLine(self.cal_times)
        end
        if self.cal_times >= self.max_round then
            self.is_start = false
            self.cal_time = 0 
            self.cur_time = 0
        end
    end
end

function M:DoStart(datas)
    if datas == nil then
        return
    end
    self.is_open_market = true
    self.datas = datas
    self.is_start = true
    self.cur_time = 0
    self.cal_times = 0
end

function M:DrawLine(idx)
    --开始绘制线
    for _,tb in pairs(self.market_tables or {}) do
        local data = self.datas[_] 
        local node = data.nodes[idx]
        tb:Push(node.changeRate)
        tb:UpdateAmount(node.assetAmount)
    end

    if self.cur_select_ctrl == CtrlType.Sell then
        self:RefreshDisplay()
    end
end

function M:RefreshRumor()
    local elemsBinder = self.elemsBinder
    local cur_rumor_id = self.parent:GetRumorId()
    if cur_rumor_id == 0 then
        elemsBinder.rumorNode:SetActive(false)
        return
    end
    DOTween.Kill("roll_text_news")
    local content_str = i18NStr["act_xmas2023_game_"..cur_rumor_id]
    elemsBinder.rumorContent.text = content_str
    local t_with = 1460
    elemsBinder.rumorNode:SetActive(true)
    elemsBinder.rumorRtf.anchoredPosition = cache_vec2:Set(t_with,0)
    csharp.Util.ForceRebuildLayoutImmediate(elemsBinder.rumorRtf)
    local text_len = elemsBinder.rumorRtf.rect.width
    local ac1 = elemsBinder.rumorRtf.transform:DOLocalMoveX(-text_len - (t_with / 2),10)
    ac1:SetEase(csharp.Ease.Linear)
    local ac2 = elemsBinder.rumorRtf.transform:DOLocalMoveX(t_with,0)
    local seq = DOTween.Sequence()
    seq:SetId("roll_text_news")
    seq:SetAutoKill(true)
    seq:Append(ac1)
    seq:Append(ac2)
    seq:SetLoops(-1)
end

function M:OnClickMarket(go,market_type)
 
    local bef_ = self.cur_select_market
    self.cur_select_market = market_type
    self.market_tables[MarkType.SanTu]:SetSelect(market_type == MarkType.SanTu)
    self.market_tables[MarkType.XinChen]:SetSelect(market_type == MarkType.XinChen)
    if bef_ ~= self.cur_select_market then
        self.select_precent = 0
        self:RefreshDisplay()
    end
end

function M:OnClickOpen()

    local is_opened = self.parent:GetOpenTime() > 0
    if not is_opened then
        self.parent:DoStockOpen()
    end
end

function M:OnClickAdd()
    self.select_precent = self.select_precent + 0.1
    self.select_precent = math.min(self.select_precent,1)
    self:RefreshDisplay()
end

function M:OnClickReduce()
    self.select_precent = self.select_precent  - 0.1
    self.select_precent = math.max(self.select_precent,0)
    self:RefreshDisplay()
end

function M:OnClickDown()
    self.select_precent = 0
    self:RefreshDisplay()
end

function M:OnClickUp()
    self.select_precent = 1
    self:RefreshDisplay()
end

function M:InitPrecent()
    self.select_precent = 0
    self:RefreshDisplay()
end

function M:RefreshDisplay()
    local elemsBinder = self.elemsBinder
    if self.cur_select_ctrl == CtrlType.Buy then
        local val = self:GetCulVal() 
        elemsBinder.currencyNum.text = val
    else
        local val = self:GetCulAsset()
        elemsBinder.currencyNum.text = val 
    end
end

function M:GetCulVal()
    local attr_val = self.parent:GetAttrVal(AttrType.Money)
    local val = math.max(math.floor(attr_val * self.select_precent),0)
    return val
end

function M:GetCulAsset()

    if self.is_start then
        local idx = self.cal_times 
        local assetAmount = 0
        local data = self.datas[self.cur_select_market]
        if data then
            if idx == 0 then
                assetAmount = data.assetAmount
            else
                assetAmount = data.nodes[idx].assetAmount
            end
            return math.max(math.floor(assetAmount * self.select_precent),0)
        end
    else
        local is_opened = self.parent:GetOpenTime() > 0
        if is_opened then
            local data = self.datas[self.cur_select_market]
            if data and data.nodes and #data.nodes >= 5 then
                assetAmount = data.nodes[5].assetAmount
                return math.max(math.floor(assetAmount * self.select_precent),0)
            end
        else
            local data = self.datas[self.cur_select_market]
            if data then
                assetAmount = data.assetAmount
                return math.max(math.floor(assetAmount * self.select_precent),0)
            end
        end
    end
    return 0 
end

function M:OnClickOk()
    local val = 0 
    if self.cur_select_ctrl == CtrlType.Buy then
         val = self:GetCulVal()
    else
        val = self:GetCulAsset()
    end

    if not self.is_open_market then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_stock_tips_002)
        return 
    end
    if val <= 0 then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_stock_tips_003)
        return
    end
    local can_apply = self.parent:GetLessStockTimes() > 0 
    if not can_apply then
        CommonHelper.ShowTips(i18NStr.act_xmas2023_game_stock_tips_005)
        return
    end
    local is_sell = self.cur_select_ctrl == CtrlType.Sell
    local aim_data = self.datas[self.cur_select_market]
    if aim_data then
        self.parent:DoStockCtrl(aim_data.stockId,val,is_sell)
    end
end

function M:OnClickSwitch()
    local elemsBinder = self.elemsBinder
    self.cur_select_ctrl = self.cur_select_ctrl == CtrlType.Buy and CtrlType.Sell or CtrlType.Buy
    elemsBinder.state1:SetActive(self.cur_select_ctrl == CtrlType.Buy)
    elemsBinder.state2:SetActive(self.cur_select_ctrl == CtrlType.Sell)
    if self.cur_select_ctrl == CtrlType.Buy then
        elemsBinder.okTxt.text = i18NStr.act_xmas2023_game_stock_btn_001
    else
        elemsBinder.okTxt.text = i18NStr.act_xmas2023_game_stock_btn_002
    end
    self.select_precent = 0
    self:RefreshDisplay()
end

function M:PassDay()
    for _, tb in pairs(self.market_tables or {}) do
        tb:Reset()
    end
    self.is_open_market = false
    self.is_start = false
    self.cur_time = 0
    self.cal_times = 0
    self.select_precent = 0
    self.cur_select_ctrl = CtrlType.Buy
    self:RefreshDisplay()
    self:RefreshSwitch()
end

function M:RefreshSwitch()
    local elemsBinder = self.elemsBinder
    elemsBinder.state1:SetActive(self.cur_select_ctrl == CtrlType.Buy)
    elemsBinder.state2:SetActive(self.cur_select_ctrl == CtrlType.Sell)
    if self.cur_select_ctrl == CtrlType.Buy then
        elemsBinder.okTxt.text = i18NStr.act_xmas2023_game_stock_btn_001
    else
        elemsBinder.okTxt.text = i18NStr.act_xmas2023_game_stock_btn_002
    end
end

function M:Destroy()
    UpdateBeat:Remove(self.OnUpdate, self)
end

function M:UpdateLanguage()

    local elemsBinder = self.elemsBinder
    elemsBinder.buyTxt.text = i18NStr.act_xmas2023_game_stock_buy
    elemsBinder.sellTxt.text = i18NStr.act_xmas2023_game_stock_sell
    elemsBinder.okTxt.text = i18NStr.act_xmas2023_game_stock_btn_002
end

return M