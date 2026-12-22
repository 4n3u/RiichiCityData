--[[
    Copyright(c) HappyWoods
    Creator     : tyler.zeng
    Date        : 2025/3/21 14:31:59
    Comment: 
]]
local MixSelectChips = require "UIView/Common/MixSelectChips"
local UIViewBase = require "Modules/UIView/UIViewBase"
local M          = class(UIViewBase)

local FilterType = {
    RenShu    = 1,
    ChangeChi = 2,
    WanFa     = 3,
    MoShi     = 4,
    JuShu     = 5,
    ShunWei   = 6,
    DaPai     = 7,
    Play      = 8, 
}

local chip_mapping = {

    [1] = { 
        EnumDefine.PlayerCount.Four,
        EnumDefine.PlayerCount.Three,
        EnumDefine.PlayerCount.Two
    },
    [2] = { 
        EnumDefine.StateType.NewStar,
        EnumDefine.StateType.BrightMoon,
        EnumDefine.StateType.HotSun,
        EnumDefine.StateType.MilkyWay
    },
    [3] = { 
        EnumDefine.GamePlayType.BleedMahjong,
        EnumDefine.GamePlayType.OneRoundFightLobby,
        EnumDefine.GamePlayType.Seventeen,
        EnumDefine.GamePlayType.LeisureTaiWan,
        EnumDefine.GamePlayType.Match,
        EnumDefine.GamePlayType.LeisureDirectiveWar,
        EnumDefine.GamePlayType.LeisureQingYiSeTrial,
    },
    [4] = {
        EnumDefine.GameModeType.Normal,
        EnumDefine.GameModeType.Seventeen,
        EnumDefine.GameModeType.DirectiveWar,
        EnumDefine.GameModeType.QingYiSeTrial,
        EnumDefine.GameModeType.TaiWan,
    },
    [5] = { 
        EnumDefine.RoundType.East,
        EnumDefine.RoundType.South
    },
    [6] = { 
        1,
        2,
        3,
        4 
    },
    [7] = { 
        0,
        EnumDefine.HuSizeType.BeiMan,
        EnumDefine.HuSizeType.ThreeBeiMan,
        EnumDefine.HuSizeType.YiMan 
    },
    [8] = {
        EnumDefine.GamePlayType.Rank,
        EnumDefine.GamePlayType.TaiWanRank,
    }
}

local stateColors = {
 
    [1] = Color.New(1,1,1),
    [2] = Color.New(51 / 255,110 / 255,157 / 255),
}

function M:ctor()

end

function M:OnInit(viewGo)
    local uiElemsBinder       = self.uiElemsBinder
    self.uiResLoaderCmptCache = self:GetComponent(EUIComponentType.ResLoader)
    self.call_back = nil
    self.class_type = nil
    self.itemEles = {}
    self.chipCmps = {}
    for idx,itemGo in pairs(uiElemsBinder.items or {}) do
        local ele = CommonHelper.GetUIElemBinder(itemGo)
        table.insert(self.itemEles,ele)
        local chip = MixSelectChips.new(ele.chips,{},stateColors,self.OnChipSelect,idx,self)
        chip:SetSingleSelect(idx == 7)
        chip:SetLeastOne(true)
        chip:SetMappingTb(chip_mapping[idx])
        self.chipCmps[idx] = chip
    end
    self.cur_chip_list = {}
end

