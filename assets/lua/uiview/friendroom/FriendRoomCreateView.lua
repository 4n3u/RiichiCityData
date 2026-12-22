--[[
    Copyright(c) HappyWoods
    Creator     : tyler
    Date        : 2022/3/28 14:02:30
    Comment: 
]]


local UIViewBase = require "Modules/UIView/UIViewBase"
local UIToggleComp = require "UIView/Common/UIToggleComp"
local MultiToggleComp = require "UIView/Common/MultiToggleComp"
local FMAction = EnumDefine.FriendMatchPlayerAction
local TimerTable = require "Common/TimerTable"
local M = class(UIViewBase)

local multi_toggle_colors = {
    [1] = Color.New(1, 1, 1),
    [2] = Color.New(52 / 255, 114 / 255, 159 / 255),
    [3] = Color.New(234 / 255, 234 / 255, 234 / 255, 51 / 255),
}
local single_toggle_colors = {
    [1] = Color.New(53 / 255, 115 / 255, 159 / 255),
    [2] = Color.New(110 / 255, 159 / 255, 196 / 255),
}

-- 关于设置的值相关-----------------------------------------

local model_setting_vals = {
    [1] = 0,--普通
    [3] = 1,--清一色
    [2] = 2,--指令战
}

local person_setting_vals = {
    [1] = 4,
    [2] = 3,
    [3] = 2,
}

local number_setting_vals = {
    [1] = 2, --东南战
    [2] = 1, --东风战
    [3] = 3, --一局
}

local think_setting_vals = {
    [1] = {operFixedTime = 3, operVarTime = 5},
    [2] = {operFixedTime = 5, operVarTime = 10},
    [3] = {operFixedTime = 5, operVarTime = 20},
    [4] = {operFixedTime = 60, operVarTime = 0},
    [5] = {operFixedTime = 300, operVarTime = 0},
}

local directive_think_setting_vals = {
    [1] = {operFixedTime = 5, operVarTime = 20},
    [2] = {operFixedTime = 10, operVarTime = 30},
    [3] = {operFixedTime = 15, operVarTime = 40},
    [4] = {operFixedTime = 20, operVarTime = 50},
    [5] = {operFixedTime = 300, operVarTime = 0},
}

local start_point_setting_vals = {
    [4] = {
        [1] = 25000,
        [2] = 30000
    },
    [3] = {
        [1] = 35000
    },
    [2] = {
        [1] = 150000
    }
}

local directive_start_point_setting_vals = {
    [4] = {
        [1] = 30000,
        [2] = 35000
    },
}

local back_setting_vals = {
    [4] = {
        [1] = 25000,
        [2] = 30000
    },
    [3] = {
        [1] = 40000,
        [2] = 50000
    },
}

local one_point_setting_vals = {
    [4] = {
        [1] = 25000,
        [2] = 30000
    },
    [3] = {
        [1] = 40000,
        [2] = 50000
    },
}

local one_point_directive_setting_vals = {
    [1] = 35000,
    [2] = 40000
}

local house_setting_vals = {

    [4] = {
        [1] = {15,5,-5,-15},
        [2] = {30,10,-10,-30},
        [3] = {10,20,30,40} --custom 
    },
    [3] = {
        [1] = {10,0,-10},  --default
        [2] = {20,0,-20},
        [3] = {10,20,30} -- custom
    }
}

local house_setting_custom_default3 = {10,0,-10}
local house_setting_custom_default4 = {15,5,-5,-15}

local treasure_setting_vals = {
   
    [4] = {
        [1] = 0,
        [2] = 3,
        [3] = 4
    },
    [3] = {
        [1] = 0,
        [2] = 2,
        [3] = 4
    }
}

local cards_setting_vals = {
    [1] = 1,--万子
    [2] = 2,--条子
    [3] = 3,--筒子
}

local fan_setting_vals = {

    -- [1] = 0, --无番缚
    [1] = 1, --一番缚
    [2] = 2, --二番缚
    [3] = 3, --四番缚
    [4] = 4, --满贯缚
    [5] = 5, --门清缚
}

local zimo_set_vals = {
    [1] = 0,
    [2] = 1
}

local max_chang_bang_vals = {
    [4] = 15000,
    [3] = 10000
}

local room_set_vals = {
    [1] = 0,
    [2] = 1,
}

local default_setting_vals = {
    playerCount = 4,
    round = 1,
    operFixedTime = 3,
    operVarTime = 5,
    initialPoints = 25000,
    minimumPoints = 30000,
    fristReqPoints = 30000,
    orderPoints = {15,5,-5,-15},
    numRedCard = 2,
    IsChiDuan = true,
    IsConvenientTips = true,
    IsShaoJi = true,
    IsNotShowHand = false,
    IsNotEffect = false,
    IsKaiLiZhi = true,
    IsLuck = true,
    IsOpenGuFang = false,
    isTopReward = true,
    isKnock = false, --击飞
    IsNanXiRu = false, --南入
    IsMinusRiichi = false, --负分可立直
    more = false, --更多选项
    
}

--有变化的才处理
local ui_txt_show = {

    [4] = { 
        start_points = {25000,30000},
        back_points = {25000,30000},
        one_points = {25000,30000},
        house_set ={"+15/+5/-5/-15","+30/+10/-10/-30",""},
        treasure_set = {"TOURNAMENT_CREATE_BAO_NUM_1","TOURNAMENT_CREATE_BAO_NUM_2","TOURNAMENT_CREATE_BAO_NUM_3"}
    },
    [3] = {
        start_points = {35000},
        back_points = {40000,50000},
        one_points = {40000,50000},
        house_set ={"+10/0/-10","+20/0/-20",""},
        treasure_set = {"TOURNAMENT_CREATE_BAO_NUM_1","TOURNAMENT_CREATE_BAO_NUM_4","TOURNAMENT_CREATE_BAO_NUM_3"}
    },
    [2] = {
        start_point = {150000,150000},
        back_points = {40000,50000},
        one_points = {40000,50000},
        house_set ={"+10/0/-10","+20/0/-20",""},
        treasure_set = {"TOURNAMENT_CREATE_BAO_NUM_1","TOURNAMENT_CREATE_BAO_NUM_4","TOURNAMENT_CREATE_BAO_NUM_3"}
    }
}


local setting_val_to_setting_index = function(val,settings)

    if settings == nil then
        return 0
    end

    for k,v in ipairs(settings) do
        if v == val then
            return k
        end
    end
    return 1
end

local setting_index_to_setting_val = function(index,settings)
    if settings == nil then
        return 
    end
    return settings[index]
end

local setting_think_val_to_index = function(val1,val2,settings)

    if settings == nil then
        return 
    end
    for k,v in ipairs(settings) do

        if v.operFixedTime == val1 and v.operVarTime == val2 then
            return k
        end
    end
    return 1
end

local setting_house_val_to_index = function(list,settings)
    if settings == nil or list == nil then
        return 
    end
    for k,v in ipairs(settings) do
        if v[1] == list[1] and v[2] == list[2] and v[3] == list[3] and v[4] == list[4] then
            return k
        end
    end
    return 3
end

local get_chang_bang_val = function(player_count,cur_val)

    if player_count == nil or cur_val == nil then
        return 0
    end
    if player_count == 4 then
        --300的倍数
        local step = math.max(math.floor(cur_val / 300),0)
        return math.min(step * 300,max_chang_bang_vals[4]) 
    elseif player_count == 3 then
        --200的倍数
        local step = math.max(math.floor(cur_val / 200),0)
        return math.min(step * 200 ,max_chang_bang_vals[3])
    end
end

local get_backpoint_input_val = function (is_top,start_point,cur_val)
    --100的倍数
    local condition = nil
    if is_top then
        local step = math.max(math.floor(cur_val / 100),start_point / 100)
        local res = LuaUtil.NumToStr(math.min(step * 100 ,1000000))
        return tonumber(res)
    else
        local step = math.max(math.floor(cur_val / 100),-500)
        local res = LuaUtil.NumToStr(math.min(1000000,step * 100))
        return tonumber(res),condition
    end
end

local get_startpoint_input_val = function (jifei,cur_val)
    if jifei then
        local step = math.max(math.floor(cur_val / 100),1)
        local res = LuaUtil.NumToStr(math.min(1000000,step * 100))
        return tonumber(res)
    else

        local step = math.max(math.floor(cur_val / 100),-500)
        local res = LuaUtil.NumToStr(math.min(1000000,step * 100))
        return tonumber(res)
    end
end

local get_startpoint_input_val_twoplayer = function (cur_val)
    local step = math.max(math.floor(cur_val / 100),500)
    local res = LuaUtil.NumToStr(math.min(1000000,step * 100))
    return tonumber(res)
end


local get_onepoint_input_val = function (start_point,cur_val)

    local step = math.max(math.floor(cur_val / 100),start_point / 100)
    local res = LuaUtil.NumToStr(step * 100)
    return tonumber(res)
end

-- 关于设置的值相关-----------------------------------------

function M:ctor()

end

function M:OnInit(viewGo)
    self.cur_play = 4
    self.enter_set_str = ""
    self.disable_edit = nil
    self.cur_model = EnumDefine.GameModeType.Normal
    self.is_reset = false
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
end

