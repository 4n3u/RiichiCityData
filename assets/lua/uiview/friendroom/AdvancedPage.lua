local PageBase = require "UIView/Tournament/PageBase"
local SetItem  = require "UIView/Tournament/SetItem"
local M        = class(PageBase)

-- 罚符信息
local default_penaltyInfo = {[1] = {num = 1, pointsCount = 1000 * 3}, [2] = {num = 2, pointsCount = 1500}, [3] = {num = 3, pointsCount = 1000}}
local default_penaltyInfo_3 = {[1] = {num = 1, pointsCount = 1000 * 2}, [2] = {num = 2, pointsCount = 1000}}

local ting_max_val = {
    [1] = 10000,
    [2] = 10000,
    [3] = 10000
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


local matching_settings_4 = {

    type = 4,
    initialPoints     = 25000,               -- 初始点数
    fristReqPoints    = 30000,               -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    IsNanXiRu         = true,                -- 是否能南入或者西入
    isKnock           = true,                -- 是否击飞
    penaltyInfo       = default_penaltyInfo, -- 罚符信息
    orderPoints       = {30, 10, -10, -30},  -- 顺位马
    isTopReward       = true,                -- 是否有头名赏
    numRedCard        = 3,                   -- 赤宝牌数量
    minimumPoints     = 30000,               -- 返点
    IsChiDuan         = true,
    changBang         = 300,
    isMinusRiichi     = false,
    IsAutoLi          = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsShaoJi          = false,               -- 烧鸡
    IsKaiLiZhi        = false,               -- 开立直
    IsGeMu            = false,  
}

-- 段位战设置  3人设置
local matching_settings_3 = {
    type = 4,
    initialPoints     = 35000,                 -- 初始点数
    fristReqPoints    = 40000,                 -- 一位必要点数(该选项代表在有南入/西入规则下，首位需要达到多少分值)
    IsNanXiRu         = true,                  -- 是否能南入或者西入
    isKnock           = true,                  -- 是否击飞
    penaltyInfo       = default_penaltyInfo_3, -- 罚符信息
    orderPoints       = {20, 0, -20},          -- 顺位马
    isTopReward       = true,                  -- 是否有头名赏
    numRedCard        = 2,                     -- 赤宝牌数量
    minimumPoints     = 40000,                 -- 返点
    IsChiDuan         = true,
    threeZiMoType     = 0,                     --计算规则（0：自摸损 1：折半）
    changBang         = 200,
    isMinusRiichi     = false,
    IsAutoLi          = true,
    IsOpenGuFang      = false,               -- 是否开启古役
    IsShaoJi          = false,               -- 烧鸡
    IsKaiLiZhi        = false,               -- 开立直
    IsGeMu            = false,  
}

function M:Init()
    --玩法
    self.friendRoomModel        = GameModules.ModelMgr:GetModel(EModelType.FriendRoom)
    self.play_set               = nil
    self.start_point_set        = nil
    self.back_point_set         = nil
    self.cal_set                = nil
    self.house_set              = nil
    self.shang_set              = nil
    self.xirunaru_set           = nil
    self.one_point_set          = nil
    self.beng_change_set        = nil
    self.chi_bao_set            = nil
    self.jifei_set              = nil
    self.lian_zhuang_set        = nil
    self.shiduan_set            = nil
    self.fu_fen_lizhi_set       = nil
    self.fan_fu_set             = nil
    self.zhuyi_set              = nil
    self.kai_lizhi_set          = nil
    self.shao_ji_set            = nil
    self.ge_mu_set              = nil
    self.gu_yi_set              = nil
    self.li_pai_set             = nil
    self.zimoshun_set           = nil
    self.qie_shang_man_guan_set = nil
    self.public_card_set        = nil
    self.di_point_set           = nil
    self.tai_point_set          = nil
end

function M:RefreshDisplayByPlayerCount(count)
    local cur_model = self.parent.primaryPage:GetCurMode()
    if cur_model == EnumDefine.GameModeType.Seventeen then
        -- 十七步固定使用4人
        count = 4
    end

    if count == 2 then

    elseif count == 3 then
        --赤宝牌区分
        self.chi_bao_set:SetTabValDef({0,2,4})
        self.chi_bao_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CHI_0,i18NStr.TOURNAMENT_CREATE_CHI_2,i18NStr.TOURNAMENT_CREATE_CHI_4})
    elseif count == 4 then
        --赤宝牌区分
        self.chi_bao_set:SetTabValDef({0,3,4})
        self.chi_bao_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CHI_0,i18NStr.TOURNAMENT_CREATE_CHI_3,i18NStr.TOURNAMENT_CREATE_CHI_4})
    end

    if cur_model == EnumDefine.GameModeType.TaiWan then
        local tip = i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS_2
        self.start_point_set:SetInputTip(tip)
    else
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    end
end