function M:OnShow(class_type,cfgs,call_back)

   self.class_type = class_type
   self.call_back = call_back 
   local uiElemsBinder = self.uiElemsBinder
   local count_chip = self.chipCmps[FilterType.RenShu]
   local play_chip = self.chipCmps[FilterType.WanFa]
   local mode_chip = self.chipCmps[FilterType.MoShi]
   local tw_chip = self.itemEles[FilterType.Play]
   local filter_types = {}
   
   tw_chip.go:SetActive(false)

   if self.class_type == 0 then
        self.itemEles[FilterType.WanFa].go:SetActive(false)
        self.itemEles[FilterType.JuShu].go:SetActive(false)
        self.itemEles[FilterType.MoShi].go:SetActive(false)
        self.itemEles[FilterType.ChangeChi].go:SetActive(false)
        filter_types = {FilterType.RenShu,FilterType.ShunWei,FilterType.DaPai}
        uiElemsBinder.titleTxt.text = i18NStr.LOG_FILTER_TITLE_0
   elseif self.class_type ==  1 then
       --段位战
       tw_chip.go:SetActive(true)
       self.itemEles[FilterType.WanFa].go:SetActive(false)
       count_chip:SetChipActiveByMappingVal(EnumDefine.PlayerCount.Two,false)
       self.itemEles[FilterType.MoShi].go:SetActive(false)
       filter_types = {FilterType.Play,FilterType.RenShu,FilterType.ChangeChi,FilterType.JuShu,FilterType.ShunWei,FilterType.DaPai}
       uiElemsBinder.titleTxt.text = i18NStr.LOG_FILTER_TITLE_1
    
   elseif self.class_type == 2 then
        --休闲场
        count_chip:SetChipActiveByMappingVal(EnumDefine.PlayerCount.Two,true)
        self.itemEles[FilterType.ChangeChi].go:SetActive(false)
        self.itemEles[FilterType.JuShu].go:SetActive(false)
        self.itemEles[FilterType.MoShi].go:SetActive(false)
        filter_types = {FilterType.RenShu,FilterType.WanFa,FilterType.ShunWei,FilterType.DaPai}
        uiElemsBinder.titleTxt.text = i18NStr.LOG_FILTER_TITLE_2
        
   elseif self.class_type == 4 then
       --自设赛
       count_chip:SetChipActiveByMappingVal(EnumDefine.PlayerCount.Two,true)
       self.itemEles[FilterType.ChangeChi].go:SetActive(false)
       self.itemEles[FilterType.JuShu].go:SetActive(false)
       self.itemEles[FilterType.WanFa].go:SetActive(false)
       mode_chip:SetChipActiveByMappingVal(EnumDefine.GameModeType.Seventeen,false)
       mode_chip:SetChipActiveByMappingVal(EnumDefine.GameModeType.DirectiveWar,false)
       filter_types = {FilterType.RenShu,FilterType.MoShi,FilterType.ShunWei,FilterType.DaPai}
       uiElemsBinder.titleTxt.text = i18NStr.LOG_FILTER_TITLE_4

   elseif self.class_type == 3 then
       --友人战
       count_chip:SetChipActiveByMappingVal(EnumDefine.PlayerCount.Two,true)
       self.itemEles[FilterType.ChangeChi].go:SetActive(false)
       self.itemEles[FilterType.JuShu].go:SetActive(false)
       self.itemEles[FilterType.WanFa].go:SetActive(false)
       filter_types = {FilterType.RenShu,FilterType.MoShi,FilterType.ShunWei,FilterType.DaPai}
       uiElemsBinder.titleTxt.text = i18NStr.LOG_FILTER_TITLE_3
   end
   for k,v in pairs(filter_types or {}) do
      self.cur_chip_list[v] = self.chipCmps[v]
   end

    --十七步在所有语言下开放，自设赛仍不支持
    if class_type ~= 4 then
        play_chip:SetChipActiveByMappingVal(EnumDefine.GamePlayType.Seventeen,true)
        mode_chip:SetChipActiveByMappingVal(EnumDefine.GameModeType.Seventeen,true)
    end

    --友人战支持台麻模式筛选
    mode_chip:SetChipActiveByMappingVal(EnumDefine.GameModeType.TaiWan,class_type == 3)

    --台麻休闲玩法仅在休闲场显示
    if class_type ~= 2 then
        play_chip:SetChipActiveByMappingVal(EnumDefine.GamePlayType.LeisureTaiWan,false)
    end


   --设置值
   if #cfgs > 0 then
        local set_vals = {}
        for k,v in pairs(self.cur_chip_list or {}) do
            set_vals[k] = false
        end
        for k,v in pairs(cfgs or {}) do
           local filter_type = v.filter_type
           local chip = self.cur_chip_list[filter_type]
           if chip then
              chip:SelectByMappingVal(v.val,true)
              set_vals[filter_type] = true
           end
        end
        for k,v in pairs(set_vals or {}) do
            --没有设置值的
            if v == false then
                local chip = self.cur_chip_list[k]
                if k == FilterType.DaPai then
                    chip:SelectByMappingVal(0,true) --选中全部
                else
                    --选中所有激活的选项
                    chip:SelectAllActive(true)
                end
            end
        end
   else
      --默认值
      for k,chip in pairs(self.cur_chip_list or {}) do
        if k == FilterType.DaPai then
            chip:SelectByMappingVal(0,true) --选中全部
        else
            chip:SelectAllActive(true) 
        end
      end
   end