function M:OnShow(room_info,is_change_rule,room_id,disable_edit)

    self.timerTable = TimerTable.new()
    --自定義
    ui_txt_show[3].house_set[3] = i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
    ui_txt_show[4].house_set[3] = i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
    one_point_directive_setting_vals[3] = i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6


    --多语言(自定义)
    for k = 3,4 do
        ui_txt_show[k].start_points[3] = i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
        ui_txt_show[k].back_points[3] = i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
        ui_txt_show[k].one_points[3] = i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
    end

    self.friendRoomModel = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.contentElemsBinder = CommonHelper.GetUIElemBinder(self.uiElemsBinder.contentList)
    if room_info then
        self.cur_play = room_info.playerCount
        if self.cur_play == EnumDefine.PlayerCount.Two then
            room_info.GameMode = EnumDefine.GameModeType.QingYiSeTrial
        end
        self:SwitchToModel(room_info.GameMode)
        self:RefreshRoomInfo(room_info)
    else
        self.friendRoomModel:getFriendMatchRule()
    end

    self.room_id = room_id
    self.is_change_rule = is_change_rule
    self.disable_edit = disable_edit
    if self.is_change_rule then
        self.contentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_BUILD_MODIFY
        self.uiElemsBinder.title_txt.text = i18NStr.FRIEND_ROOM_CHANGE_RULE
        self.contentElemsBinder.itembgs[2].transform.parent.gameObject:SetActive(false)
        self.contentElemsBinder.itembgs[3].transform.parent.gameObject:SetActive(false)
        self.person_set:DisableEditor(true)
        self.models_set:DisableEditor(true)

        local model_idx = setting_val_to_setting_index(room_info.GameMode,model_setting_vals)
        for k,v in pairs(self.contentElemsBinder.model_tabs or {}) do
            if k ~= model_idx then
                v:SetActive(false)
            end
        end
    else
        self.uiElemsBinder.title_txt.text = i18NStr.FRIEND_ROOM_CREATE_TITLE
        self.contentElemsBinder.ok_txt.text = i18NStr.TOURNAMENT_CREATE_OK
        self.contentElemsBinder.itembgs[2].transform.parent.gameObject:SetActive(true)
        self.contentElemsBinder.itembgs[3].transform.parent.gameObject:SetActive(true)
    end

    if disable_edit == true then
        self:DisableCompEditor()
        self.contentElemsBinder.okBtn:SetActive(false)
        self.contentElemsBinder.resetBtn:SetActive(false)
    end
    self.enter_set_str = self:OnClickOk(nil,true)
    self.contentElemsBinder.scrollView.verticalNormalizedPosition = 1
end

