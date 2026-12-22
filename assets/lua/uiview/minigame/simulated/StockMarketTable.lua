local M = class()
local line_size = 5
local GRID_X = 81
local GRID_Y = 23
local cache_vec2 = Vector2.New(0, 0)

local MarketCfg = {
    [1] = {
        name = "act_xmas2023_game_stock_name_50001",
    },
    [2] = {
        name = "act_xmas2023_game_stock_name_50002",
    }
}

--股市实体类型
function M:ctor(go,market_type,parent)
    self.go = go
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.parent = parent
    self.point_datas = {}
    self.contianer_trans = self.elemsBinder.contianer
    self.line_temp_go = self.elemsBinder.lineTemp
    self.elemsBinder.name.text = i18NStr[MarketCfg[market_type].name]
    self.lines = {}
end

function M:Init(data)
    self:Refresh(data)
end

function M:Refresh(data)
    if data == nil then
        return
    end
    self:Draw(data.nodes)
    -- 0 require int                           stockId;     // 股票id
    -- 1 require long                          openAt;      // 当天的开市时间
    -- 2 require int                           assetAmount; // 资产金额
    -- 3 require int                           eventId;     // 股票传闻事件id
    -- 4 require int                           changeSecs;  // 涨幅变化的秒数 5s
    -- 5 require vector<gameSimsStockNodeInfo> nodes;       // 股票涨幅节点
    local elemsBinder = self.elemsBinder
    elemsBinder.assetVal.text = string.format(i18NStr.act_xmas2023_game_stock_tips_001,data.assetAmount) 
end

function M:SetSelect(flag)
    self.elemsBinder.select:SetActive(flag)
end

function M:UpdateAmount(assetAmount)
    local elemsBinder = self.elemsBinder
    elemsBinder.assetVal.text = string.format(i18NStr.act_xmas2023_game_stock_tips_001,assetAmount) 
end

function M:Draw(point_datas)
    if point_datas == nil then
        return
    end
    --构建数据
    for idx,point in pairs(point_datas or {}) do
        local data = {x = idx,y = point.changeRate / 10 } --单位
        table.insert(self.point_datas,data)
        self:DrawLine(idx,data)
    end
end

function M:Push(y)
    if y == nil then
        return 
    end
    local x = #self.point_datas + 1
    local data = {x = x,y = y / 10}
    table.insert(self.point_datas,data)
    self:DrawLine(#self.point_datas,data)
end

--绘制
function M:DrawLine(idx,data)
    local line_go = self:GetOrCreateLine(idx)
    local line_trans = line_go:GetComponent("RectTransform")
    local bef_idx = idx - 1
    local p_start = Vector2.New(0,0)
    if bef_idx > 0 then
        local bef_data = self.point_datas[bef_idx]
        p_start = self:GetShowCoord(bef_data.x,bef_data.y)
    end
    local p_end = self:GetShowCoord(data.x,data.y)
    local line_len = Vector2.Distance(p_start,p_end)
    local dir = Vector2.Normalize(p_end - p_start)
    local pos = Vector2.New(1,0,0)
    local angle = Vector2.Angle(pos, dir)
    local yinzi = dir.y <= 0 and -1 or 1
    line_trans.anchoredPosition = p_start
    line_trans.sizeDelta = cache_vec2:Set(line_len,line_size,0)
    line_go.transform.rotation = Quaternion.Euler(0,0,angle * yinzi)
end

function M:GetLastIdx()
    return #self.point_datas
end

function M:GetOrCreateLine(idx)
    local go = nil
    if self.lines[idx] then
        go = self.lines[idx]
    else
       go = FunctionUtil.newObject(self.line_temp_go,self.contianer_trans)
       self.lines[idx] = go
    end
    go:SetActive(true)
    return go
end

function M:Reset()
    self.point_datas = {}
    for _,go in pairs(self.lines or {}) do
        go:SetActive(false)
    end
end

function M:GetShowCoord(x,y)
    return Vector2.New(x * GRID_X,y * GRID_Y)
end


return M