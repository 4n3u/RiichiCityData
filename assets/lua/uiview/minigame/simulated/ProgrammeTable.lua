local M = class()
local SimpleListView = require "UIView.Common.SimpleListView"
local TimerTable = require "Common/TimerTable"

--日程类型
local GameSimsScheduleType = {
    GetJob      = 1, -- 成功应聘工作
    Invest      = 2, -- 投资
    LuckWin     = 3, -- 运势赢了
    BuyHouse    = 4, -- 买房
    SellHouse   = 5, -- 卖房
    BuyVehicle  = 6, -- 买车
    SellVehicle = 7, -- 卖车
    Pastime     = 8, --娱乐
}

local ContentCfg = {
    [GameSimsScheduleType.BuyHouse] = {
        format = "act_xmas2023_game_house_tips_002"
    },
    [GameSimsScheduleType.SellHouse] = {
        format = "act_xmas2023_game_house_tips_005"
    },
    [GameSimsScheduleType.SellHouse] = {
        format = "act_xmas2023_game_house_tips_005"
    },
    [GameSimsScheduleType.SellVehicle] = {
        format ="act_xmas2023_game_travel_tips_002"
    },
    [GameSimsScheduleType.BuyVehicle] = {
        format = "act_xmas2023_game_house_tips_002"
    },
    [GameSimsScheduleType.SellVehicle] = {
        format ="act_xmas2023_game_travel_tips_002"
    },
    [GameSimsScheduleType.LuckWin] = {
        format = "act_xmas2023_game_luck_tips_002"
    },
    [GameSimsScheduleType.Invest] = {
        format = "act_xmas2023_game_invest_tips_001"
    },
    [GameSimsScheduleType.GetJob] = {
        format = "act_xmas2023_game_work_tips_003"
    },
    [GameSimsScheduleType.Pastime] = {
        attr = true,
    }
}

local JobCfg = {
    [20001] = {
        name = "act_xmas2023_game_work_btn_20001",
    },
    [20002] = {
        name = "act_xmas2023_game_work_btn_20002",
    },
    [20003] = {
        name = "act_xmas2023_game_work_btn_20003",
    },
    [20004] = {
        name = "act_xmas2023_game_work_btn_20004",
    },
    [20005] = {
        name = "act_xmas2023_game_work_btn_20005",
    }
}

local TravelCfg = {
    [80001] = {
        name = "act_xmas2023_game_travel_btn_80001",
    },
    [80002] = {
        name = "act_xmas2023_game_travel_btn_80002",
    },
    [80003] = {
        name = "act_xmas2023_game_travel_btn_80003",
    },
    [80004] = {
        name = "act_xmas2023_game_travel_btn_80004",
    },
    [80005] = {
        name = "act_xmas2023_game_travel_btn_80005",
    },
}

local RealEstateCfg = {
    [70001] = {
        name = "act_xmas2023_game_house_btn_70001",
    },
    [70002] = {
        name = "act_xmas2023_game_house_btn_70002",
    },
    [70003] = {
        name = "act_xmas2023_game_house_btn_70003",
    },
    [70004] = {
        name = "act_xmas2023_game_house_btn_70004",
    },
    [70005] = {
        name = "act_xmas2023_game_house_btn_70005",
    },
}
local InvestCfg = {
    [40010] = {
        name = "act_xmas2023_game_invest_40010",
    },
    [40020] = {
        name = "act_xmas2023_game_invest_40020",
    },
    [40030] = {
        name = "act_xmas2023_game_invest_40030",
    }
}

local AmusementCfg = {
    [30001] = {
        name = "act_xmas2023_game_play_btn_30001",
    },
    [30002] = {
        name = "act_xmas2023_game_play_btn_30002",
    },
    [30003] = {
        name = "act_xmas2023_game_play_btn_30003",
    },
    [30004] = {
        name = "act_xmas2023_game_play_btn_30004",
    },
    [30005] = {
        name = "act_xmas2023_game_play_btn_30005",
    },
    [30006] = {
        name = "act_xmas2023_game_play_btn_30006",
    },
}