--订阅事件
function M:OnInitEvent()

    local uiElemsBinder = self.uiElemsBinder
    self.contentElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.contentList)
    local contentElemsBinder = self.contentElemsBinder

    --模式选择
    self.models_set = MultiToggleComp.new(contentElemsBinder.model_tabs, 1, multi_toggle_colors,function (is_select,idx)
        local game_mode = setting_index_to_setting_val(idx,model_setting_vals)
        --选普通，选4人
        if game_mode == EnumDefine.GameModeType.Normal then
            self.cur_play = 4
            self.person_set:SetSelect(1)
        end
        if game_mode == EnumDefine.GameModeType.DirectiveWar then
            self.cur_play = 4
            self.room_set:SetSelect(1)
        end
        if game_mode == EnumDefine.GameModeType.QingYiSeTrial then
            self.cur_play = 2
            self.person_set:SetSelect(3)
        end
        self:SwitchToModel(game_mode)
    end)

    self.person_set = MultiToggleComp.new(contentElemsBinder.person_tabs, 1, multi_toggle_colors,function(is_select,idx)
        if idx == 1 then
            self:SwitchToPlayer(4)
        elseif idx == 2 then
            self:SwitchToPlayer(3)
        elseif idx == 3 then
            --無
        end
    end)

    --局数选择
    self.number_set = MultiToggleComp.new(contentElemsBinder.number_tabs, 1, multi_toggle_colors,function (is_select,idx)
        local item_xirunanru = contentElemsBinder.xiRuNanRuToogle.transform.parent.gameObject
        if idx == 3 then
            self.xirunaru_toggle:SetSelect(false)
            item_xirunanru:SetActive(false)
        else
            item_xirunanru:SetActive(true)
        end

        self:RefreshItemBg()
    end)

    self.cards_set = MultiToggleComp.new(contentElemsBinder.card_tabs, 1, multi_toggle_colors,function (is_select,idx)

    end)

    self.think_set = MultiToggleComp.new(contentElemsBinder.think_tabs, 1, multi_toggle_colors)

    self.back_set = MultiToggleComp.new(contentElemsBinder.back_tabs, 1, multi_toggle_colors,function (is_select,idx)
        if idx == 3 then
            contentElemsBinder.customBackPointNode:SetActive(true)
            local cur_play = self.cur_play
            local start_point = self:GetStartPoint(cur_play)
            --自定义
            contentElemsBinder.backPointInput.text = start_point

            local is_top = self.shang_toogle:IsSelect()
            if is_top then
                local show_str = CommonHelper.SplitNumberByChar(start_point,3,",")
                contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
            else
                contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
            end
        else
            contentElemsBinder.customBackPointNode:SetActive(false)
        end
        contentElemsBinder.shangVal.text = self:GetShangVal(self.cur_play)
    end)

    self.start_point_set = MultiToggleComp.new(contentElemsBinder.start_point_tabs, 1, multi_toggle_colors,function(is_select,idx)

        --起始点数
        if idx == 3 then
            contentElemsBinder.customStartPointNode:SetActive(true)
            if self.cur_play == 2 then
                contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","50,000","1,000,000")
            else
                --默认tip
                local jifei = self.jifei_toggle:IsSelect()
                if jifei then
                    contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","100","1,000,000")
                else
                    contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
                end
            end
        else
            contentElemsBinder.customStartPointNode:SetActive(false)
        end

        if self.cur_play == 2 then
            local start_point = self:GetStartPoint(self.cur_play)
            local show_str2 = CommonHelper.SplitNumberByChar(start_point,3,",")
            contentElemsBinder.onePointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"1000",show_str2,"1,000,000")
        
        elseif self.cur_model == EnumDefine.GameModeType.DirectiveWar then

            local start_point = self:GetStartPoint(self.cur_play)
            self:TheStartPointChange(self.cur_play,start_point)
            local show_str2 = CommonHelper.SplitNumberByChar(start_point,3,",")
            contentElemsBinder.onePointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str2,"1,000,000")
        else
            local start_point = self:GetStartPoint(self.cur_play)
            self:TheStartPointChange(self.cur_play,start_point)
            local show_str2 = CommonHelper.SplitNumberByChar(start_point,3,",")
            contentElemsBinder.onePointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str2,"1,000,000")
            contentElemsBinder.shangVal.text = self:GetShangVal(self.cur_play)
        end
    end)

    self.one_point_set = MultiToggleComp.new(contentElemsBinder.one_point_tabs, 1, multi_toggle_colors,function (is_select,idx)
        if idx == 3 then
            contentElemsBinder.customOnePointNode:SetActive(true)
            local cur_play = self.cur_play
            local start_point = self:GetStartPoint(cur_play)
            contentElemsBinder.onePointInput.text = start_point

        else
            contentElemsBinder.customOnePointNode:SetActive(false)
        end
    end)

    self.house_set = MultiToggleComp.new(contentElemsBinder.house_tabs, 1, multi_toggle_colors,function(is_select,idx)
        if idx == 3 then
            contentElemsBinder.customPosNode:SetActive(true)
            --这里要做变换
            self:CheckAndGetHouseNum()
        else
            contentElemsBinder.customPosNode:SetActive(false)
        end
    end)

    self.treasure_set = MultiToggleComp.new(contentElemsBinder.treasure_tabs, 1, multi_toggle_colors)
    self.fan_set = MultiToggleComp.new(contentElemsBinder.fan_tabs, 1, multi_toggle_colors)
    self.zimo_set = MultiToggleComp.new(contentElemsBinder.zimoTabs,1,multi_toggle_colors)

    self.eat_toggle = UIToggleComp.new(contentElemsBinder.eatToggle, true, single_toggle_colors)
    self.tip_toggle = UIToggleComp.new(contentElemsBinder.tipToggle, true, single_toggle_colors)
    self.effect_toggle = UIToggleComp.new(contentElemsBinder.effectToggle, true, single_toggle_colors)
    self.hand_toggle = UIToggleComp.new(contentElemsBinder.handToggle, true, single_toggle_colors)

    self.chicken_toggle = UIToggleComp.new(contentElemsBinder.chickenToggle, true, single_toggle_colors)
    self.lizhi_toggle = UIToggleComp.new(contentElemsBinder.liZhiToggle, true, single_toggle_colors)
    self.wish_toggle = UIToggleComp.new(contentElemsBinder.wishToggle, true, single_toggle_colors)
    self.guyi_toggle = UIToggleComp.new(contentElemsBinder.guYiToggle, true, single_toggle_colors)
    self.shang_toogle = UIToggleComp.new(contentElemsBinder.shangToogle, true, single_toggle_colors,function(is_select,idx)
        if is_select then
            local cur_start_point = self:GetStartPoint(self.cur_play)
            local show_str = CommonHelper.SplitNumberByChar(cur_start_point,3,",")
            contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
            contentElemsBinder.shangVal.text = self:GetShangVal(self.cur_play)
            --更多
        else
            contentElemsBinder.shangVal.text = ""
            contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
        end
        self:TheTopShangChange(is_select,self.cur_play)
    end)

    self.jifei_toggle = UIToggleComp.new(contentElemsBinder.jiFeiToogle, true, single_toggle_colors,function (is_select,idx)

        local fuslizhi_go = contentElemsBinder.fuScoreLiZhiToogle.transform.parent.gameObject
        if is_select then
            contentElemsBinder.startPointTip.text =  string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","100","1,000,000")
            fuslizhi_go:SetActive(false)
            self.fuscorelizhi_toggle:SetSelect(false)
        else
            fuslizhi_go:SetActive(true)
            contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
        end

        self:TheJiFeiChange(self.cur_play,is_select)
        self:RefreshItemBg()
    end)

    self.lianZhuang_toggle = UIToggleComp.new(contentElemsBinder.lianZhuangToogle, true, single_toggle_colors,function (is_select,idx)

        self:RefreshLianZhuang(is_select)
        self:RefreshItemBg()
    end)

    self.xirunaru_toggle = UIToggleComp.new(contentElemsBinder.xiRuNanRuToogle, true, single_toggle_colors,function (is_select,idx)

        if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
            if is_select then
                contentElemsBinder.one_point_tabs[3]:SetActive(true)
                local start_point = self:GetStartPoint(self.cur_play)
                if 40000 >= start_point and start_point > 35000 then
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(true)
                    self.one_point_set:SetSelect(2)
                    contentElemsBinder.customOnePointNode:SetActive(false)
                elseif start_point > 40000 then
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(false)
                    self.one_point_set:SetSelect(3)
                    contentElemsBinder.customOnePointNode:SetActive(true)
                    contentElemsBinder.onePointInput.text = start_point
                end
            else
                contentElemsBinder.one_point_tabs[3]:SetActive(false)
                contentElemsBinder.one_point_tabs[1]:SetActive(true)
                contentElemsBinder.one_point_tabs[2]:SetActive(true)
                self.one_point_set:SetSelect(2)
                contentElemsBinder.customOnePointNode:SetActive(false)
            end
        elseif self.cur_play == 4 then
            if is_select then
                contentElemsBinder.one_point_tabs[3]:SetActive(true)
                local start_point = self:GetStartPoint(self.cur_play)
                if 30000 >= start_point and start_point > 25000 then
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(true)
                    self.one_point_set:SetSelect(2)
                    contentElemsBinder.customOnePointNode:SetActive(false)
                elseif start_point > 30000 then
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(false)
                    self.one_point_set:SetSelect(3)
                    contentElemsBinder.customOnePointNode:SetActive(true)
                    contentElemsBinder.onePointInput.text = start_point
                end
            else
                contentElemsBinder.one_point_tabs[3]:SetActive(false)
                contentElemsBinder.one_point_tabs[1]:SetActive(true)
                contentElemsBinder.one_point_tabs[2]:SetActive(true)
                self.one_point_set:SetSelect(2)
                contentElemsBinder.customOnePointNode:SetActive(false)
            end
        else

            if is_select then
                contentElemsBinder.one_point_tabs[3]:SetActive(true)
                local start_point = self:GetStartPoint(self.cur_play)
                if 50000 >= start_point and start_point > 40000 then
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(true)
                    self.one_point_set:SetSelect(2)
                    contentElemsBinder.customOnePointNode:SetActive(false)
                elseif start_point > 50000 then
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(false)
                    self.one_point_set:SetSelect(3)
                    contentElemsBinder.customOnePointNode:SetActive(true)
                    contentElemsBinder.onePointInput.text = start_point
                end
            else
                self.one_point_set:SetSelect(2)
                contentElemsBinder.one_point_tabs[3]:SetActive(false)
                contentElemsBinder.one_point_tabs[1]:SetActive(true)
                contentElemsBinder.one_point_tabs[2]:SetActive(true)
                contentElemsBinder.customOnePointNode:SetActive(false)
            end
        end
    end)

    self.fuscorelizhi_toggle = UIToggleComp.new(contentElemsBinder.fuScoreLiZhiToogle, true, single_toggle_colors)
    
    self.voice_toggle = UIToggleComp.new(contentElemsBinder.voiceToggle,false,single_toggle_colors)
    --- toggle
    self.more_toggle = UIToggleComp.new(contentElemsBinder.moreToogle, false, single_toggle_colors,function(is_select,idx)

        if is_select then
            contentElemsBinder.more:SetActive(true)
            if self.cur_play == 2 then
                contentElemsBinder.height:SetActive(true)
            end
        else
            if self.cur_play == 2 then
                contentElemsBinder.height:SetActive(false)
            end
            contentElemsBinder.more:SetActive(false)
        end
        self:RefreshItemBg()
    end,self)

    --高级选项
    self.hight_level_toggle = UIToggleComp.new(contentElemsBinder.hightLevelToogle, false, single_toggle_colors,function(is_select,idx)
        if is_select then
            contentElemsBinder.height:SetActive(true)
        else
            contentElemsBinder.height:SetActive(false)
        end
    end,self)

    --随机座次
    self.random_toggle = UIToggleComp.new(contentElemsBinder.randomToogle, false, single_toggle_colors)

    self.lipai_toggle = UIToggleComp.new(contentElemsBinder.liPaiToggle, false, single_toggle_colors)

    self.cut_toggle = UIToggleComp.new(contentElemsBinder.cutToggle, false, single_toggle_colors)

    ---场棒
    contentElemsBinder.changBangInputEV.luaFunc = function()
        local input_str = contentElemsBinder.changBangInput.text
        local val = tonumber(input_str) or 0
        local player_count = setting_index_to_setting_val(self.person_set:GetSelectIdx(),person_setting_vals)
        local cal_val = get_chang_bang_val(player_count,val)
        contentElemsBinder.changBangInput.text = cal_val
    end

    --自定义数据验证
    contentElemsBinder.startPointInputEv.luaFunc = function ()    
        local input_str = contentElemsBinder.startPointInput.text
        --二人玩法
        if self.cur_play == 2 then
            local def_val = 150000
            local val = tonumber(input_str) or def_val
            local cal_val = get_startpoint_input_val_twoplayer(val)
            contentElemsBinder.startPointInput.text = cal_val
        else
            local def_val = self.cur_play == 4 and 25000 or 35000
            local val = tonumber(input_str) or def_val
            local is_jifei = self.jifei_toggle:IsSelect()
            local cal_val = get_startpoint_input_val(is_jifei,val)
            self:TheStartPointChange(self.cur_play,cal_val)
            local show_str2 = CommonHelper.SplitNumberByChar(cal_val,3,",")
            contentElemsBinder.onePointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str2,"1,000,000")
            contentElemsBinder.startPointInput.text = cal_val
            contentElemsBinder.shangVal.text = self:GetShangVal(self.cur_play)
        end
    end

    contentElemsBinder.backPointInputEv.luaFunc = function ()
        local input_str = contentElemsBinder.backPointInput.text
        local val = tonumber(input_str) or 0
        local is_top = self.shang_toogle:IsSelect()
        local start_point = self:GetStartPoint(self.cur_play)
        local cal_val = get_backpoint_input_val(is_top,start_point,val)
        contentElemsBinder.backPointInput.text = cal_val
        contentElemsBinder.shangVal.text = self:GetShangVal(self.cur_play)
    end

    contentElemsBinder.onePointInputEv.luaFunc = function ()

        local input_str = contentElemsBinder.onePointInput.text
        local val = tonumber(input_str) or 0
        local start_point = self:GetStartPoint(self.cur_play)
        local cal_val = get_onepoint_input_val(start_point,val)
        contentElemsBinder.onePointInput.text = cal_val
    end

    --场棒input
    UITools.AddInputValueChange(contentElemsBinder.changBangInput.gameObject,function(value)
        local content = contentElemsBinder.changBangInput.text 
        local truely = string.gsub(content, "-", " ")
        contentElemsBinder.changBangInput.text  = truely
    end)

    --house set
    for k, aim in pairs(contentElemsBinder.hoouseInputEvents) do
        aim.luaFunc = function()
            self:CheckAndGetHouseNum()
        end
    end

    -- room_set
    self.room_set = MultiToggleComp.new(contentElemsBinder.room_tabs, 1, multi_toggle_colors,function(is_select,idx)
        if idx == 2 then
            self.voice_toggle:DisableEditor(true)
            self.voice_toggle:SetSelect(false)
            contentElemsBinder.voiceToggleCheck:SetActive(true)
        else
            self.voice_toggle:DisableEditor(false)
            contentElemsBinder.voiceToggleCheck:SetActive(false)
        end
    end)


    --清一色连庄
    self.qingyise_lianzhuang_toggle = UIToggleComp.new(contentElemsBinder.qiSeLianZhuangToogle, false, single_toggle_colors)

    --自摸损
    self.zimo_shun_toggle = UIToggleComp.new(contentElemsBinder.ziMoShunToogle, false, single_toggle_colors)





    --other
    UITools.AddSelfClickHandle(self,uiElemsBinder.closeBtn,self.OnClickClose)
    UITools.AddSelfClickHandle(self,uiElemsBinder.createTipsBtn,self.OnClickCreateTip)
    UITools.AddSelfClickHandle(self,uiElemsBinder.eventMask,self.OnClickClose)
    UITools.AddSelfClickHandle(self,contentElemsBinder.okBtn,self.OnClickOk)
    UITools.AddSelfClickHandle(self,contentElemsBinder.voiceToggleCheck,self.OnClickVoiceToggleCheck)
    UITools.AddSelfClickHandle(self,contentElemsBinder.resetBtn,self.OnClickReSet)


    --Net Event
    Event.AddSelfListener(self, InternalEvt.createFriendMatch, self.OnCreateFriendMatch)
    Event.AddSelfListener(self,NetEvt.cmd_friend_match_action,self.OnFriendMatchAction)
    Event.AddSelfListener(self,InternalEvt.getFriendMatchRule,self.OnGetFriendMatchRule)
    -- tips
    UITools.AddSelfClickHandle(self,contentElemsBinder.tipTips,self.OnClickSettingTip,1)
    UITools.AddSelfClickHandle(self,contentElemsBinder.effectTips,self.OnClickSettingTip,2)
    UITools.AddSelfClickHandle(self,contentElemsBinder.shaojiTips,self.OnClickSettingTip,3)
    UITools.AddSelfClickHandle(self,contentElemsBinder.liZhiTips,self.OnClickSettingTip,4)
    UITools.AddSelfClickHandle(self,contentElemsBinder.wishTips,self.OnClickSettingTip,5)
    UITools.AddSelfClickHandle(self,contentElemsBinder.startPointTips,self.OnClickSettingTip,6)
    UITools.AddSelfClickHandle(self,contentElemsBinder.voiceTips,self.OnClickSettingTip,7)
    UITools.AddSelfClickHandle(self,contentElemsBinder.zimoTips,self.OnClickSettingTip,8)
    UITools.AddSelfClickHandle(self,contentElemsBinder.fanTips,self.OnClickSettingTip,9)
    UITools.AddSelfClickHandle(self,contentElemsBinder.geTips,self.OnClickSettingTip,10)
    UITools.AddSelfClickHandle(self,contentElemsBinder.liTips,self.OnClickSettingTip,11) 
    UITools.AddSelfClickHandle(self,contentElemsBinder.lianZhuangTip,self.OnClickSettingTip,12)
    UITools.AddSelfClickHandle(self,contentElemsBinder.guYiTips,self.OnClickSettingTip,13)

    UITools.AddSelfClickHandle(self,contentElemsBinder.zimoShunTip,self.OnClickSettingTip,16)
    UITools.AddSelfClickHandle(self,contentElemsBinder.qiYiSeLianZhuangTip,self.OnClickSettingTip,15)
end


function M:TheJiFeiChange(cur_play,is_select)
    if is_select then
        if self.start_point_set:GetSelectIdx() == 3 then
            local start_point = self:GetStartPoint(cur_play)
            if start_point < 100 then
                self.contentElemsBinder.startPointInput.text = 100
            end
        end
    end
end