end

--订阅事件
function M:OnInitEvent()
    local uiElemsBinder = self.uiElemsBinder
    UITools.AddSelfClickHandle(self, uiElemsBinder.okbtn, self.OnClickOk)
    UITools.AddSelfClickHandle(self, uiElemsBinder.cancelBtn, self.OnClickReset)
    UITools.AddSelfClickHandle(self, uiElemsBinder.closeBtn, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.mask, self.OnClickClose)
    UITools.AddSelfClickHandle(self, uiElemsBinder.tipBtn, self.OnClickTip)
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

function M:OnChipSelect(idx,flag,filter_type)


end

function M:OnClickOk()
    local orgin_cfg = {} --所有选中的
    local show_cfg = {}  --用于在外部展示的
    for k,v in pairs(self.chipCmps or {}) do
        local param = v:GetParam()
        local selects = v:GetSelectMappingVals()
        local names = v:GetSelectNames()
        local is_select_all = v:IsSelectAllActive()
        for k,set in pairs(selects or {}) do
            local item = { val = set,filter_type = param,name = names[k] }
            table.insert(orgin_cfg,item)
            if not is_select_all and (not (param == FilterType.DaPai and set == 0)) then
                table.insert(show_cfg,item)
            end
        end
    end
    if self.call_back then

        if self.class_type == 3 then
            --友人房
            local item = { val = EnumDefine.GamePlayType.Friend,filter_type = FilterType.WanFa,name = ""}
            table.insert(orgin_cfg,item)
        end

        if self.class_type == 4 then
            --自建赛
            local item = { val = EnumDefine.GamePlayType.Match,filter_type = FilterType.WanFa,name = ""}
            table.insert(orgin_cfg,item)
        end
        
        self.call_back(orgin_cfg,show_cfg)
    end
    self:OnClickClose()
end

function M:OnClickReset()
    for k,chip in pairs(self.cur_chip_list or {}) do
        if k == FilterType.DaPai then
            chip:SelectByMappingVal(0,true) --选中全部
        else
            chip:SelectAllActive(true)  
        end
    end
end

function M:OnClickClose()
    self.uiElemsBinder.animator:Play("close_common")
    self:DelayClose(GameParam.NormalPopDelayTime)
end

function M:OnClickTip(go)
    local tip_msg = i18NStr.LOG_MAIN_DETAIL_RULE
    UIHelper.ShowView(UIViewDef.LeftDirectTips,tip_msg , go.transform.position)
end