function M:InitEvent()
    local elemsBinder = self.elemsBinder
    local lantype = LocalizationUtil.GetLanguage() 
    --玩法设置
    self.play_set = SetItem.new(elemsBinder.playSet,self)
    self.play_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_NAME10)
    self.play_set:SetTabValDef({4,5})
    self.play_set:SetTip(i18NStr.PLAY_RULE_TIP)
    self.play_set:SetTabNames({
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_4,
        i18NStr.TOURNAMENT_CREATE_PLAY_TYPE_6
    })
    --不同的玩法会设置不同的默认值
    self.play_set:BindTabChangeCall(function(idx,elemsBinder)

        if idx == 1 then
            --段位战规则
            local rule = matching_settings_4
            if self.cur_player_count == 3 then
               rule = matching_settings_3
            end
            self:SetSettings(rule)
            self:SetDisable(true)
            self.play_set:SetDisable(false)
        else
            --自定义
            local rule = self.friendRoomModel:GetCatchRule(self.cur_player_count,self.cur_mode)
            if rule == nil then
                rule = TableUtil.CloneTable(matching_settings_4)
                if self.cur_player_count == 3 then
                   rule = TableUtil.CloneTable(matching_settings_3)
                end
            else
                rule = TableUtil.CloneTable(rule)
            end
            rule.type = 5
            self:SetSettings(rule)
            self:SetDisable(false)
            self.play_set:SetDisable(false)
        end
    end)

    --起始点设置
    self.start_point_set = SetItem.new(elemsBinder.startPointSet,self)
    self.start_point_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_5)
    self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    self.start_point_set:BindUnFouceChangeCall(function (val)
        local cur_model = self.parent.primaryPage:GetCurMode()
        if cur_model == EnumDefine.GameModeType.TaiWan then
            local res = self:AutoCorrection(val,-500000,500000,1)
            self.start_point_set:SetInputVal(res)
    
        else
            local res = self:AutoCorrection(val,-500000,1000000,100)
            self.start_point_set:SetInputVal(res)
            self:RefreshShangVal()
            local s_point = self.start_point_set:GetInputNumVal()
            local on_point = self.one_point_set:GetInputNumVal()
            if s_point > on_point then
               self.one_point_set:SetInputVal(res) 
            end
        end
    end)

    --返点设置
    self.back_point_set = SetItem.new(elemsBinder.backPointSet,self)
    self.back_point_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_28)
    self.back_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    self.back_point_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            elemsBinder.input.gameObject:SetActive(true)
          
        else
            elemsBinder.input.gameObject:SetActive(false)
            self.shang_set:SetToggle(false)
        end
        self:RefreshShangVal()
        self:RefreshLayout()
    end)

    self.back_point_set:BindUnFouceChangeCall(function (val)
        local res = self:AutoCorrection(val,-500000,1000000,100)
        self.back_point_set:SetInputVal(res)
        self:RefreshShangVal()
    end)
    
    --計算
    self.cal_set = SetItem.new(elemsBinder.calSet,self)
    self.cal_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_31)
    self.cal_set:SetTabValDef({0,1})
    self.cal_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CAL_SCORE_1,i18NStr.TOURNAMENT_CREATE_CAL_SCORE_2})
    self.cal_set:SetTip(i18NStr.TOURNAMENT_CREATE_3P_COUNT_TIPS)
    
    --顺位马
    self.house_set = SetItem.new(elemsBinder.housePointSet,self)
    self.house_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_10)
    self.house_set:SetItemNames({i18NStr.ORDER_POS_1,i18NStr.ORDER_POS_2,i18NStr.ORDER_POS_3,i18NStr.ORDER_POS_4})
    self.house_set:BindToggleChangeCall(function (is_select,elemsBinder)
        if is_select then
            elemsBinder.inputNode:SetActive(true)
        else
            elemsBinder.inputNode:SetActive(false)
        end
        self:RefreshLayout()
    end)

    self.house_set:BindUnFouceIdxChangeCall(function (idx,val)
        local res = self:AutoCorrection(val,-10000,10000 ,1)
        self.house_set:SetInputValByIdx(idx,res)

        local val1 = self.house_set:GetInputNumByIdx(1)
        local val2 = self.house_set:GetInputNumByIdx(2)
        local val3 = self.house_set:GetInputNumByIdx(3)
        local val4 = self.house_set:GetInputNumByIdx(4)
        if val1 >= val2 and val2 >= val3 and val3 >= val4 then
            self.house_set:SetInputTip("")
        else
            if self.cur_player_count == 4 then
                self.house_set:SetInputTip(i18NStr.ORDER_RANK_ERROR)
            else
                self.house_set:SetInputTip(i18NStr.ORDER_RANK_ERROR_3)
            end
        end
    end)
    self.house_set:SetInputTip("")

    --头名赏
    self.shang_set = SetItem.new(elemsBinder.shangSet,self)
    self.shang_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_11)
    self.shang_set:BindToggleChangeCall(function(is_select)
        if is_select then
            self.back_point_set:SetToggle(true,true)
        end
        self:RefreshShangVal()
    end)

    --西入南入
    self.xirunaru_set = SetItem.new(elemsBinder.xiRuNanRuSet,self)
    self.xirunaru_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_9)
    self.xirunaru_set:BindToggleChangeCall(function (is_select)
        if is_select then
            self.one_point_set:SetActive(true)
        else
            self.one_point_set:SetActive(false)
        end
    end)

    --1位必要点数
    self.one_point_set = SetItem.new(elemsBinder.onePointSet,self)
    self.one_point_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_6)
    self.one_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
    self.one_point_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_6)
    self.one_point_set:BindUnFouceChangeCall(function (val)
        local start_point = self.start_point_set:GetInputNumVal()
        local res = self:AutoCorrection(val,start_point,1000000,100)
        self.one_point_set:SetInputVal(res)
    end)

    --本场棒
    self.beng_change_set = SetItem.new(elemsBinder.benChangBangSet,self)
    self.beng_change_set:SetName(i18NStr.FRIEND_ROOM_CREATE_21)
    --区分3人2人
    local chang_tip_4 = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,300,0,15000)
    self.beng_change_set:SetInputTip(chang_tip_4)
    self.beng_change_set:BindUnFouceChangeCall(function (val)
        local res = 0 
        if self.cur_player_count == 4 then
            res = self:AutoCorrection(val,0,15000,300)
        else
            res = self:AutoCorrection(val,0,10000,200)
        end
        self.beng_change_set:SetInputVal(res)
    end)

    --赤宝牌
    self.chi_bao_set = SetItem.new(elemsBinder.chiBaoPaiSet,self)
    self.chi_bao_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_16)
    self.chi_bao_set:SetTabValDef({0,3,4}) --区分三人4人
    self.chi_bao_set:SetTabNames({i18NStr.TOURNAMENT_CREATE_CHI_0,i18NStr.TOURNAMENT_CREATE_CHI_3,i18NStr.TOURNAMENT_CREATE_CHI_4})
    
    --击飞
    self.jifei_set = SetItem.new(elemsBinder.jiFeiSet,self)
    self.jifei_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_7)
    self.jifei_set:BindToggleChangeCall(function (is_select,elemsBinder)
        --击飞影响一位必要点数
        local cur_model = self.parent.primaryPage:GetCurMode()
        if cur_model ~= EnumDefine.GameModeType.TaiWan then
            if is_select then
                self.fu_fen_lizhi_set:SetActive(false)
                local tip = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,100,100,1000000)
                self.start_point_set:SetInputTip(tip)
                local val = self.start_point_set:GetInputNumVal()
                local res = self:AutoCorrection(val,100,1000000,100)
                self.start_point_set:SetInputVal(res)
            else
                self.fu_fen_lizhi_set:SetActive(true)
            
                local tip = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,100,-500000,1000000)
                self.start_point_set:SetInputTip(tip)
                local val = self.start_point_set:GetInputNumVal()
                local res = self:AutoCorrection(val,-500000,1000000,100)
                self.start_point_set:SetInputVal(res)
            end
        end
    end)

    --连庄
    self.lian_zhuang_set = SetItem.new(elemsBinder.lianZhuangSet,self)
    self.lian_zhuang_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_15)
    self.lian_zhuang_set:SetName(i18NStr.FRIEND_ROOM_CREATE_RENCHAN)
    self.lian_zhuang_set:BindToggleChangeCall(function (is_select)
        local cur_model = self.parent.primaryPage:GetCurMode()
        if cur_model ~= EnumDefine.GameModeType.TaiWan then
            if is_select then
                self.xirunaru_set:SetActive(true)
                local open_xirunanru = self.xirunaru_set:GetToggleOn()
                if open_xirunanru then
                    self.one_point_set:SetActive(true)
                else
                    self.one_point_set:SetActive(false)
                end
            else
                self.xirunaru_set:SetActive(false)
                self.one_point_set:SetActive(false)
            end
        end
    end)

    --食断
    self.shiduan_set = SetItem.new(elemsBinder.shiDuanSet,self) 
    self.shiduan_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_12)


    self.zimoshun_set = SetItem.new(elemsBinder.ziMoShunSet,self)
    self.zimoshun_set:SetName(i18NStr.TOURNAMENT_CREATE_CAL_SCORE_1)

    --负分立直
    self.fu_fen_lizhi_set = SetItem.new(elemsBinder.fuFenLiZhiSet,self)
    self.fu_fen_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_33)

    --切上满贯
    self.qie_shang_man_guan_set = SetItem.new(elemsBinder.qieShangManGuanSet,self)
    self.qie_shang_man_guan_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_17)
    self.qie_shang_man_guan_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_20)

    --番缚
    self.fan_fu_set = SetItem.new(elemsBinder.fanFuSet,self)
    self.fan_fu_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_9)
    self.fan_fu_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_38)
    self.fan_fu_set:SetTabValDef({1,2,3,4,5})
    self.fan_fu_set:SetTabNames({i18NStr.FRIEND_ROOM_FAN_1,i18NStr.FRIEND_ROOM_FAN_2,i18NStr.FRIEND_ROOM_FAN_4,i18NStr.FRIEND_ROOM_FAN_FULL,i18NStr.FRIEND_ROOM_FAN_CLEAR})
    if lantype == LanguageType.English then
        self.fan_fu_set:SetNameFontSize(30)
    end     

    --祝仪
    self.zhuyi_set = SetItem.new(elemsBinder.zhuYiSet,self)
    self.zhuyi_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_5)
    self.zhuyi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_34)
 
    --开立直
    self.kai_lizhi_set = SetItem.new(elemsBinder.kaiLiZhiSet,self)
    self.kai_lizhi_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_4)
    self.kai_lizhi_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_35)
    if lantype == LanguageType.English then
        self.kai_lizhi_set:SetNameFontSize(35)
    end 

        
    --烧鸡
    self.shao_ji_set = SetItem.new(elemsBinder.shaoJiSet,self)
    self.shao_ji_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_3)
    self.shao_ji_set:SetName(i18NStr.TOURNAMENT_CREATE_PREFAB_MORE_NAME_36)

    --割目
    self.ge_mu_set = SetItem.new(elemsBinder.geMuSet,self)
    self.ge_mu_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_10)
    self.ge_mu_set:SetName(i18NStr.FRIEND_ROOM_CREATE_19)
    if lantype == LanguageType.English then
        self.ge_mu_set:SetNameFontSize(35)
    end 

    --古役
    self.gu_yi_set = SetItem.new(elemsBinder.guYiSet, self)
    self.gu_yi_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_14)
    self.gu_yi_set:SetName(i18NStr.FRIEND_ROOM_CREATE_25)

    if lantype == LanguageType.English then
        self.gu_yi_set:SetNameFontSize(35)
    end   

   --自动理牌
   self.li_pai_set = SetItem.new(elemsBinder.liPaiSet,self) 
   self.li_pai_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_11)
   self.li_pai_set:SetName(i18NStr.FRIEND_ROOM_CREATE_CHINITSU_2)
   if lantype == LanguageType.English then
      self.li_pai_set:SetNameFontSize(35)
   end

    --公开手牌
    self.public_card_set = SetItem.new(elemsBinder.publicCardSet,self)
    self.public_card_set:SetTip(i18NStr.FRIEND_ROOM_CREATE_TIP_18)
    self.public_card_set:SetName(i18NStr.FRIEND_ROOM_CREATE_26)

    --台麻 底
    self.di_point_set = SetItem.new(elemsBinder.diPointSet,self)
    self.di_point_set:SetName(i18NStr.TAI_MAHJONG_CREATE_TAILIST_TITLE)
    self.di_point_set:SetInputTip(i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS_3)
    self.di_point_set:BindUnFouceChangeCall(function (val)
        local res = self:AutoCorrection(val,1,50000,1)
        self.di_point_set:SetInputVal(res)
    end)

    --台麻 台 
    self.tai_point_set = SetItem.new(elemsBinder.taiPointSet,self)
    self.tai_point_set:SetName(i18NStr.TAI_MAHJONG_CREATE_DILIST_TITLE)
    self.tai_point_set:SetInputTip(i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS_3)
    self.tai_point_set:BindUnFouceChangeCall(function (val)
        local res = self:AutoCorrection(val,1,50000,1)
        self.tai_point_set:SetInputVal(res)
    end)