--很麻烦
function M:TheStartPointChange(cur_play,cal_val)

    local contentElemsBinder = self.contentElemsBinder
    local is_top = self.shang_toogle:IsSelect()

    if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
        --西入南入
        local is_xiri_nanru = self.xirunaru_toggle:IsSelect()
        if is_xiri_nanru then
            if 40000 >= cal_val and cal_val > 35000 then
                if self.one_point_set:GetSelectIdx() ~= 3 then
                    self.one_point_set:SetSelect(2)
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(true)
                end
            elseif cal_val > 40000 then
                contentElemsBinder.one_point_tabs[1]:SetActive(false)
                contentElemsBinder.one_point_tabs[2]:SetActive(false)
                contentElemsBinder.onePointInput.text = cal_val
                self.one_point_set:SetSelect(3)
                contentElemsBinder.customOnePointNode:SetActive(true)
            end
            contentElemsBinder.onePointInput.text = cal_val
        end

    elseif cur_play == 4 then

        if is_top then
            --自定义
            if self.back_set:GetSelectIdx() == 3 then
                local back_point = self:GetBackPoint(cur_play)
                if back_point < cal_val then
                    contentElemsBinder.backPointInput.text = cal_val
                end

                if 30000 >= cal_val and cal_val > 25000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                elseif cal_val > 30000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(false)
                else
                    contentElemsBinder.back_tabs[1]:SetActive(true)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                end
            else
                if 30000 >= cal_val and cal_val > 25000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                    self.back_set:SetSelect(2)    
                elseif cal_val > 30000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(false)
                    self.back_set:SetSelect(3)
                    contentElemsBinder.backPointInput.text = cal_val
                    contentElemsBinder.customBackPointNode:SetActive(true)
                else
                    contentElemsBinder.back_tabs[1]:SetActive(true)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                end
            end
            local show_str = CommonHelper.SplitNumberByChar(cal_val,3,",")
            contentElemsBinder.backPointTip.text =  string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
        else
            contentElemsBinder.back_tabs[1]:SetActive(true)
            contentElemsBinder.back_tabs[2]:SetActive(true)
            contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
        end

        --西入南入
        local is_xiri_nanru = self.xirunaru_toggle:IsSelect()
        if is_xiri_nanru then
            if 30000 >= cal_val and cal_val > 25000 then
                if self.one_point_set:GetSelectIdx() ~= 3 then
                    self.one_point_set:SetSelect(2)
                    contentElemsBinder.one_point_tabs[1]:SetActive(false)
                    contentElemsBinder.one_point_tabs[2]:SetActive(true)
                end
              
            elseif cal_val > 30000 then
                contentElemsBinder.one_point_tabs[1]:SetActive(false)
                contentElemsBinder.one_point_tabs[2]:SetActive(false)
                contentElemsBinder.onePointInput.text = cal_val
                self.one_point_set:SetSelect(3)
                contentElemsBinder.customOnePointNode:SetActive(true)
            end
            contentElemsBinder.onePointInput.text = cal_val
        end
    elseif cur_play == 3 then
        if is_top then
             --自定义
            if self.back_set:GetSelectIdx() == 3 then
                local back_point = self:GetBackPoint(cur_play)
                if back_point < cal_val then
                    contentElemsBinder.backPointInput.text = cal_val
                end

                if 50000 >= cal_val and cal_val > 40000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                elseif cal_val > 50000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(false)
                else
                    contentElemsBinder.back_tabs[1]:SetActive(true)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                end
            else
                if 50000 >= cal_val and cal_val > 40000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                    self.back_set:SetSelect(2)    
                elseif cal_val > 50000 then
                    contentElemsBinder.back_tabs[1]:SetActive(false)
                    contentElemsBinder.back_tabs[2]:SetActive(false)
                    self.back_set:SetSelect(3)
                    contentElemsBinder.backPointInput.text = cal_val
                    contentElemsBinder.customBackPointNode:SetActive(true)
                else
                    contentElemsBinder.back_tabs[1]:SetActive(true)
                    contentElemsBinder.back_tabs[2]:SetActive(true)
                end
            end
            local show_str = CommonHelper.SplitNumberByChar(cal_val,3,",")
            contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
        else
            contentElemsBinder.back_tabs[1]:SetActive(true)
            contentElemsBinder.back_tabs[2]:SetActive(true)
            contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
        end
        
         --西入南入
         local is_xiri_nanru = self.xirunaru_toggle:IsSelect()
         if is_xiri_nanru then
             if 50000 >= cal_val and cal_val > 40000 then
                 if self.one_point_set:GetSelectIdx() ~= 3 then
                     self.one_point_set:SetSelect(2)
                     contentElemsBinder.one_point_tabs[1]:SetActive(false)
                     contentElemsBinder.one_point_tabs[2]:SetActive(true)
                 end
               
             elseif cal_val > 50000 then
                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
                 contentElemsBinder.one_point_tabs[2]:SetActive(false)
                 contentElemsBinder.onePointInput.text = cal_val
                 self.one_point_set:SetSelect(3)
                 contentElemsBinder.customOnePointNode:SetActive(true)
             end
             contentElemsBinder.onePointInput.text = cal_val
         end

    end
end

-- function M:TheXiRuNanRuChange(cur_play,xirunaru)

--     local contentElemsBinder = self.contentElemsBinder
--     if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
--         if xirunaru then
--             contentElemsBinder.one_point_tabs[3]:SetActive(true)
--             local start_point = self:GetStartPoint(cur_play)
--             if 35000 >= start_point and start_point > 30000 then
--                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
--                 contentElemsBinder.one_point_tabs[2]:SetActive(true)
--                 self.one_point_set:SetSelect(2)
--                 contentElemsBinder.customOnePointNode:SetActive(false)
--             elseif start_point > 35000 then
--                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
--                 contentElemsBinder.one_point_tabs[2]:SetActive(false)
--                 self.one_point_set:SetSelect(3)
--                 contentElemsBinder.customOnePointNode:SetActive(true)
--                 contentElemsBinder.onePointInput.text = start_point
--             end
--         else
--             contentElemsBinder.one_point_tabs[3]:SetActive(false)
--             contentElemsBinder.one_point_tabs[1]:SetActive(true)
--             contentElemsBinder.one_point_tabs[2]:SetActive(true)
--             contentElemsBinder.customOnePointNode:SetActive(false)
--         end
--     elseif cur_play == 4 then
--         if xirunaru then
--             contentElemsBinder.one_point_tabs[3]:SetActive(true)
--             local start_point = self:GetStartPoint(cur_play)

--             if 30000 >= start_point and start_point > 25000 then
--                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
--                 contentElemsBinder.one_point_tabs[2]:SetActive(true)
--                 self.one_point_set:SetSelect(2)
--                 contentElemsBinder.customOnePointNode:SetActive(false)
--             elseif start_point > 30000 then
--                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
--                 contentElemsBinder.one_point_tabs[2]:SetActive(false)
--                 self.one_point_set:SetSelect(3)
--                 contentElemsBinder.customOnePointNode:SetActive(true)
--                 contentElemsBinder.onePointInput.text = start_point
--             end
--         else
--             contentElemsBinder.one_point_tabs[3]:SetActive(false)
--             contentElemsBinder.one_point_tabs[1]:SetActive(true)
--             contentElemsBinder.one_point_tabs[2]:SetActive(true)
--             contentElemsBinder.customOnePointNode:SetActive(false)
--         end
--     else

--         if xirunaru then
--             contentElemsBinder.one_point_tabs[3]:SetActive(true)
--             local start_point = self:GetStartPoint(cur_play)

--             if 50000 >= start_point and start_point > 40000 then
--                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
--                 contentElemsBinder.one_point_tabs[2]:SetActive(true)
--                 self.one_point_set:SetSelect(2)
--                 contentElemsBinder.customOnePointNode:SetActive(false)
--             elseif start_point > 50000 then
--                 contentElemsBinder.one_point_tabs[1]:SetActive(false)
--                 contentElemsBinder.one_point_tabs[2]:SetActive(false)
--                 self.one_point_set:SetSelect(3)
--                 contentElemsBinder.customOnePointNode:SetActive(true)
--                 contentElemsBinder.onePointInput.text = start_point
--             end
--         else
--             contentElemsBinder.one_point_tabs[3]:SetActive(false)
--             contentElemsBinder.one_point_tabs[1]:SetActive(true)
--             contentElemsBinder.one_point_tabs[2]:SetActive(true)
--             contentElemsBinder.customOnePointNode:SetActive(false)
--         end
--     end
-- end

function M:TheTopShangChange(is_select,cur_play)
    local contentElemsBinder = self.contentElemsBinder
    if is_select then
        local start_pont = self:GetStartPoint(cur_play)
        local back_point = self:GetBackPoint(cur_play)
        if back_point < start_pont then
            contentElemsBinder.backPointInput.text = start_pont
        end

        local cal_val = self:GetStartPoint(self.cur_play)
        local is_top = self.shang_toogle:IsSelect()
        if cur_play == 4 then
        
            if is_top then
                --自定义
                if self.back_set:GetSelectIdx() == 3 then
                    local back_point = self:GetBackPoint(cur_play)
                    if back_point < cal_val then
                        contentElemsBinder.backPointInput.text = cal_val
                    end

                    if 30000 >= cal_val and cal_val > 25000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                    elseif cal_val > 30000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(false)
                    else
                        contentElemsBinder.back_tabs[1]:SetActive(true)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                    end
                else
                    if 30000 >= cal_val and cal_val > 25000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                        self.back_set:SetSelect(2)    
                    elseif cal_val > 30000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(false)
                        self.back_set:SetSelect(3)
                        contentElemsBinder.backPointInput.text = cal_val
                        contentElemsBinder.customBackPointNode:SetActive(true)
                    else
                        contentElemsBinder.back_tabs[1]:SetActive(true)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                    end
                end
                local show_str = CommonHelper.SplitNumberByChar(cal_val,3,",")
                contentElemsBinder.backPointTip.text =  string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
            else
                contentElemsBinder.back_tabs[1]:SetActive(true)
                contentElemsBinder.back_tabs[2]:SetActive(true)
                contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
            end
        else
            if is_top then
                 --自定义
                if self.back_set:GetSelectIdx() == 3 then
                    local back_point = self:GetBackPoint(cur_play)
                    if back_point < cal_val then
                        contentElemsBinder.backPointInput.text = cal_val
                    end

                    if 50000 >= cal_val and cal_val > 40000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                    elseif cal_val > 50000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(false)
                    else
                        contentElemsBinder.back_tabs[1]:SetActive(true)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                    end
                else
                    if 50000 >= cal_val and cal_val > 40000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                        self.back_set:SetSelect(2)    
                    elseif cal_val > 50000 then
                        contentElemsBinder.back_tabs[1]:SetActive(false)
                        contentElemsBinder.back_tabs[2]:SetActive(false)
                        self.back_set:SetSelect(3)
                        contentElemsBinder.backPointInput.text = cal_val
                        contentElemsBinder.customBackPointNode:SetActive(true)
                    else
                        contentElemsBinder.back_tabs[1]:SetActive(true)
                        contentElemsBinder.back_tabs[2]:SetActive(true)
                    end
                end
                local show_str = CommonHelper.SplitNumberByChar(cal_val,3,",")
                contentElemsBinder.backPointTip.text =  string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
            else
                contentElemsBinder.back_tabs[1]:SetActive(true)
                contentElemsBinder.back_tabs[2]:SetActive(true)
                contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
            end
           
        end
    else
        contentElemsBinder.back_tabs[1]:SetActive(true)
        contentElemsBinder.back_tabs[2]:SetActive(true)
    end