function M:UpdateLanguage()
   local uiElemsBinder = self.uiElemsBinder
   uiElemsBinder.cancelTxt.text = i18NStr.LOG_VIEW_RETSET_NAME
   uiElemsBinder.okTxt.text = i18NStr.COMMON_NAME_QUEREN

   local countEle = self.itemEles[FilterType.RenShu]
   countEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_1
   local count_names = {i18NStr.MATCHING_VIEW_PLYAER_4,i18NStr.MATCHING_VIEW_PLYAER_3,i18NStr.MATCHING_VIEW_PLYAER_2}
   for k, go in pairs(countEle.chips or {}) do
      local ele = CommonHelper.GetUIElemBinder(go)
      ele.name.text = count_names[k]
   end

   local changEle = self.itemEles[FilterType.ChangeChi]
   changEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_2
   local chang_names = {i18NStr.RULE_STATE_TYPE_1,i18NStr.RULE_STATE_TYPE_2,i18NStr.RULE_STATE_TYPE_3,i18NStr.RULE_STATE_TYPE_4}
   for k, go in pairs(changEle.chips or {}) do
      local ele = CommonHelper.GetUIElemBinder(go)
      ele.name.text = chang_names[k]
   end

   local wanEle = self.itemEles[FilterType.WanFa]
   wanEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_6
   local wan_names = {i18NStr.Casual_Game_Fury_Waves,i18NStr.ONE_ROUND_ENTRANCE,i18NStr.activity_sports_tip_005,i18NStr.PLAY_NAME_7,i18NStr.LOG_VIEW_TAB_NAME_3,i18NStr.PLAY_NAME_6,i18NStr.PLAY_NAME_5}
   for k, go in pairs(wanEle.chips or {}) do
     local ele = CommonHelper.GetUIElemBinder(go)
     ele.name.text = wan_names[k]
   end

   local juEle = self.itemEles[FilterType.JuShu]
   juEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_3
   local ju_names = {i18NStr.RULE_ROUND_1,i18NStr.RULE_ROUND_2}
   for k, go in pairs(juEle.chips or {}) do
     local ele = CommonHelper.GetUIElemBinder(go)
     ele.name.text = ju_names[k]
  end

   local moshiEle = self.itemEles[FilterType.MoShi]
   moshiEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_6
   local moshi_names = {i18NStr.FRIEND_ROOM_CREATE_MODE_REGULAR,i18NStr.Casual_Game_Seventeen_Steps,i18NStr.PLAY_NAME_6,i18NStr.PLAY_NAME_5,i18NStr.PLAY_NAME_7}
    for k, go in pairs(moshiEle.chips or {}) do
        local ele = CommonHelper.GetUIElemBinder(go)
        ele.name.text = moshi_names[k]
    end

   local sunEle = self.itemEles[FilterType.ShunWei]
   sunEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_4
   local sun_names = {i18NStr.ORDER_POS_1,i18NStr.ORDER_POS_2,i18NStr.ORDER_POS_3,i18NStr.ORDER_POS_4}
   for k, go in pairs(sunEle.chips or {}) do
      local ele = CommonHelper.GetUIElemBinder(go)
      ele.name.text = sun_names[k]
   end

   local paiEle = self.itemEles[FilterType.DaPai]
   paiEle.title.text = i18NStr.LOG_FILTER_SUBTITLE_5
   local pai_names = {i18NStr.LOG_FILTER_PICK_1,i18NStr.LOG_FILTER_PICK_2,i18NStr.LOG_FILTER_PICK_3,i18NStr.LOG_FILTER_PICK_4}
   for k, go in pairs(paiEle.chips or {}) do
      local ele = CommonHelper.GetUIElemBinder(go)
      ele.name.text = pai_names[k]
   end


   local playEle = self.itemEles[FilterType.Play]
   playEle.title.text = i18NStr.TAI_MAHJONG_LOG_TYPE
   local play_names = {i18NStr.TAI_MAHJONG_LOG_TYPE_1,i18NStr.TAI_MAHJONG_LOG_TYPE_2}
   for k, go in pairs(playEle.chips or {}) do
       local ele = CommonHelper.GetUIElemBinder(go)
      ele.name.text = play_names[k]
    end

end

return M