end

function M:SetMode(mode)

    if mode == EnumDefine.GameModeType.Normal then
        self.play_set:SetActive(true)
        self.shiduan_set:SetActive(true)
        self.start_point_set:SetActive(true)
        self.back_point_set:SetActive(true)
        self.house_set:SetActive(true)
        self.shang_set:SetActive(true)
        self.xirunaru_set:SetActive(true)
        self.one_point_set:SetActive(true)
        self.beng_change_set:SetActive(true)
        self.chi_bao_set:SetActive(true)
        self.jifei_set:SetActive(true)
        self.lian_zhuang_set:SetActive(true)
        self.fu_fen_lizhi_set:SetActive(true)
        self.fan_fu_set:SetActive(true)
        self.fan_fu_set:SetTabActive(5,true)
        self.zhuyi_set:SetActive(true)
        self.kai_lizhi_set:SetActive(true)
        self.shao_ji_set:SetActive(true)
        self.ge_mu_set:SetActive(true)
        self.gu_yi_set:SetActive(true)
        self.li_pai_set:SetActive(false)
        self.zimoshun_set:SetActive(false)
        self.qie_shang_man_guan_set:SetActive(false)
        self.public_card_set:SetActive(true)
        self.di_point_set:SetActive(false)
        self.tai_point_set:SetActive(false)
        if self.cur_player_count == 3 then
            self.cal_set:SetActive(true)
            local show_str = CommonHelper.SplitNumberByChar(10000,3,",")
            local chang_tip_3 = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,200,0,show_str)
            self.beng_change_set:SetInputTip(chang_tip_3)
        else
            self.cal_set:SetActive(false)
            --场棒
            local show_str = CommonHelper.SplitNumberByChar(15000,3,",")
            local chang_tip_4 = string.format(i18NStr.FREIND_ROOM_CHANGBANG_TIP,300,0,show_str)
            self.beng_change_set:SetInputTip(chang_tip_4)
        end
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
        local child_count = self.elemsBinder.scrollView.content.childCount
        self.elemsBinder.setLayout2.transform:SetSiblingIndex(child_count)
    elseif mode == EnumDefine.GameModeType.DirectiveWar then
        self.play_set:SetActive(false)
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
        self.start_point_set:SetActive(true)
        self.back_point_set:SetActive(false)
        self.cal_set:SetActive(false)
        self.house_set:SetActive(false)
        self.shang_set:SetActive(false)
        self.xirunaru_set:SetActive(false)
        self.one_point_set:SetActive(false)
        self.beng_change_set:SetActive(false)
        self.chi_bao_set:SetActive(false)
        self.jifei_set:SetActive(true)
        self.lian_zhuang_set:SetActive(true)
        self.fu_fen_lizhi_set:SetActive(false)
        self.fan_fu_set:SetActive(false)
        self.zhuyi_set:SetActive(false)
        self.kai_lizhi_set:SetActive(false)
        self.shao_ji_set:SetActive(true)
        self.ge_mu_set:SetActive(false)
        self.gu_yi_set:SetActive(false)
        self.li_pai_set:SetActive(false)
        self.zimoshun_set:SetActive(false)
        self.shiduan_set:SetActive(false)
        self.qie_shang_man_guan_set:SetActive(false)
        self.public_card_set:SetActive(false)
        self.di_point_set:SetActive(false)
        self.tai_point_set:SetActive(false)
        local child_count = self.elemsBinder.scrollView.content.childCount
        self.elemsBinder.setLayout2.transform:SetSiblingIndex(child_count)
    elseif mode == EnumDefine.GameModeType.QingYiSeTrial then
        self.play_set:SetActive(false)
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
        self.start_point_set:SetActive(true)
        self.back_point_set:SetActive(false)
        self.cal_set:SetActive(false)
        self.house_set:SetActive(false)
        self.shang_set:SetActive(false)
        self.xirunaru_set:SetActive(false)
        self.one_point_set:SetActive(false)
        self.beng_change_set:SetActive(false)
        self.chi_bao_set:SetActive(false)
        self.jifei_set:SetActive(false)
        self.shiduan_set:SetActive(false)
        self.lian_zhuang_set:SetActive(true)
        self.fu_fen_lizhi_set:SetActive(false)
        self.fan_fu_set:SetActive(false)
        self.zhuyi_set:SetActive(false)
        self.kai_lizhi_set:SetActive(false)
        self.shao_ji_set:SetActive(false)
        self.ge_mu_set:SetActive(false)
        self.gu_yi_set:SetActive(true)
        self.li_pai_set:SetActive(true)
        self.zimoshun_set:SetActive(true)
        self.qie_shang_man_guan_set:SetActive(false)
        self.public_card_set:SetActive(true)
        self.di_point_set:SetActive(false)
        self.tai_point_set:SetActive(false)
        self.elemsBinder.setLayout2.transform:SetSiblingIndex(2)
    elseif mode == EnumDefine.GameModeType.Seventeen then
        self.play_set:SetActive(false)
        self.start_point_set:SetInputTip(i18NStr.TOURNAMENT_INIT_SCORE_TIPS)
        self.start_point_set:SetActive(true)
        self.back_point_set:SetActive(false)
        self.cal_set:SetActive(false)
        self.house_set:SetActive(false)
        self.shang_set:SetActive(false)
        self.xirunaru_set:SetActive(false)
        self.one_point_set:SetActive(false)
        self.beng_change_set:SetActive(false)
        self.chi_bao_set:SetActive(true)
        self.jifei_set:SetActive(true)
        self.shiduan_set:SetActive(false)
        self.lian_zhuang_set:SetActive(false)
        self.fu_fen_lizhi_set:SetActive(false)
        self.fan_fu_set:SetActive(true)
        self.fan_fu_set:SetTabActive(5,false)
        self.zhuyi_set:SetActive(false)
        self.kai_lizhi_set:SetActive(false)
        self.shao_ji_set:SetActive(false)
        self.ge_mu_set:SetActive(false)
        self.gu_yi_set:SetActive(true)
        self.li_pai_set:SetActive(false)
        self.zimoshun_set:SetActive(false)
        self.qie_shang_man_guan_set:SetActive(true)
        self.public_card_set:SetActive(false)
        self.di_point_set:SetActive(false)
        self.tai_point_set:SetActive(false)
        local child_count = self.elemsBinder.scrollView.content.childCount
        self.elemsBinder.setLayout2.transform:SetSiblingIndex(child_count)
    elseif mode == EnumDefine.GameModeType.TaiWan  then
        
        self.play_set:SetActive(false)
        self.back_point_set:SetActive(false)
        self.cal_set:SetActive(false)
        self.house_set:SetActive(false)
        self.shang_set:SetActive(false)
        self.xirunaru_set:SetActive(false)
        self.one_point_set:SetActive(false)
        self.beng_change_set:SetActive(false)
        self.chi_bao_set:SetActive(false)
        self.jifei_set:SetActive(false)
        self.shiduan_set:SetActive(false)
        self.lian_zhuang_set:SetActive(false)
        self.fu_fen_lizhi_set:SetActive(false)
        self.fan_fu_set:SetActive(false)
        self.zhuyi_set:SetActive(false)
        self.kai_lizhi_set:SetActive(false)
        self.shao_ji_set:SetActive(false)
        self.ge_mu_set:SetActive(false)
        self.gu_yi_set:SetActive(false)
        self.li_pai_set:SetActive(false)
        self.zimoshun_set:SetActive(false)
        self.qie_shang_man_guan_set:SetActive(false)
        self.public_card_set:SetActive(false)
        self.start_point_set:SetActive(true)
        self.di_point_set:SetActive(true)
        self.tai_point_set:SetActive(true)
        self.start_point_set:SetInputTip(i18NStr.TAI_MAHJONG_CREATE_SCORE_TIPS)

    end