end

function M:CheckAndGetHouseNum()
    local nums = {}
    --验证数字合法性
    local playerCount = self.cur_play
    for idx = 1, playerCount do 
        local input = self.contentElemsBinder.houseInputList[idx]
        local val = input.text == "" and 0  or tonumber(input.text)
        if val < -10000 or val > 10000 then
            self.contentElemsBinder.posInputError.text = i18NStr.ORDER_NUMBER_ERROR
            return false
        else
            table.insert(nums,val)
        end
    end

    if playerCount == 3 then
        if not (nums[1] >= nums[2] and nums[2] >= nums[3]) then
            self.contentElemsBinder.posInputError.text = i18NStr.ORDER_RANK_ERROR
            return false,nums
        end
    else
        if not (nums[1] >= nums[2] and nums[2] >= nums[3] and nums[3] >= nums[4]) then
            self.contentElemsBinder.posInputError.text = i18NStr.ORDER_RANK_ERROR
            return false,nums
        end
    end
    self.contentElemsBinder.posInputError.text = ""
    return true,nums
end

function M:SwitchToModel(game_model)

    self.cur_model = game_model
    local contentElemsBinder = self.contentElemsBinder
    if game_model == EnumDefine.GameModeType.Normal then
        --普通
        if self.cur_play == 4 then
            --4人
            self:SwitchToPlayer(4)
            --UI显示处理
            local hide_idx = {
                [6]  = true,

                [11] = true,
                [12] = true,

                [20] = true,
                [28] = true,
            }
            for idx,go in pairs(contentElemsBinder.itembgs or {}) do
                if hide_idx[idx] then
                    go.transform.parent.gameObject:SetActive(false)
                else
                    go.transform.parent.gameObject:SetActive(true)
                end
            end
            local rule = self.friendRoomModel:GetCatchRule(4,game_model)
            if rule then

                if rule.IsNotKeepDealer == true then
                    self:RefreshLianZhuang(false)
                else
                    --可以连庄
                    self:RefreshLianZhuang(true)
                end
            end

        elseif self.cur_play == 3 then
            --3人
            self:SwitchToPlayer(3)
            local hide_idx = {
                [6]  = true,
                [28] = true,

                [11] = true,
                [12] = true,
            }
            for idx,go in pairs(contentElemsBinder.itembgs or {}) do
                if hide_idx[idx] then
                    go.transform.parent.gameObject:SetActive(false)
                else
                    go.transform.parent.gameObject:SetActive(true)
                end
            end

            local rule = self.friendRoomModel:GetCatchRule(3,game_model)
            if rule then

                if rule.IsNotKeepDealer == true then
                    self:RefreshLianZhuang(false)
                else
                    --可以连庄
                    self:RefreshLianZhuang(true)
                end
            end
        end

        contentElemsBinder.room_tabs[1]:SetActive(true)
        contentElemsBinder.room_tabs[2]:SetActive(true)

        contentElemsBinder.person_tabs[1]:SetActive(true)
        contentElemsBinder.person_tabs[2]:SetActive(true)
        contentElemsBinder.person_tabs[3]:SetActive(false)

        contentElemsBinder.number_tabs[1]:SetActive(true)
        contentElemsBinder.number_tabs[2]:SetActive(true)
        contentElemsBinder.number_tabs[3]:SetActive(true)
        self:UpdateThinkName()
    
    elseif game_model == EnumDefine.GameModeType.DirectiveWar then
      
        --UI显示处理
        local show_idx = {
            [1]  = true,
            [2]  = true,
            [3]  = true,
            [4]  = true,
            [5]  = true,

            [7]  = true,
            [8]  = true,
            [9]  = true,
            [10] = true,
            [21] = true,

            [22] = true,
            [24] = true,
            [27] = true,
            [29] = true,
            [31] = true,
            [35] = true,
        }

        for idx,go in pairs(contentElemsBinder.itembgs or {}) do
            if show_idx[idx] then
                go.transform.parent.gameObject:SetActive(true)
            else
                go.transform.parent.gameObject:SetActive(false)
            end
        end

        contentElemsBinder.room_tabs[1]:SetActive(true)
        contentElemsBinder.room_tabs[2]:SetActive(false)

        contentElemsBinder.person_tabs[1]:SetActive(true)
        contentElemsBinder.person_tabs[2]:SetActive(false)
        contentElemsBinder.person_tabs[3]:SetActive(false)

        contentElemsBinder.number_tabs[1]:SetActive(false)
        contentElemsBinder.number_tabs[3]:SetActive(false)
        contentElemsBinder.number_tabs[2]:SetActive(true)

        --指令战
        self:SwitchToPlayer(4,true)

        self:UpdateThinkName(true)
    elseif game_model == EnumDefine.GameModeType.QingYiSeTrial then

        --清一色试炼
        self:SwitchToPlayer(2)

        --UI显示处理
        local show_idx = {
            [1]  = true,
            [2]  = true,
            [3]  = true,
            [5]  = true,
            [6]  = true,
            [7]  = true,
            [8]  = true,

            [11] = true,
            [12] = true,

            [21] = true,
            [28] = true,
            [29] = true,
            [30] = true,
            [34] = true,
            [35] = true,
        }

        --走进来
        --清一色试炼
        for idx,go in pairs(contentElemsBinder.itembgs or {}) do
            if show_idx[idx] then
                go.transform.parent.gameObject:SetActive(true)
            else
                go.transform.parent.gameObject:SetActive(false)
            end
        end

        contentElemsBinder.room_tabs[1]:SetActive(true)
        contentElemsBinder.room_tabs[2]:SetActive(true)

        contentElemsBinder.person_tabs[1]:SetActive(false)
        contentElemsBinder.person_tabs[2]:SetActive(false)
        contentElemsBinder.person_tabs[3]:SetActive(true)
        self:UpdateThinkName()
    end

    self:RefreshItemBg()
end


function M:SwitchToPlayer(num,is_directive)

    local contentElemsBinder = self.contentElemsBinder
    if num == 3 then
        local hide_idx = {
            [6]  = true,
            [28] = true,

            [11] = true,
            [12] = true,
        }
        for idx,go in pairs(contentElemsBinder.itembgs or {}) do
            if hide_idx[idx] then
                go.transform.parent.gameObject:SetActive(false)
            else
                go.transform.parent.gameObject:SetActive(true)
            end
        end
    elseif num == 4 and not is_directive then
        local hide_idx = {
            [6]  = true,
            [20] = true,
            [28] = true,

            [11] = true,
            [12] = true,
        }
        for idx,go in pairs(contentElemsBinder.itembgs or {}) do
            if hide_idx[idx] then
                go.transform.parent.gameObject:SetActive(false)
            else
                go.transform.parent.gameObject:SetActive(true)
            end
        end
    end

    self.cur_play = num
    local config = ui_txt_show[num]
    if self.cur_play == 2 then
        local lans = {"150000","150000",i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6}
        self.start_point_set:UpdateName(lans)
    elseif is_directive then
        local lans = {"30000","35000",i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6}
        self.start_point_set:UpdateName(lans)
    else
        self.start_point_set:UpdateName(config.start_points)
    end

    self.back_set:UpdateName(config.back_points)

    if is_directive then
        self.one_point_set:UpdateName({"35000","40000",i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6})
    else
        self.one_point_set:UpdateName(config.one_points)
    end

    self.house_set:UpdateName(config.house_set)
    local strs = {}
    for k,v in pairs(config.treasure_set) do
        table.insert(strs,i18NStr[v])
    end
    self.treasure_set:UpdateName(strs)
    contentElemsBinder.start_point_tabs[2]:SetActive(num == 4)
    --12  很难维护这里
    self:RefreshItemBg()
    contentElemsBinder.houseInputList[4].transform.parent.gameObject:SetActive(num == 4)
    local house_set_cfg = num == 3 and house_setting_custom_default3 or house_setting_custom_default4
    for k,v in pairs(house_set_cfg) do
        contentElemsBinder.houseInputList[k].text = v 
    end
    --切换规则
    local mode = is_directive and EnumDefine.GameModeType.DirectiveWar or 0
    if num == 2 then
        mode = EnumDefine.GameModeType.QingYiSeTrial 
    end
    local rule = self.friendRoomModel:GetCatchRule(num,mode)
    if rule then
        self:RefreshRoomInfo(rule,true)
    end
    --設置默認值
    if num == 4 then
        --指令战，默认值
        if is_directive then
            if self.start_point_set:GetSelectIdx() ~= 3 then
                contentElemsBinder.startPointInput.text = 30000
            end
        else
            if self.start_point_set:GetSelectIdx() ~= 3 then
                contentElemsBinder.startPointInput.text = 25000
            end
        end
    elseif num == 3 then
        if self.start_point_set:GetSelectIdx() ~= 3 then
            contentElemsBinder.startPointInput.text = 35000
        end

    elseif num == 2 then
        if self.start_point_set:GetSelectIdx() ~= 3 then
            contentElemsBinder.startPointInput.text = 50000
        end
    end