--股市实体类型
function M:ctor(go,parent)
    self.go = go
    self.elemsBinder = CommonHelper.GetUIElemBinder(go)
    self.list_view = SimpleListView.new(self.elemsBinder.contentRtf,self.elemsBinder.programmeItem, self.OnInitProgrammeItem, self.OnUpdateProgrammeItem, self)
    self.parent = parent
    self.datas = {} --这里需要重新构造一次
    self.timerTable = nil
    self.count_down_timer = nil
end

function M:Init(datas)
    self.datas = {}
    for _,v in pairs(datas or {}) do
        table.insert(self.datas,v)
    end
    self.list_view:UpdateListData(self.datas)
    self.timerTable = TimerTable.new()
    self:ScrollToBottom()
end

function M:OnInitProgrammeItem(item_info)
    -- do something
end

function M:OnUpdateProgrammeItem(item_info, data, data_idx)
    local elemsBinder = item_info.elemsBinder
    local cfg = ContentCfg[data.scheduleType]
    if cfg then
        local show_str = ""
        local str_temp = i18NStr[cfg.format]
        local stype = data.scheduleType
        if stype == GameSimsScheduleType.GetJob then
            local name = i18NStr[JobCfg[data.typeId].name]
            show_str = string.format(str_temp,name)
        end

        if stype == GameSimsScheduleType.BuyHouse or stype == GameSimsScheduleType.SellHouse then
            local name = i18NStr[RealEstateCfg[data.typeId].name]
            show_str = string.format(str_temp,name)
        end

        if stype == GameSimsScheduleType.BuyVehicle or stype == GameSimsScheduleType.SellVehicle then
            local name = i18NStr[TravelCfg[data.typeId].name]
            show_str = string.format(str_temp,name)
        end

        if stype == GameSimsScheduleType.Invest then
            local name = i18NStr[InvestCfg[data.typeId].name]
            local state = i18NStr.act_xmas2023_game_invest_tips_003
            local count = 0
            if data.attrChanges and #data.attrChanges > 0 then
                local get = data.attrChanges[1]
                if get.count > 0 then
                    state = i18NStr.act_xmas2023_game_invest_tips_002
                end
                count = math.abs(get.count)
            end
            show_str = string.format(str_temp,name,state,count)
        end

        if stype == GameSimsScheduleType.LuckWin then
            local count = 0
            if data.attrChanges and #data.attrChanges > 0 then
                local get = data.attrChanges[1]
                count = math.abs(get.count)
            end
            show_str = string.format(str_temp,count)
        end

        if stype == GameSimsScheduleType.Pastime then
            local name = i18NStr[AmusementCfg[data.typeId].name]
            local attrs = {}
            for k,v in pairs(data.attrChanges or {}) do
                if v.attrId ~= 108 then
                    table.insert(attrs,v) 
                end
            end
            local attr_des = self.parent:GetAttrDes(attrs)
            local str = string.format("%s %s",name,attr_des)
            show_str = str
        end
        elemsBinder.content.text = show_str
    end
end

function M:PushList(datas)
    for k,v in pairs(datas or {}) do
        table.insert(self.datas,v)
    end
    self.list_view:AppendListData(datas)
    self:ScrollToBottom()
end

function M:ScrollToBottom()
    self:StopTimer()
    self.count_down_timer = self.timerTable:Append(function()
        self.elemsBinder.scrollView.verticalNormalizedPosition = 0
    end,0.5,1)
end

function M:StopTimer()
    if self.count_down_timer then
        self.count_down_timer:Stop()
        self.count_down_timer = nil
    end
end

function M:GetCount()
    return #self.datas
end

function M:GetLastData()
    local count = self:GetCount()
    return self.datas[count]
end

function M:Reset()
    self.datas = {}
    self.list_view:UpdateListData(self.datas)
end

function M:Destroy()
    self:StopTimer()
    if self.timerTable then
        self.timerTable:Clear()
        self.timerTable = nil
    end
end

function M:UpdateLanguage()
    local elemsBinder = self.elemsBinder
    elemsBinder.title.text = i18NStr.act_xmas2023_game_day_001
end

return M