end

function M:RefreshShangVal()
    local on_top = self.shang_set:GetToggleOn()
    local on_back = self.back_point_set:GetToggleOn()
    if on_top == false or on_back == false then
        self.shang_set:SetInputTip("")
        return
    end
    local start_point = self.start_point_set:GetInputNumVal()
    local back_point = self.back_point_set:GetInputNumVal()
    local player_count = self.cur_player_count
    local shang_val = (back_point - start_point) * player_count / 1000
    self.shang_set:SetInputTip(shang_val)
end

function M:SetSelectPlay(data)
   self.play_set:SetSelectTabByVal(data.type,true)
end


function M:SetSettings(data)
    local cur_model = self.parent.primaryPage:GetCurMode()
    --修改规则
    if self.cur_player_count == 2 and cur_model ~= EnumDefine.GameModeType.Seventeen then
        self.start_point_set:SetInputVal(data.initialPoints)
        self.lian_zhuang_set:SetToggle(not data.IsNotKeepDealer)
        self.shiduan_set:SetToggle(data.isChiDuan)
        self.li_pai_set:SetToggle(data.IsAutoLi)
        self.gu_yi_set:SetToggle(data.IsOpenGuFang)
        self.zimoshun_set:SetToggle(data.ThreeZiMoType == 0)
        self.public_card_set:SetToggle(data.IsPublicCard, true)
        return
    end 

    -- --起始点数
    self.start_point_set:SetInputVal(data.initialPoints)
    --返点设置P
    self.back_point_set:SetInputVal(data.minimumPoints)
    --计算
    self.cal_set:SetSelectTabByVal(data.ThreeZiMoType)
    --顺位马

    if data.orderPoints then
        for idx = 1, 4 do 
            local val = data.orderPoints[idx]
            if val then
                self.house_set:SetInputValByIdx(idx,val)
                self.house_set:SetInputDisplayByIdx(idx,true)
            else
                self.house_set:SetInputDisplayByIdx(idx,false)
            end   
        end
        self.house_set:SetToggle(#data.orderPoints > 0,true)
    end
    
    self.shang_set:SetToggle(data.isTopReward,true)
    --段位战，强制true
    if data.type == 4 then
        data.IsNanXiRu = true
    end
    self.xirunaru_set:SetToggle(data.IsNanXiRu)
    self.play_set:SetSelectTabByVal(data.type)
    self.one_point_set:SetInputVal(data.fristReqPoints)
    self.beng_change_set:SetInputVal(data.changBang)
    self.chi_bao_set:SetSelectTabByVal(data.numRedCard)
    self.jifei_set:SetToggle(data.isKnock,true)
    self.lian_zhuang_set:SetToggle(not data.IsNotKeepDealer,true)
    self.shiduan_set:SetToggle(data.IsChiDuan)
    self.fu_fen_lizhi_set:SetToggle(data.IsMinusRiichi)
    self.fan_fu_set:SetSelectTabByVal(data.FangFu)
    self.zhuyi_set:SetToggle(data.IsLuck)
    self.kai_lizhi_set:SetToggle(data.IsKaiLiZhi)
    self.shao_ji_set:SetToggle(data.IsShaoJi)
    self.ge_mu_set:SetToggle(data.IsGeMu)
    self.gu_yi_set:SetToggle(data.IsOpenGuFang)
    self.li_pai_set:SetToggle(data.IsAutoLi)
    self.qie_shang_man_guan_set:SetToggle(data.IsQieShang,true)
    self.public_card_set:SetToggle(data.IsPublicCard, true)
    self.di_point_set:SetInputVal(data.BottomScore)
    self.tai_point_set:SetInputVal(data.TaiScore)
end

function M:GetSettings(data)

    local play_set = self.play_set:GetSelectTabVal()
    local start_point = self.start_point_set:GetInputNumVal()
    local back_point = 0
    if self.back_point_set:GetToggleOn() then
        back_point = self.back_point_set:GetInputNumVal()
    end

    local cal_set = self.cal_set:GetSelectTabVal()
    local house = {}
    for i = 1,self.cur_player_count do
        local val = self.house_set:GetInputNumByIdx(i)
        table.insert(house,val)
    end
    local zimo_shun_set = self.zimoshun_set:GetToggleOn()
    local shang = self.shang_set:GetToggleOn()
    local xiru_nanru = self.xirunaru_set:GetToggleOn()
    local one_point = self.one_point_set:GetInputNumVal()
    local ben_change = self.beng_change_set:GetInputNumVal()
    local chi_bao = self.chi_bao_set:GetSelectTabVal()
    local ji_fei = self.jifei_set:GetToggleOn()
    local lian_zhuang = self.lian_zhuang_set:GetToggleOn()
    local shi_duan = self.shiduan_set:GetToggleOn()
    local fu_fen_lizhi = self.fu_fen_lizhi_set:GetToggleOn()
    local fan_fu = self.fan_fu_set:GetSelectTabVal()
    local zhuyi = self.zhuyi_set:GetToggleOn()
    local kai_lizhi = self.kai_lizhi_set:GetToggleOn()
    local shaoji = self.shao_ji_set:GetToggleOn()
    local ge_mu = self.ge_mu_set:GetToggleOn()
    local gu_yi = self.gu_yi_set:GetToggleOn()
    local li_pai = self.li_pai_set:GetToggleOn()
    local play_type = self.play_set:GetSelectTabVal()
    local cur_model = self.parent.primaryPage:GetCurMode()
    local qie_shang_man_guan = self.qie_shang_man_guan_set:GetToggleOn()
    local public_card = self.public_card_set:GetToggleOn()
    local di_point = self.di_point_set:GetInputNumVal()
    local tai_point = self.tai_point_set:GetInputNumVal()
    --清一色试炼
    if cur_model == EnumDefine.GameModeType.QingYiSeTrial then
        
        data.initialPoints = start_point
        data.IsOpenGuFang = gu_yi
        data.IsNotKeepDealer = not lian_zhuang
        data.ThreeZiMoType = zimo_shun_set and 0 or 1
        data.IsChiDuan = true
        data.IsAutoLi = li_pai
        data.IsPublicCard = public_card
        return true
    end

    --指令战
    if cur_model == EnumDefine.GameModeType.DirectiveWar then
        data.initialPoints = start_point
        data.isKnock = ji_fei
        data.IsMinusRiichi = fu_fen_lizhi
        data.IsNotKeepDealer =  not lian_zhuang
        data.IsNanXiRu = xiru_nanru
        data.fristReqPoints = one_point
        data.minimumPoints = back_point
        data.IsChiDuan = true
        return true
    end

    if cur_model == EnumDefine.GameModeType.Seventeen then
        data.initialPoints = start_point
        data.numRedCard = chi_bao
        data.isKnock = ji_fei
        data.IsMinusRiichi = fu_fen_lizhi
        data.IsNotKeepDealer = not lian_zhuang
        data.IsQieShang = qie_shang_man_guan
        data.FangFu = fan_fu
        data.IsOpenGuFang = gu_yi
        data.type = 5
        return true
    end

    if cur_model == EnumDefine.GameModeType.TaiWan then
        data.initialPoints = start_point
        data.BottomScore   = di_point
        data.TaiScore      = tai_point
        return true
    end

    data.type = play_type
    data.fristReqPoints = one_point
    data.ThreeZiMoType = cal_set
    data.initialPoints = start_point
    data.minimumPoints = back_point
    data.IsNanXiRu = xiru_nanru
    data.isKnock = ji_fei
    data.IsNotKeepDealer = not lian_zhuang
    data.IsMinusRiichi = fu_fen_lizhi
    data.IsLuck = zhuyi
    data.IsKaiLiZhi = kai_lizhi
    data.IsShaoJi = shaoji
    data.IsGeMu = ge_mu
    data.FangFu = fan_fu
    data.IsAutoLi = li_pai
    data.IsOpenGuFang = gu_yi
    data.isTopReward = shang
    data.changBang = ben_change
    data.IsChiDuan = shi_duan
    data.orderPoints = house
    data.numRedCard = chi_bao
    data.IsPublicCard = public_card
    return true
end

function M:SetDisable(flag)
    self.play_set:SetDisable(flag)
    self.start_point_set:SetDisable(flag)
    self.back_point_set:SetDisable(flag)
    self.cal_set:SetDisable(flag)
    self.house_set:SetDisable(flag)
    self.shang_set:SetDisable(flag)
    self.xirunaru_set:SetDisable(flag)
    self.one_point_set:SetDisable(flag)
    self.beng_change_set:SetDisable(flag)
    self.chi_bao_set:SetDisable(flag)
    self.jifei_set:SetDisable(flag)
    self.lian_zhuang_set:SetDisable(flag)
    self.shiduan_set:SetDisable(flag)
    self.fu_fen_lizhi_set:SetDisable(flag)
    self.fan_fu_set:SetDisable(flag)
    self.zhuyi_set:SetDisable(flag)
    self.kai_lizhi_set:SetDisable(flag)
    self.shao_ji_set:SetDisable(flag)
    self.ge_mu_set:SetDisable(flag)
    self.gu_yi_set:SetDisable(flag)
    self.li_pai_set:SetDisable(flag)
    self.qie_shang_man_guan_set:SetDisable(flag)
    self.public_card_set:SetDisable(flag)
    self.di_point_set:SetDisable(flag)
    self.tai_point_set:SetDisable(flag)
end

function M:SetPlaySetDisable(flag)
    self.play_set:SetDisable(flag)
end

function M:GetPlaySetVal()
    return self.play_set:GetSelectTabVal()
end


return M