end

function M:RefreshItemBg()
    local idx = 1
    local more_range = {8,21}
    local is_more_open = self.contentElemsBinder.more.activeSelf
    for i = 1,#self.contentElemsBinder.itembgs do
        local bg = self.contentElemsBinder.itembgs[i]
        if is_more_open then
            if bg.transform.parent.gameObject.activeSelf then
                idx = idx + 1
                bg:SetActive( idx % 2 == 0  )
            end
        else
            if not (i >= more_range[1] and i <= more_range[2]) then
                if bg.transform.parent.gameObject.activeSelf then
                    idx = idx + 1
                    bg:SetActive( idx % 2 == 0  )
                end
            end
        end
    end
end


--设置房间信息
function M:RefreshRoomInfo(room_info,ignore_room_set)

    if room_info == nil then
        return nil
    end
    local cur_play = self.cur_play

    local cur_set_idx = setting_val_to_setting_index(room_info.GameMode,model_setting_vals)
    if not ignore_room_set then
        --忽略设置
        self.models_set:SetSelect(cur_set_idx)
    end

    self.person_set:SetSelect(setting_val_to_setting_index(room_info.playerCount,person_setting_vals))
    self.number_set:SetSelect(setting_val_to_setting_index(room_info.round,number_setting_vals))

    if room_info.GameMode == EnumDefine.GameModeType.DirectiveWar then
        self.think_set:SetSelect(setting_think_val_to_index(room_info.operFixedTime,room_info.operVarTime,directive_think_setting_vals))  
    else
        self.think_set:SetSelect(setting_think_val_to_index(room_info.operFixedTime,room_info.operVarTime,think_setting_vals))  
    end

    self:SetStartPoint(room_info.initialPoints,cur_play)
    self:SetBackPoint(room_info.minimumPoints,cur_play)
    self:SetOneNeedPoint(room_info.fristReqPoints,cur_play,room_info.GameMode == EnumDefine.GameModeType.DirectiveWar)
    --顺位马
    local house_set_idx = setting_house_val_to_index(room_info.orderPoints,house_setting_vals[cur_play])
    self.house_set:SetSelect(house_set_idx)

    if house_set_idx == 3 then
        --自定义
        self.contentElemsBinder.customPosNode:SetActive(true)
        for idx,input in pairs(self.contentElemsBinder.houseInputList) do
            local val = room_info.orderPoints[idx]
            if val then
                input.transform.parent.gameObject:SetActive(true)
                input.text = val
            else
                input.transform.parent.gameObject:SetActive(false)
            end
        end
        self:CheckAndGetHouseNum()
    else
        self.contentElemsBinder.customPosNode:SetActive(false)
    end
    self.treasure_set:SetSelect(setting_val_to_setting_index(room_info.numRedCard,treasure_setting_vals[cur_play]))

    self.eat_toggle:SetSelect(room_info.IsChiDuan)
    self.tip_toggle:SetSelect(room_info.IsConvenientTips)
    self.chicken_toggle:SetSelect(room_info.IsShaoJi)
    self.hand_toggle:SetSelect(not room_info.IsNotShowHand)
    self.effect_toggle:SetSelect(not room_info.IsNotEffect)
    self.lizhi_toggle:SetSelect(room_info.IsKaiLiZhi)
    self.wish_toggle:SetSelect(room_info.IsLuck)
    self.guyi_toggle:SetSelect(room_info.IsOpenGuFang)

    self.more_toggle:SetSelect(room_info.IsMoreoptions)
    self.shang_toogle:SetSelect(room_info.isTopReward)
    self.voice_toggle:SetSelect(room_info.IsOpenVoice)

    self.xirunaru_toggle:SetSelect(room_info.IsNanXiRu)
    self.jifei_toggle:SetSelect(room_info.isKnock)
    self.fuscorelizhi_toggle:SetSelect(room_info.IsMinusRiichi)
    self.random_toggle:SetSelect(room_info.IsRandSeat)
    self.lipai_toggle:SetSelect(room_info.IsAutoLi)
    self.lianZhuang_toggle:SetSelect(not room_info.IsNotKeepDealer)
    self.qingyise_lianzhuang_toggle:SetSelect(not room_info.IsNotKeepDealer)
    self.zimo_shun_toggle:SetSelect(room_info.ThreeZiMoType == 0)

    if not ignore_room_set then
        local room_val = setting_val_to_setting_index(room_info.RoomType,room_set_vals)
        self.room_set:SetSelect(room_val)
        if room_val == 1 then
            self.contentElemsBinder.voiceToggleCheck:SetActive(false)
            self.voice_toggle:DisableEditor(false)
        else
            self.contentElemsBinder.voiceToggleCheck:SetActive(true)
            self.voice_toggle:DisableEditor(true)
        end
    else
        --如果当前，公共房间开启，这时候要关闭，聊天
        local room_select_idx = self.room_set:GetSelectIdx()
        if room_select_idx == 2 then
            self.voice_toggle:SetSelect(false)
            self.contentElemsBinder.voiceToggleCheck:SetActive(true)
            self.voice_toggle:DisableEditor(true)
        else
            self.contentElemsBinder.voiceToggleCheck:SetActive(false)
            self.voice_toggle:DisableEditor(false)
        end
    end
    
    self.cards_set:SetSelect(setting_val_to_setting_index(room_info.CardType,cards_setting_vals))
    local item_xirunanru = self.contentElemsBinder.xiRuNanRuToogle.transform.parent.gameObject
    if cur_play ~= 2 then
        if room_info.round == 3 then
            item_xirunanru:SetActive(false)
        else
            item_xirunanru:SetActive(true)
        end
    end
   
    --场棒START------------------------
    self.contentElemsBinder.changBangInput.text = room_info.changBang or 0 
    if room_info.playerCount == 4 then
        self.contentElemsBinder.changeBangInputTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,300,0,"15,000")
    else
        self.contentElemsBinder.changeBangInputTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,200,0,"10,000")
    end
    --场棒END--------------------------
    
    if cur_play == 3 then
        --割目
        self.zimo_set:SetSelect(setting_val_to_setting_index(room_info.ThreeZiMoType,zimo_set_vals))
    end  
    --番缚
    self.fan_set:SetSelect(setting_val_to_setting_index(room_info.FangFu,fan_setting_vals))
    self.cut_toggle:SetSelect(room_info.IsGeMu)

    --视乎没关系
    if setting_val_to_setting_index(room_info.initialPoints,start_point_setting_vals[cur_play]) == 2 and cur_play == 4 then   
        self.contentElemsBinder.back_tabs[1]:SetActive(false)
        self.back_set:SetSelect(2)
    end

    if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
        --指令战需要区分
        --是否不能连庄（？？）
        if room_info.IsNotKeepDealer == true then
            self:RefreshLianZhuang(false)
        else
            --可以连庄
            self:RefreshLianZhuang(true)
        end
        --西入南入
    elseif  self.cur_model == EnumDefine.GameModeType.Normal then
        self:RefreshLianZhuang(not room_info.IsNotKeepDealer)
    end


    if room_info.IsMoreoptions ~= nil then
        self.more_toggle:SetSelect(room_info.IsMoreoptions)
        self.contentElemsBinder.more:SetActive(room_info.IsMoreoptions)
        if cur_play == 2 then
            self.contentElemsBinder.height:SetActive(room_info.IsMoreoptions)
        end
    end

    if room_info.IsAdvancedOptions ~= nil then
        self.hight_level_toggle:SetSelect(room_info.IsAdvancedOptions)
        if cur_play ~= 2 then
            self.contentElemsBinder.height:SetActive(room_info.IsAdvancedOptions)
        end
    end

    local contentElemsBinder = self.contentElemsBinder
    if room_info.IsNanXiRu == false then
        contentElemsBinder.one_point_tabs[3]:SetActive(false)
        --选中35000
        if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
            self.one_point_set:SetSelect(2)
            contentElemsBinder.customOnePointNode:SetActive(false)
        end
    end

    
    if room_info.isKnock then
        local aim_go = contentElemsBinder.fuScoreLiZhiToogle.transform.parent.gameObject
        aim_go:SetActive(false)
    end

    if cur_play == 2 then
        contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","50,000","1,000,000")
    else
        if room_info.isKnock then
            contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","100","1,000,000")
        else
           contentElemsBinder.startPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
        end
    end

    if room_info.isTopReward then
        local show_str = CommonHelper.SplitNumberByChar(room_info.initialPoints,3,",")
        contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str,"1,000,000")
        contentElemsBinder.shangVal.text = self:GetShangVal(cur_play)
    else
        contentElemsBinder.shangVal.text = ""
        contentElemsBinder.backPointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100","-500,000","1,000,000")
    end

    local show_str2 = CommonHelper.SplitNumberByChar(room_info.initialPoints,3,",")
    contentElemsBinder.onePointTip.text = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,"100",show_str2,"1,000,000")
    self:RefreshItemBg()
end

function M:RefreshLianZhuang(flag)

    local hide_idx = {
        [15]  = true,
        [16] = true,
    }
    for idx,go in pairs(self.contentElemsBinder.itembgs or {}) do
        if hide_idx[idx] then
            go.transform.parent.gameObject:SetActive(flag)
        end
    end
end

--取消订阅时间
function M:OnUnInitEvent()
    Event.RemoveSelfListener(self)
end

function M:OnCloseSelf(go,refresh)
 
    self.timerTable:Append(function()
        self.uiElemsBinder.animator:Play("close_common")
        self:DelayClose(GameParam.NormalPopDelayTime)
    end,0,1)

    if refresh and self.is_reset then
        self.friendRoomModel:getFriendMatchRule()
    end
end

function M:OnClickClose()
    local cur_set_str = self:OnClickOk(nil,true)
    if self.is_change_rule and cur_set_str ~= self.enter_set_str and (not self.disable_edit) then
        local str = i18NStr.FREND_ROOM_CHANGE_RULE_TIPS
        CommonHelper.ShowConfirm(str,function ()
            self:OnCloseSelf(nil,true)
        end)
        return 
    end
    self:OnCloseSelf(nil,true)
end

function M:OnClickReSet()
    local rule = self.friendRoomModel:ResetRule(self.cur_play,self.cur_model)
    if rule == nil then
        return
    end
    self.is_reset = true
    self:RefreshRoomInfo(rule) 
end

function M:OnClickVoiceToggleCheck()
    CommonHelper.ShowTips(i18NStr.FRIEND_ROOM_PUBLIC_BAN_CHAT)
end

function M:OnClickCreateTip(go)

    CommonHelper.ShowNormalTips(i18NStr.FREND_ROOM_CREATE_TIP)
end

--获取起始点数
function M:GetStartPoint(cur_play)

    if self.start_point_set:GetSelectIdx() == 3 then
        local num_str = self.contentElemsBinder.startPointInput.text or 0
        return tonumber(num_str)
    else
        local setting = start_point_setting_vals
        if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
            setting = directive_start_point_setting_vals
        end
       return setting_index_to_setting_val(self.start_point_set:GetSelectIdx(),setting[cur_play])
    end
end

function M:GetShangVal(cur_play)

    if cur_play == 2 then
        return ""
    end
    local start_point = self:GetStartPoint(cur_play)
    local back_point = self:GetBackPoint(cur_play)
    local get_val = (back_point - start_point) / 1000 * cur_play
    local res = self:NumRound(get_val)
    return res
end

function M:NumRound(num)
    local strNum = tostring(num)
    local dotIndex = string.find(strNum, "%.")
    if dotIndex then
        return tonumber(string.sub(strNum, 1, dotIndex + 2))
    else
        return num
    end
end

--设置起始点数
function M:SetStartPoint(val,cur_play)
    local select_idx = 3
    local settings = start_point_setting_vals[cur_play]
    if self.cur_model == EnumDefine.GameModeType.DirectiveWar then
        settings = directive_start_point_setting_vals[cur_play]
    end
    for k,v in ipairs(settings) do
        if v == val then
            select_idx =  k
            break
        end
    end
    local contentElemsBinder = self.contentElemsBinder
    self.start_point_set:SetSelect(select_idx)
    if select_idx == 3 then
        contentElemsBinder.customStartPointNode:SetActive(true)
        contentElemsBinder.startPointInput.text = val
    else
        contentElemsBinder.customStartPointNode:SetActive(false)
    end
end

--获取返点数
function M:GetBackPoint(cur_play)

    if self.back_set:GetSelectIdx() == 3 then
        local num_str = self.contentElemsBinder.backPointInput.text or 0
        return tonumber(num_str)
    else
       return setting_index_to_setting_val(self.back_set:GetSelectIdx(),back_setting_vals[cur_play])
    end
end

--设置返点数
function M:SetBackPoint(val,cur_play)
    

    if cur_play == 2 then
        return
    end

    local select_idx = 3
    local settings = back_setting_vals[cur_play]
    for k,v in ipairs(settings) do
        if v == val then
            select_idx =  k
            break
        end
    end

    local contentElemsBinder = self.contentElemsBinder
    self.back_set:SetSelect(select_idx)
    if select_idx == 3 then
        contentElemsBinder.customBackPointNode:SetActive(true)
        contentElemsBinder.backPointInput.text = val
    else
        contentElemsBinder.customBackPointNode:SetActive(false)
    end
end

--获取一位必要点数
function M:GetOneNeedPoint(cur_play,is_directive)

    if self.one_point_set:GetSelectIdx() == 3 then
        local num_str = self.contentElemsBinder.onePointInput.text or 0
        return tonumber(num_str)
    else
        local setting = one_point_setting_vals[cur_play]
        if is_directive then
            setting = one_point_directive_setting_vals
        end
        return setting_index_to_setting_val(self.one_point_set:GetSelectIdx(),setting)
    end
end

--设置一位必要点数
function M:SetOneNeedPoint(val,cur_play,is_directive)
    if cur_play == 2 then
        return 
    end
    local select_idx = 3
    if is_directive then
        local settings = one_point_directive_setting_vals
        for k,v in ipairs(settings) do
            if v == val then
                select_idx =  k
                break
            end
        end
    else
        local settings = one_point_setting_vals[cur_play]
        for k,v in ipairs(settings) do
            if v == val then
                select_idx =  k
                break
            end
        end
    end

    local contentElemsBinder = self.contentElemsBinder
    self.one_point_set:SetSelect(select_idx)
    if select_idx == 3 then
        contentElemsBinder.one_point_tabs[3]:SetActive(true)
        contentElemsBinder.customOnePointNode:SetActive(true)
        contentElemsBinder.onePointInput.text = val
    else
        contentElemsBinder.customOnePointNode:SetActive(false)
    end

    
end

function M:OnClickOk(go,is_get_cur_set_str)

    local data = {}
    local cur_play = self.cur_play
    local mode = setting_index_to_setting_val(self.models_set:GetSelectIdx(),model_setting_vals)
    --二麻
    if mode == 1 then
        data.GameMode = mode
        data.playerCount = setting_index_to_setting_val(self.person_set:GetSelectIdx(),person_setting_vals)
        data.operFixedTime = setting_index_to_setting_val(self.think_set:GetSelectIdx(),think_setting_vals).operFixedTime
        data.operVarTime = setting_index_to_setting_val(self.think_set:GetSelectIdx(),think_setting_vals).operVarTime
        data.initialPoints = self:GetStartPoint(cur_play)
        data.IsNotShowHand = not self.hand_toggle:IsSelect()
        data.IsNotEffect = not self.effect_toggle:IsSelect()
        data.IsMoreoptions = self.more_toggle:IsSelect()
        data.IsRandSeat = self.random_toggle:IsSelect()
        data.IsAutoLi = self.lipai_toggle:IsSelect()
        data.IsOpenVoice = self.voice_toggle:IsSelect()
        data.CardType = setting_index_to_setting_val(self.cards_set:GetSelectIdx(),cards_setting_vals)
        data.RoomType = setting_index_to_setting_val(self.room_set:GetSelectIdx(),room_set_vals)
        data.IsOpenGuFang = self.guyi_toggle:IsSelect()
        data.IsNotKeepDealer = not self.qingyise_lianzhuang_toggle:IsSelect()
        data.ThreeZiMoType = self.zimo_shun_toggle:IsSelect() and 0 or 1
    elseif mode == 2 then
        --指令战
        local rule = self.friendRoomModel:GetCatchRule(4,EnumDefine.GameModeType.DirectiveWar)
        data = TableUtil.CloneTable(rule)
        data.GameMode = mode
        data.playerCount = setting_index_to_setting_val(self.person_set:GetSelectIdx(),person_setting_vals)
        data.RoomType = setting_index_to_setting_val(self.room_set:GetSelectIdx(),room_set_vals)
        data.round = setting_index_to_setting_val(self.number_set:GetSelectIdx(),number_setting_vals)
        data.operFixedTime = setting_index_to_setting_val(self.think_set:GetSelectIdx(),directive_think_setting_vals).operFixedTime
        data.operVarTime = setting_index_to_setting_val(self.think_set:GetSelectIdx(),directive_think_setting_vals).operVarTime
        data.initialPoints = self:GetStartPoint(cur_play)
        data.IsNotShowHand = not self.hand_toggle:IsSelect()
        data.IsNotEffect = not self.effect_toggle:IsSelect()
        data.IsMoreoptions = self.more_toggle:IsSelect()
        data.IsRandSeat = self.random_toggle:IsSelect()
        data.IsOpenVoice = self.voice_toggle:IsSelect()
        data.isKnock = self.jifei_toggle:IsSelect()
        data.IsAdvancedOptions = self.hight_level_toggle:IsSelect()
        data.IsMinusRiichi = self.fuscorelizhi_toggle:IsSelect()
        data.IsConvenientTips = self.tip_toggle:IsSelect()
        data.IsNotKeepDealer = not self.lianZhuang_toggle:IsSelect()
        data.IsNanXiRu = self.xirunaru_toggle:IsSelect()
        data.fristReqPoints = self:GetOneNeedPoint(cur_play,true)
        data.minimumPoints = data.initialPoints
        if data.initialPoints == 30000 then
            data.minimumPoints = 35000
        end
        if data.initialPoints == 35000 then
            data.minimumPoints = 40000
        end
    else

        data.GameMode = mode
        data.playerCount = setting_index_to_setting_val(self.person_set:GetSelectIdx(),person_setting_vals)
        data.round = setting_index_to_setting_val(self.number_set:GetSelectIdx(),number_setting_vals)
        data.operFixedTime = setting_index_to_setting_val(self.think_set:GetSelectIdx(),think_setting_vals).operFixedTime
        data.operVarTime = setting_index_to_setting_val(self.think_set:GetSelectIdx(),think_setting_vals).operVarTime
        data.initialPoints = self:GetStartPoint(cur_play)
        data.minimumPoints = self:GetBackPoint(cur_play)
        data.fristReqPoints = self:GetOneNeedPoint(cur_play)

        local house_set_idx = self.house_set:GetSelectIdx()
        if house_set_idx == 3 then
    
            local ok, nums = self:CheckAndGetHouseNum()
            if ok then
                data.orderPoints = nums
            else
                -- 滚动到这个位置
                self.contentElemsBinder.scrollView.verticalNormalizedPosition = 0.7
                return 
            end
        else
            data.orderPoints = setting_index_to_setting_val(house_set_idx,house_setting_vals[cur_play])
        end
        data.numRedCard = setting_index_to_setting_val(self.treasure_set:GetSelectIdx(),treasure_setting_vals[cur_play])
        data.IsChiDuan = self.eat_toggle:IsSelect()
        data.IsConvenientTips = self.tip_toggle:IsSelect()
        data.IsShaoJi = self.chicken_toggle:IsSelect()
        data.IsNotShowHand = not self.hand_toggle:IsSelect()
        data.IsNotEffect = not self.effect_toggle:IsSelect()
        data.IsKaiLiZhi = self.lizhi_toggle:IsSelect()
        data.IsLuck = self.wish_toggle:IsSelect()
        data.IsOpenGuFang = self.guyi_toggle:IsSelect()
        data.IsMoreoptions = self.more_toggle:IsSelect()
        data.isTopReward = self.shang_toogle:IsSelect()
        data.IsOpenVoice = self.voice_toggle:IsSelect()
        data.changBang = self.contentElemsBinder.changBangInput.text or 0
        data.isKnock = self.jifei_toggle:IsSelect()
        data.IsNanXiRu = self.xirunaru_toggle:IsSelect()
        data.IsMinusRiichi = self.fuscorelizhi_toggle:IsSelect()
        data.IsRandSeat = self.random_toggle:IsSelect()
        data.IsAdvancedOptions = self.hight_level_toggle:IsSelect()
        data.IsNotKeepDealer = not self.lianZhuang_toggle:IsSelect()
        data.RoomType = setting_index_to_setting_val(self.room_set:GetSelectIdx(),room_set_vals)
        if cur_play == 3 then
            --割目--自摸损--番缚
            data.IsGeMu = self.cut_toggle:IsSelect()
            data.ThreeZiMoType = setting_index_to_setting_val(self.zimo_set:GetSelectIdx(),zimo_set_vals)
            data.FangFu = setting_index_to_setting_val(self.fan_set:GetSelectIdx(),fan_setting_vals)
        else
            data.IsGeMu = self.cut_toggle:IsSelect()
            data.ThreeZiMoType = nil
            data.FangFu = setting_index_to_setting_val(self.fan_set:GetSelectIdx(),fan_setting_vals)
        end
    end
    --这里返回设置的str ,用于保存设置判断
    if is_get_cur_set_str then
        return TableUtil.ToStr(data)
    end

    -- --设置
    if self.is_change_rule and self.room_id then
        --改规则
        self.friendRoomModel:friendPlayerAction(self.room_id,FMAction.ChangeRule,nil,data)
    else
        self.friendRoomModel:createFriendMatch(data)
    end
end

function M:OnClickSettingTip(go,k)

  local tip = i18NStr["FRIEND_ROOM_CREATE_TIP_"..k]
  UIHelper.ShowView(UIViewDef.LeftDirectTips, tip, go.transform.position)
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

function M:DisableCompEditor()

    self.room_set:DisableEditor(true)
    self.person_set:DisableEditor(true)
    self.number_set:DisableEditor(true)
    self.think_set:DisableEditor(true)
    self.start_point_set:DisableEditor(true)
    self.back_set:DisableEditor(true)
    self.one_point_set:DisableEditor(true)
    self.house_set:DisableEditor(true)
    self.treasure_set:DisableEditor(true)
    self.eat_toggle:DisableEditor(true)
    self.tip_toggle:DisableEditor(true)
    self.chicken_toggle:DisableEditor(true)
    self.hand_toggle:DisableEditor(true)
    self.effect_toggle:DisableEditor(true)
    self.lizhi_toggle:DisableEditor(true)
    self.wish_toggle:DisableEditor(true)
    self.guyi_toggle:DisableEditor(true)
    self.shang_toogle:DisableEditor(true)
    self.voice_toggle:DisableEditor(true)
    self.cut_toggle:DisableEditor(true)
    self.fan_set:DisableEditor(true)
    self.zimo_set:DisableEditor(true)
    self.jifei_toggle:DisableEditor(true)
    self.xirunaru_toggle:DisableEditor(true)
    self.fuscorelizhi_toggle:DisableEditor(true)
    self.random_toggle:DisableEditor(true)
    self.cards_set:DisableEditor(true)
    self.models_set:DisableEditor(true)
    self.lipai_toggle:DisableEditor(true)
    self.lianZhuang_toggle:DisableEditor(true)
    self.qingyise_lianzhuang_toggle:DisableEditor(true)
    self.zimo_shun_toggle:DisableEditor(true)

    --禁用
    self.contentElemsBinder.changBangInput.interactable = false
    self.contentElemsBinder.startPointInput.interactable = false
    self.contentElemsBinder.backPointInput.interactable = false
    self.contentElemsBinder.onePointInput.interactable = false
    self.contentElemsBinder.voiceToggleCheck:SetActive(false)
    
    for k,v in pairs(self.contentElemsBinder.houseInputList) do
        v.interactable = false
    end
end

function M:OnCreateFriendMatch(room_id, req_data)

    local room_id = room_id
    self.friendRoomModel:enterFriendMatch(room_id)
    CommonHelper.ShowTips(i18NStr.ROOM_CREATE_SUCCESS)
    self:OnCloseSelf()
end

function M:OnFriendMatchAction(data)

    if data and data.action == FMAction.ChangeRule then
        CommonHelper.ShowTips(i18NStr.ROOM_RULE_CHANGE_SUCCESS)
        self:OnCloseSelf()
    end
end

function M:OnGetFriendMatchRule(rules,req_data)
    local rule = self.friendRoomModel:GetLastCreateRule()
    if rule then
        self.cur_play = rule.playerCount
        if self.cur_play == EnumDefine.PlayerCount.Two then
            rule.GameMode = EnumDefine.GameModeType.QingYiSeTrial
        end
        if rule.GameMode then
            self:SwitchToModel(rule.GameMode)
        end
        self:RefreshRoomInfo(rule)
    else
        self.cur_play = default_setting_vals.playerCount
        self:RefreshRoomInfo(default_setting_vals)
    end
end

function M:UpdateThinkName(is_directive)

    if is_directive then
        self.think_set:UpdateName({"5+20"..i18NStr.COMMON_NAME_SECOND,"10+30"..i18NStr.COMMON_NAME_SECOND,"15+40"..i18NStr.COMMON_NAME_SECOND,"20+50"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
    else
        self.think_set:UpdateName({"3+5"..i18NStr.COMMON_NAME_SECOND,"5+10"..i18NStr.COMMON_NAME_SECOND,"5+20"..i18NStr.COMMON_NAME_SECOND,"60+0"..i18NStr.COMMON_NAME_SECOND,"300+0"..i18NStr.COMMON_NAME_SECOND})
    end
end

function M:UpdateLanguage()

    local toggle_open_close_names = {i18NStr.TOURNAMENT_CREATE_OPEN, i18NStr.TOURNAMENT_CREATE_CLOSE}
    local more_open_close_names = {i18NStr.FRIEND_ROOM_CREATE_OPTION_1.."       ","       "..i18NStr.FRIEND_ROOM_CREATE_OPTION_2}
    local uiElemsBinder = self.uiElemsBinder
    local contentElemsBinder = CommonHelper.GetUIElemBinder(uiElemsBinder.contentList)
    LocalizationUtil.UpdateUILanguage(contentElemsBinder,self.uiResLoaderCmptCache)
    self:UpdateThinkName()
    self.number_set:UpdateName({i18NStr.TOURNAMENT_CREATE_ROUND_1, i18NStr.TOURNAMENT_CREATE_ROUND_2, i18NStr.TOURNAMENT_CREATE_ROUND_3})
    self.treasure_set:UpdateName({i18NStr.TOURNAMENT_CREATE_BAO_NUM_1, i18NStr.TOURNAMENT_CREATE_BAO_NUM_2, i18NStr.TOURNAMENT_CREATE_BAO_NUM_3})
    self.person_set:UpdateName({i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_4,i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_3,i18NStr.TOURNAMENT_CREATE_PLAYER_COUNT_2})
    self.fan_set:UpdateName({i18NStr.FRIEND_ROOM_FAN_1,i18NStr.FRIEND_ROOM_FAN_2,i18NStr.FRIEND_ROOM_FAN_4,i18NStr.FRIEND_ROOM_FAN_FULL,i18NStr.FRIEND_ROOM_FAN_CLEAR})
    self.cards_set:UpdateName({i18NStr.GUIDE_MJ_WANZI,i18NStr.GUIDE_MJ_SUOZI,i18NStr.GUIDE_MJ_TONGZI})
    self.models_set:UpdateName({i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,i18NStr.activity_afterschool_title_002,i18NStr.act_lycoris_game_title_001})
    self.more_toggle:UpdateName(more_open_close_names)
    self.eat_toggle:UpdateName(toggle_open_close_names)
    self.tip_toggle:UpdateName(toggle_open_close_names)
    self.chicken_toggle:UpdateName(toggle_open_close_names)
    self.hand_toggle:UpdateName(toggle_open_close_names)
    self.effect_toggle:UpdateName(toggle_open_close_names)
    self.lizhi_toggle:UpdateName(toggle_open_close_names)
    self.wish_toggle:UpdateName(toggle_open_close_names)
    self.guyi_toggle:UpdateName(toggle_open_close_names)
    self.shang_toogle:UpdateName(toggle_open_close_names)
    self.voice_toggle:UpdateName(toggle_open_close_names)
    self.cut_toggle:UpdateName(toggle_open_close_names)
    self.random_toggle:UpdateName(toggle_open_close_names) 
    self.hight_level_toggle:UpdateName(more_open_close_names)
    self.lipai_toggle:UpdateName(toggle_open_close_names)
    self.lianZhuang_toggle:UpdateName(toggle_open_close_names)
    self.room_set:UpdateName({i18NStr.FRIEND_ROOM_PRIVATE_CREATE,i18NStr.FRIEND_ROOM_PUBLIC_CREATE})
    self.zimo_set:UpdateName({i18NStr.TOURNAMENT_CREATE_CAL_SCORE_1, i18NStr.TOURNAMENT_CREATE_CAL_SCORE_2})
    self.qingyise_lianzhuang_toggle:UpdateName(toggle_open_close_names)
    self.zimo_shun_toggle:UpdateName(toggle_open_close_names)

    if LocalizationUtil.GetLanguage() == LanguageType.English then
        for k,v in pairs(contentElemsBinder.lan_txt) do
            v.fontSize = 33
        end
    else
        for k,v in pairs(contentElemsBinder.lan_txt) do
            v.fontSize = 38
        end
    end



    if LocalizationUtil.GetLanguage() == LanguageType.English then
        contentElemsBinder.liTips:GetComponent("RectTransform").anchoredPosition = Vector3.New(296.6,15.6,0)
    elseif LocalizationUtil.GetLanguage() == LanguageType.Korean then
        contentElemsBinder.liTips:GetComponent("RectTransform").anchoredPosition = Vector3.New(253.6,15.6,0)
    else
        contentElemsBinder.liTips:GetComponent("RectTransform").anchoredPosition = Vector3.New(223.6,15.6,0)
    end
    
    for idx,txt in pairs(contentElemsBinder.houseTextList) do
        txt.text = i18NStr["SET_STAGE_TITLE_3_"..(3+idx)]
    end
    contentElemsBinder.reset_txt.text = i18NStr.BUILD_MANAGE_PREFAB_NAME_4
    --tip
end

return M
